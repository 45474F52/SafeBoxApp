#include "clipboard_manager_win.h"

#include <wincrypt.h>
#pragma comment(lib, "advapi32.lib")

#include <algorithm>
#include <iomanip>
#include <sstream>

namespace {
constexpr char kChannelName[] = "safebox/clipboard";
}

ClipboardManagerWin::ClipboardManagerWin(flutter::BinaryMessenger* messenger, HWND window)
    : window_(window) {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, kChannelName, &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) { OnMethodCall(call, std::move(result)); });

  AddClipboardFormatListener(window_);

  fmt_clipboard_history_ = ::RegisterClipboardFormatW(L"CanIncludeInClipboardHistory");
  fmt_exclude_monitor_ = ::RegisterClipboardFormatW(L"ExcludeClipboardContentFromMonitorProcessing");
}

ClipboardManagerWin::~ClipboardManagerWin() {
  RemoveClipboardFormatListener(window_);
  {
    std::lock_guard<std::mutex> lock(mu_);
    timer_stop_ = true;
  }
  if (timer_thread_.joinable()) timer_thread_.join();
}

void ClipboardManagerWin::OnMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "copySensitive") {
    const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
    if (!args) {
      result->Error("INVALID_ARG", "arguments missing");
      return;
    }
    std::string text, hash;
    int ttl_ms = -1;
    if (auto it = args->find(flutter::EncodableValue("text")); it != args->end()) {
      if (auto* s = std::get_if<std::string>(&it->second)) text = *s;
    }
    if (auto it = args->find(flutter::EncodableValue("hash")); it != args->end()) {
      if (auto* s = std::get_if<std::string>(&it->second)) hash = *s;
    }
    if (auto it = args->find(flutter::EncodableValue("ttlMs")); it != args->end()) {
      if (auto* i = std::get_if<int>(&it->second)) ttl_ms = *i;
    }
    if (text.empty()) {
      result->Error("INVALID_ARG", "text is empty");
      return;
    }
    CopySensitive(text, hash, ttl_ms);
    result->Success(true);
  } else if (call.method_name() == "applyConfig") {
    const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
    if (!args) {
      result->Success(true);
      return;
    }
    bool enabled = enabled_.load();
    int ttl_ms = ttl_ms_.load();
    Mode mode = mode_.load();
    if (auto it = args->find(flutter::EncodableValue("enabled")); it != args->end()) {
      if (auto* b = std::get_if<bool>(&it->second)) enabled = *b;
    }
    if (auto it = args->find(flutter::EncodableValue("ttlMs")); it != args->end()) {
      if (auto* i = std::get_if<int>(&it->second)) ttl_ms = *i;
    }
    if (auto it = args->find(flutter::EncodableValue("mode")); it != args->end()) {
      if (auto* s = std::get_if<std::string>(&it->second)) {
        mode = (*s == "aggressive") ? Mode::kAggressive : Mode::kSafe;
      }
    }
    ApplyConfig(enabled, ttl_ms, mode);
    result->Success(true);
  } else if (call.method_name() == "cancelPendingClear") {
    CancelPending();
    result->Success(true);
  } else {
    result->NotImplemented();
  }
}

void ClipboardManagerWin::CopySensitive(const std::string& text,
                                        const std::string& sha256,
                                        int ttl_ms) {
  // Помещаем текст в буфер + специальные форматы для истории/мониторинга.
  if (!::OpenClipboard(window_)) return;
  ::EmptyClipboard();

  // UTF-16 text.
  int wlen = ::MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, nullptr, 0);
  if (wlen > 0) {
    HGLOBAL h = ::GlobalAlloc(GMEM_MOVEABLE, wlen * sizeof(wchar_t));
    if (h) {
      wchar_t* buf = static_cast<wchar_t*>(::GlobalLock(h));
      ::MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, buf, wlen);
      ::GlobalUnlock(h);
      ::SetClipboardData(CF_UNICODETEXT, h);
    }
  }

  MarkSensitiveInHistory();

  ::CloseClipboard();

  // Планируем очистку (только если глобально включено либо передан явный ttl).
  int effective_ttl = (ttl_ms > 0) ? ttl_ms : (enabled_.load() ? ttl_ms_.load() : -1);
  if (effective_ttl > 0) {
    CancelPending();
    {
      std::lock_guard<std::mutex> lock(mu_);
      pending_hash_ = sha256;
    }
    has_pending_ = true;
    ScheduleClear(effective_ttl);
  }
}

void ClipboardManagerWin::MarkSensitiveInHistory() {
  // DWORD = 0 → исключение из Win+V и cloud-sync.
  auto set_flag = [this](UINT fmt) {
    if (fmt == 0) return;
    HGLOBAL h = ::GlobalAlloc(GMEM_MOVEABLE, sizeof(DWORD));
    if (!h) return;
    DWORD* buf = static_cast<DWORD*>(::GlobalLock(h));
    *buf = 0;
    ::GlobalUnlock(h);
    ::SetClipboardData(fmt, h);
  };
  set_flag(fmt_clipboard_history_);
  set_flag(fmt_exclude_monitor_);
}

void ClipboardManagerWin::ApplyConfig(bool enabled, int ttl_ms, Mode mode) {
  enabled_ = enabled;
  ttl_ms_ = std::clamp(ttl_ms, 10000, 120000);
  mode_ = mode;
}

void ClipboardManagerWin::CancelPending() {
  {
    std::lock_guard<std::mutex> lock(mu_);
    pending_hash_.clear();
    timer_stop_ = true;
  }
  has_pending_ = false;
  if (timer_thread_.joinable()) timer_thread_.join();
}

void ClipboardManagerWin::ScheduleClear(int ttl_ms) {
  if (timer_thread_.joinable()) timer_thread_.join();
  timer_stop_ = false;
  timer_thread_ = std::thread([this, ttl_ms]() {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(ttl_ms);
    while (std::chrono::steady_clock::now() < deadline) {
      if (timer_stop_) return;
      std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }
    if (timer_stop_) return;
    // Выполняем очистку на UI-потоке (clipboard-функции требуют STA/UI).
    ::PostMessage(window_, WM_APP + 0x101, 0, 0);
  });
}

void ClipboardManagerWin::OnClipboardChanged() {
  // Системное уведомление WM_CLIPBOARDUPDATE: пользователь мог скопировать
  // что-то новое. В safe-режиме проверяем, своё ли значение ещё в буфере.
  if (!has_pending_) return;
  if (mode_.load() != Mode::kSafe) return;
  if (!ClipboardMatchesHash()) {
    CancelPending();
  }
}

void ClipboardManagerWin::OnTimerExpired() {
  // Таймер истёк — выполняем фактическую очистку.
  if (!has_pending_) return;

  if (mode_.load() == Mode::kAggressive) {
    // Слепая очистка: затираем буфер без проверки.
    ClearClipboard();
    has_pending_ = false;
    return;
  }

  // Safe-режим: очищаем только если в буфере всё ещё наше значение.
  if (ClipboardMatchesHash()) {
    ClearClipboard();
  }
  has_pending_ = false;
}

bool ClipboardManagerWin::ClipboardMatchesHash() const {
  std::string expected;
  {
    std::lock_guard<std::mutex> lock(mu_);
    expected = pending_hash_;
  }
  if (expected.empty()) return false;
  std::string current = GetCurrentClipboardText();
  if (current.empty()) return false;
  return ComputeSha256(current) == expected;
}

void ClipboardManagerWin::ClearClipboard() {
  if (!::OpenClipboard(window_)) return;
  ::EmptyClipboard();
  ::CloseClipboard();
}

std::string ClipboardManagerWin::GetCurrentClipboardText() {
  if (!::OpenClipboard(nullptr)) return {};
  std::string out;
  HANDLE h = ::GetClipboardData(CF_UNICODETEXT);
  if (h) {
    const wchar_t* buf = static_cast<const wchar_t*>(::GlobalLock(h));
    if (buf) {
      int len = ::WideCharToMultiByte(CP_UTF8, 0, buf, -1, nullptr, 0, nullptr, nullptr);
      if (len > 0) {
        std::string s(len - 1, '\0');
        ::WideCharToMultiByte(CP_UTF8, 0, buf, -1, s.data(), len, nullptr, nullptr);
        out = std::move(s);
      }
      ::GlobalUnlock(h);
    }
  }
  ::CloseClipboard();
  return out;
}

std::string ClipboardManagerWin::ComputeSha256(const std::string& text) {
  HCRYPTPROV ctx = 0;
  HCRYPTHASH hash = 0;
  std::string result;
  if (!::CryptAcquireContextW(&ctx, nullptr, nullptr, PROV_RSA_AES,
                              CRYPT_VERIFYCONTEXT)) {
    return result;
  }
  if (!::CryptCreateHash(ctx, CALG_SHA_256, 0, 0, &hash)) {
    ::CryptReleaseContext(ctx, 0);
    return result;
  }
  if (!::CryptHashData(hash, reinterpret_cast<const BYTE*>(text.data()),
                       static_cast<DWORD>(text.size()), 0)) {
    ::CryptDestroyHash(hash);
    ::CryptReleaseContext(ctx, 0);
    return result;
  }
  BYTE bytes[32];
  DWORD len = 32;
  if (::CryptGetHashParam(hash, HP_HASHVAL, bytes, &len, 0)) {
    result = Hex(bytes, len);
  }
  ::CryptDestroyHash(hash);
  ::CryptReleaseContext(ctx, 0);
  return result;
}

std::string ClipboardManagerWin::Hex(const unsigned char* bytes, size_t len) {
  std::ostringstream oss;
  oss << std::hex << std::setfill('0');
  for (size_t i = 0; i < len; ++i) oss << std::setw(2) << static_cast<int>(bytes[i]);
  return oss.str();
}
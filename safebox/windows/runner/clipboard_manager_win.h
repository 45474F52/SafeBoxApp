#ifndef RUNNER_CLIPBOARD_MANAGER_WIN_H_
#define RUNNER_CLIPBOARD_MANAGER_WIN_H_

#include <flutter/plugin_registrar_windows.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <atomic>
#include <chrono>
#include <mutex>
#include <string>
#include <thread>

/// Clipboard guard для Windows:
///  - AddClipboardFormatListener → WM_CLIPBOARDUPDATE (safe-режим сравнивает SHA-256).
///  - Отдельный поток-таймер (не зависит от Flutter-engine).
///  - ExcludeClipboardContentFromMonitorProcessing + CanIncludeInClipboardHistory = false
///    исключают sensitive-значение из Win+V и cloud-буфера.
class ClipboardManagerWin {
 public:
  explicit ClipboardManagerWin(flutter::BinaryMessenger* messenger, HWND window);
  ~ClipboardManagerWin();

  ClipboardManagerWin(const ClipboardManagerWin&) = delete;
  ClipboardManagerWin& operator=(const ClipboardManagerWin&) = delete;

  /// Вызывается из WndProc при получении WM_CLIPBOARDUPDATE.
  /// Проверяет, не скопировал ли пользователь что-то новое (safe-режим).
  void OnClipboardChanged();

  /// Вызывается из WndProc при получении WM_APP + 0x101 (таймер истёк).
  /// Выполняет фактическую очистку буфера.
  void OnTimerExpired();

 private:
  enum class Mode { kSafe, kAggressive };

  // MethodChannel handlers.
  void OnMethodCall(const flutter::MethodCall<flutter::EncodableValue>& call,
                    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  // Внутренние методы.
  void CopySensitive(const std::string& text, const std::string& sha256, int ttl_ms);
  void ApplyConfig(bool enabled, int ttl_ms, Mode mode);
  void CancelPending();

  void ScheduleClear(int ttl_ms);
  void ClearTimerThread();
  bool ClipboardMatchesHash() const;
  void ClearClipboard();
  void MarkSensitiveInHistory();

  static std::string GetCurrentClipboardText();
  static std::string ComputeSha256(const std::string& text);
  static std::string Hex(const unsigned char* bytes, size_t len);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  HWND window_ = nullptr;

  // Конфиг.
  std::atomic<bool> enabled_{false};
  std::atomic<int> ttl_ms_{30000};
  std::atomic<Mode> mode_{Mode::kSafe};

  // Pending-состояние.
  mutable std::mutex mu_;
  std::string pending_hash_;
  std::atomic<bool> has_pending_{false};
  std::thread timer_thread_;
  std::atomic<bool> timer_stop_{true};

  // Registered clipboard formats.
  UINT fmt_clipboard_history_ = 0;
  UINT fmt_exclude_monitor_ = 0;
};

#endif  // RUNNER_CLIPBOARD_MANAGER_WIN_H_
#include "flutter_window.h"

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

// Win10 2004+: окно исключается из захвата (скриншоты/запись экрана).
#ifndef WDA_EXCLUDEFROMCAPTURE
#define WDA_EXCLUDEFROMCAPTURE 0x00000011
#endif

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  clipboard_ = std::make_unique<ClipboardManagerWin>(
      flutter_controller_->engine()->messenger(), GetHandle());

  // Защита скриншотов: немедленное применение через SetWindowDisplayAffinity.
  screenshot_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "safebox/screenshot_protection",
          &flutter::StandardMethodCodec::GetInstance());
  screenshot_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "setEnabled") {
          result->NotImplemented();
          return;
        }
        bool enabled = true;
        if (const auto* args =
                std::get_if<flutter::EncodableMap>(call.arguments())) {
          auto it = args->find(flutter::EncodableValue("enabled"));
          if (it != args->end()) {
            if (const auto* value = std::get_if<bool>(&it->second)) {
              enabled = *value;
            }
          }
        }
        BOOL ok = TRUE;
        if (enabled) {
          // 2004+: полное исключение из захвата; fallback — чёрное окно.
          ok = ::SetWindowDisplayAffinity(GetHandle(), WDA_EXCLUDEFROMCAPTURE);
          if (!ok) {
            ok = ::SetWindowDisplayAffinity(GetHandle(), WDA_MONITOR);
          }
        } else {
          ok = ::SetWindowDisplayAffinity(GetHandle(), WDA_NONE);
        }
        result->Success(flutter::EncodableValue(
            std::string(ok ? "applied" : "requiresRestart")));
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (show_on_first_frame_) {
      this->Show();
    }
  });

  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  screenshot_channel_.reset();
  clipboard_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::SetShowOnFirstFrame(bool show) {
  show_on_first_frame_ = show;
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_CLIPBOARDUPDATE:
      if (clipboard_) clipboard_->OnClipboardChanged();
      return 0;
    case WM_APP + 0x101:
      if (clipboard_) clipboard_->OnTimerExpired();
      return 0;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
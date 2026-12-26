#ifndef FLUTTER_CLIPBOARD_MANAGER_LINUX_H_
#define FLUTTER_CLIPBOARD_MANAGER_LINUX_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

#include <atomic>
#include <mutex>
#include <string>
#include <thread>

/// Linux clipboard guard:
///  - X11: XGetSelectionOwner (через GDK) сравнивает владельца с нашим окном;
///    если владелец сменился — pending не трогаем.
///  - Wayland: нет API для чтения чужого буфера без прав wlroots.
///    Fallback: помечаем «скопировали сами», очищаем слепо по таймеру.
///    UI предупреждает пользователя об этом ограничении.
class ClipboardManagerLinux {
 public:
  ClipboardManagerLinux(FlBinaryMessenger* messenger, GtkWindow* window);
  ~ClipboardManagerLinux();

  ClipboardManagerLinux(const ClipboardManagerLinux&) = delete;
  ClipboardManagerLinux& operator=(const ClipboardManagerLinux&) = delete;

 private:
  enum class Mode { kSafe, kAggressive };

  static void HandleMethodCall(FlMethodChannel* channel,
                               FlMethodCall* method_call,
                               gpointer user_data);

  void CopySensitive(const std::string& text,
                     const std::string& sha256,
                     int ttl_ms);
  void ApplyConfig(bool enabled, int ttl_ms, Mode mode);
  void CancelPending();

  void ScheduleClear(int ttl_ms);
  bool IsOwner() const;
  std::string ReadClipboardText() const;
  void ClearClipboard();
  static std::string ComputeSha256(const std::string& text);
  static bool IsWayland();

  FlMethodChannel* channel_ = nullptr;
  GtkWindow* window_ = nullptr;
  GtkClipboard* clipboard_ = nullptr;
  bool wayland_ = false;

  std::atomic<bool> enabled_{false};
  std::atomic<int> ttl_ms_{30000};
  std::atomic<Mode> mode_{Mode::kSafe};

  mutable std::mutex mu_;
  std::string pending_hash_;
  std::atomic<bool> has_pending_{false};
  std::atomic<bool> copied_by_us_{false};

  std::thread timer_thread_;
  std::atomic<bool> timer_stop_{true};
};

#endif  // FLUTTER_CLIPBOARD_MANAGER_LINUX_H_
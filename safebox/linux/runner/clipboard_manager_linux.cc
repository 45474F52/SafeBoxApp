#include "clipboard_manager_linux.h"

#include <openssl/evp.h>

#include <chrono>
#include <cstring>
#include <iomanip>
#include <sstream>

#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif
#ifdef GDK_WINDOWING_WAYLAND
#include <gdk/gdkwayland.h>
#endif

namespace {
constexpr char kChannelName[] = "safebox/clipboard";
}

ClipboardManagerLinux::ClipboardManagerLinux(FlBinaryMessenger* messenger, GtkWindow* window)
    : window_(window) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  channel_ = fl_method_channel_new(messenger, kChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      channel_, HandleMethodCall, this, nullptr);

  clipboard_ = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  wayland_ = IsWayland();
}

ClipboardManagerLinux::~ClipboardManagerLinux() {
  {
    std::lock_guard<std::mutex> lock(mu_);
    timer_stop_ = true;
  }
  if (timer_thread_.joinable()) timer_thread_.join();
  if (channel_) g_object_unref(channel_);
}

bool ClipboardManagerLinux::IsWayland() {
  GdkDisplay* display = gdk_display_get_default();
  if (!display) return false;
#ifdef GDK_WINDOWING_WAYLAND
  if (GDK_IS_WAYLAND_DISPLAY(display)) return true;
#endif
  const char* session = g_getenv("XDG_SESSION_TYPE");
  if (session && g_strcmp0(session, "wayland") == 0) return true;
  return g_getenv("WAYLAND_DISPLAY") != nullptr;
}

void ClipboardManagerLinux::HandleMethodCall(FlMethodChannel* /*channel*/,
                                             FlMethodCall* method_call,
                                             gpointer user_data) {
  auto* self = static_cast<ClipboardManagerLinux*>(user_data);
  const gchar* name = fl_method_call_get_name(method_call);
  FlValue* args = fl_method_call_get_args(method_call);

  if (g_strcmp0(name, "copySensitive") == 0) {
    const gchar* text = nullptr;
    const gchar* hash = nullptr;
    int ttl_ms = -1;
    if (fl_value_get_type(args) == FL_VALUE_TYPE_MAP) {
      FlValue* t = fl_value_lookup_string(args, "text");
      if (t && fl_value_get_type(t) == FL_VALUE_TYPE_STRING)
        text = fl_value_get_string(t);
      FlValue* h = fl_value_lookup_string(args, "hash");
      if (h && fl_value_get_type(h) == FL_VALUE_TYPE_STRING)
        hash = fl_value_get_string(h);
      FlValue* ms = fl_value_lookup_string(args, "ttlMs");
      if (ms && fl_value_get_type(ms) == FL_VALUE_TYPE_INT)
        ttl_ms = static_cast<int>(fl_value_get_int(ms));
    }
    if (text) {
      self->CopySensitive(text, hash ? hash : "", ttl_ms);
      fl_method_call_success(method_call, fl_value_new_bool(true));
    } else {
      fl_method_call_error(method_call, "INVALID_ARG", "text missing", nullptr);
    }
  } else if (g_strcmp0(name, "applyConfig") == 0) {
    bool enabled = self->enabled_.load();
    int ttl_ms = self->ttl_ms_.load();
    Mode mode = self->mode_.load();
    if (fl_value_get_type(args) == FL_VALUE_TYPE_MAP) {
      FlValue* e = fl_value_lookup_string(args, "enabled");
      if (e && fl_value_get_type(e) == FL_VALUE_TYPE_BOOL)
        enabled = fl_value_get_bool(e);
      FlValue* m = fl_value_lookup_string(args, "ttlMs");
      if (m && fl_value_get_type(m) == FL_VALUE_TYPE_INT)
        ttl_ms = static_cast<int>(fl_value_get_int(m));
      FlValue* md = fl_value_lookup_string(args, "mode");
      if (md && fl_value_get_type(md) == FL_VALUE_TYPE_STRING) {
        mode = (g_strcmp0(fl_value_get_string(md), "aggressive") == 0)
                   ? Mode::kAggressive
                   : Mode::kSafe;
      }
    }
    self->ApplyConfig(enabled, ttl_ms, mode);
    fl_method_call_success(method_call, fl_value_new_bool(true));
  } else if (g_strcmp0(name, "cancelPendingClear") == 0) {
    self->CancelPending();
    fl_method_call_success(method_call, fl_value_new_bool(true));
  } else {
    fl_method_call_not_implemented(method_call);
  }
}

void ClipboardManagerLinux::CopySensitive(const std::string& text,
                                          const std::string& sha256,
                                          int ttl_ms) {
  if (!clipboard_) return;
  gtk_clipboard_set_text(clipboard_, text.c_str(), static_cast<gint>(text.size()));
  copied_by_us_ = true;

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

void ClipboardManagerLinux::ApplyConfig(bool enabled, int ttl_ms, Mode mode) {
  enabled_ = enabled;
  ttl_ms_ = std::clamp(ttl_ms, 10000, 120000);
  mode_ = mode;
}

void ClipboardManagerLinux::CancelPending() {
  {
    std::lock_guard<std::mutex> lock(mu_);
    pending_hash_.clear();
    timer_stop_ = true;
  }
  has_pending_ = false;
  if (timer_thread_.joinable()) timer_thread_.join();
}

void ClipboardManagerLinux::ScheduleClear(int ttl_ms) {
  if (timer_thread_.joinable()) timer_thread_.join();
  timer_stop_ = false;
  timer_thread_ = std::thread([this, ttl_ms]() {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(ttl_ms);
    while (std::chrono::steady_clock::now() < deadline) {
      if (timer_stop_) return;
      std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }
    if (timer_stop_) return;
    // Dispatch в main loop GTK для операций с clipboard.
    g_idle_add([](gpointer data) -> gint {
      auto* self = static_cast<ClipboardManagerLinux*>(data);
      if (self->mode_.load() == Mode::kAggressive || self->wayland_) {
        if (self->copied_by_us_) self->ClearClipboard();
      } else if (self->IsOwner()) {
        std::string current = self->ReadClipboardText();
        std::string expected;
        {
          std::lock_guard<std::mutex> lock(self->mu_);
          expected = self->pending_hash_;
        }
        if (!expected.empty() && ComputeSha256(current) == expected) {
          self->ClearClipboard();
        }
      }
      self->has_pending_ = false;
      self->copied_by_us_ = false;
      return G_SOURCE_REMOVE;
    }, this);
  });
}

bool ClipboardManagerLinux::IsOwner() const {
#ifdef GDK_WINDOWING_X11
  GdkDisplay* display = gdk_display_get_default();
  if (!display || !GDK_IS_X11_DISPLAY(display)) return false;
  Display* xdisplay = gdk_x11_display_get_xdisplay(display);
  if (!xdisplay) return false;
  GdkWindow* win = gtk_widget_get_window(GTK_WIDGET(window_));
  if (!win) return false;
  Window owner = XGetSelectionOwner(xdisplay, gdk_x11_get_xatom_by_name("CLIPBOARD"));
  return owner == gdk_x11_window_get_xid(win);
#else
  return copied_by_us_;
#endif
}

std::string ClipboardManagerLinux::ReadClipboardText() const {
  if (!clipboard_) return {};
  gchar* text = gtk_clipboard_wait_for_text(clipboard_);
  if (!text) return {};
  std::string out(text);
  g_free(text);
  return out;
}

void ClipboardManagerLinux::ClearClipboard() {
  if (!clipboard_) return;
  gtk_clipboard_clear(clipboard_);
  // Пустой текст — чтобы GTK не оставлял предыдущее содержимое в истории.
  gtk_clipboard_set_text(clipboard_, "", 0);
}

std::string ClipboardManagerLinux::ComputeSha256(const std::string& text) {
  EVP_MD_CTX* ctx = EVP_MD_CTX_new();
  if (!ctx) return {};
  if (EVP_DigestInit_ex(ctx, EVP_sha256(), nullptr) != 1) {
    EVP_MD_CTX_free(ctx);
    return {};
  }
  if (EVP_DigestUpdate(ctx, text.data(), text.size()) != 1) {
    EVP_MD_CTX_free(ctx);
    return {};
  }
  unsigned char buf[EVP_MAX_MD_SIZE];
  unsigned int len = 0;
  if (EVP_DigestFinal_ex(ctx, buf, &len) != 1) {
    EVP_MD_CTX_free(ctx);
    return {};
  }
  EVP_MD_CTX_free(ctx);
  std::ostringstream oss;
  oss << std::hex << std::setfill('0');
  for (unsigned int i = 0; i < len; ++i) oss << std::setw(2) << static_cast<int>(buf[i]);
  return oss.str();
}
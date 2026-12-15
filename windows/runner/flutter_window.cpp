#include "flutter_window.h"

#include <optional>
#include <string>
#include <cmath>
#include <dwmapi.h>
#include <mmdeviceapi.h>
#include <shellapi.h>
#include <wrl/client.h>
#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>

#include "flutter/generated_plugin_registrant.h"
#include "utils.h"

namespace {

class ComApartment {
 public:
  ComApartment() : status_(CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED)) {}
  ~ComApartment() {
    if (SUCCEEDED(status_)) CoUninitialize();
  }
  bool available() const {
    return SUCCEEDED(status_) || status_ == RPC_E_CHANGED_MODE;
  }

 private:
  HRESULT status_;
};

std::optional<std::string> DefaultMicrophoneId() {
  ComApartment apartment;
  if (!apartment.available()) return std::nullopt;

  Microsoft::WRL::ComPtr<IMMDeviceEnumerator> enumerator;
  if (FAILED(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr,
                              CLSCTX_INPROC_SERVER,
                              IID_PPV_ARGS(enumerator.GetAddressOf())))) {
    return std::nullopt;
  }
  Microsoft::WRL::ComPtr<IMMDevice> microphone;
  // Voice calls should use the communications default, not device-list index 0.
  HRESULT status = enumerator->GetDefaultAudioEndpoint(
      eCapture, eCommunications, microphone.GetAddressOf());
  if (FAILED(status)) {
    status = enumerator->GetDefaultAudioEndpoint(
        eCapture, eConsole, microphone.ReleaseAndGetAddressOf());
  }
  if (FAILED(status)) return std::nullopt;

  LPWSTR endpoint_id = nullptr;
  if (FAILED(microphone->GetId(&endpoint_id))) return std::nullopt;
  const std::string id = Utf8FromUtf16(endpoint_id);
  CoTaskMemFree(endpoint_id);
  return id.empty() ? std::nullopt : std::make_optional(id);
}

// Not in older SDKs: keeps a window out of screen captures (Windows 10 2004+).
#ifndef WDA_EXCLUDEFROMCAPTURE
#define WDA_EXCLUDEFROMCAPTURE 0x00000011
#endif

// Polls the pointer while the sharing bar takes clicks only on itself.
constexpr UINT_PTR kClickThroughTimer = 0x5245;

// See-through window contents, as window_manager's transparent background:
// the undocumented accent policy that DWM honours since Windows 10.
void SetAccentTransparent(HWND window, bool transparent) {
  struct AccentPolicy {
    int state;
    int flags;
    int color;
    int animation;
  };
  struct CompositionData {
    int attribute;
    PVOID data;
    SIZE_T size;
  };
  using SetAttribute = BOOL(WINAPI*)(HWND, CompositionData*);
  HMODULE user32 = GetModuleHandleW(L"user32.dll");
  if (!user32) return;
  auto set_attribute = reinterpret_cast<SetAttribute>(
      GetProcAddress(user32, "SetWindowCompositionAttribute"));
  if (!set_attribute) return;
  // 2: ACCENT_ENABLE_TRANSPARENTGRADIENT, 0: ACCENT_DISABLED.
  AccentPolicy policy = {transparent ? 2 : 0, 2, 0, 0};
  CompositionData data = {19 /* WCA_ACCENT_POLICY */, &policy, sizeof(policy)};
  set_attribute(window, &data);
  if (transparent) {
    MARGINS margins = {-1, -1, -1, -1};
    DwmExtendFrameIntoClientArea(window, &margins);
  }
}

// The monitor that libwebrtc means by a screen id: its index among the
// display devices, as in its screen list. False when there is none.
bool ScreenRect(const std::string& screen_id, RECT* rect) {
  DWORD index = 0;
  try {
    const long long id = std::stoll(screen_id);
    if (id < 0) return false;
    index = static_cast<DWORD>(id);
  } catch (...) {
    return false;
  }
  DISPLAY_DEVICEW device = {};
  device.cb = sizeof(device);
  if (!EnumDisplayDevicesW(nullptr, index, &device, 0) ||
      !(device.StateFlags & DISPLAY_DEVICE_ACTIVE)) {
    return false;
  }
  DEVMODEW mode = {};
  mode.dmSize = sizeof(mode);
  if (!EnumDisplaySettingsExW(device.DeviceName, ENUM_CURRENT_SETTINGS, &mode,
                              0)) {
    return false;
  }
  rect->left = mode.dmPosition.x;
  rect->top = mode.dmPosition.y;
  rect->right = rect->left + static_cast<LONG>(mode.dmPelsWidth);
  rect->bottom = rect->top + static_cast<LONG>(mode.dmPelsHeight);
  return true;
}

const flutter::EncodableValue* Argument(const flutter::EncodableValue* args,
                                        const char* key) {
  const auto* map = std::get_if<flutter::EncodableMap>(args);
  if (!map) return nullptr;
  const auto it = map->find(flutter::EncodableValue(key));
  return it == map->end() ? nullptr : &it->second;
}

double AsDouble(const flutter::EncodableValue& value) {
  if (const auto* d = std::get_if<double>(&value)) return *d;
  if (const auto* i = std::get_if<int32_t>(&value)) return *i;
  if (const auto* l = std::get_if<int64_t>(&value)) return static_cast<double>(*l);
  return 0;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  audio_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "reisub_meeting/audio",
      &flutter::StandardMethodCodec::GetInstance());
  audio_channel_->SetMethodCallHandler(
      [](const flutter::MethodCall<flutter::EncodableValue>& call,
         std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() != "getDefaultMicrophoneId") {
          result->NotImplemented();
          return;
        }
        const auto id = DefaultMicrophoneId();
        if (!id) {
          result->Error("WindowsMicrophoneNotFound",
                        "The Windows default microphone was not found. "
                        "Select an input device in Sound settings.");
          return;
        }
        result->Success(flutter::EncodableValue(*id));
      });
  privacy_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "reisub_meeting/privacy",
      &flutter::StandardMethodCodec::GetInstance());
  privacy_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        const wchar_t* uri = nullptr;
        if (call.method_name() == "openCameraSettings") {
          uri = L"ms-settings:privacy-webcam";
        } else if (call.method_name() == "openMicrophoneSettings") {
          uri = L"ms-settings:privacy-microphone";
        } else {
          result->NotImplemented();
          return;
        }
        // Open only the requested Settings page; never change consent itself.
        const auto status = reinterpret_cast<INT_PTR>(
            ShellExecuteW(GetHandle(), L"open", uri, nullptr, nullptr, SW_SHOWNORMAL));
        result->Success(flutter::EncodableValue(status > 32));
      });
  share_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(),
      "reisub_meeting/share_overlay",
      &flutter::StandardMethodCodec::GetInstance());
  share_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        HandleShareCall(call, std::move(result));
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  KillTimer(GetHandle(), kClickThroughTimer);
  audio_channel_ = nullptr;
  privacy_channel_ = nullptr;
  share_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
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
    case WM_TIMER:
      if (wparam == kClickThroughTimer) {
        UpdateClickThrough();
        return 0;
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

void FlutterWindow::HandleShareCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  HWND window = GetHandle();
  const auto* args = call.arguments();
  const std::string& method = call.method_name();
  if (method == "setTransparent") {
    const auto* on = std::get_if<bool>(args);
    SetAccentTransparent(window, on && *on);
    result->Success();
  } else if (method == "setExcludedFromCapture") {
    const auto* on = std::get_if<bool>(args);
    const bool exclude = on && *on;
    const BOOL done = SetWindowDisplayAffinity(
        window, exclude ? WDA_EXCLUDEFROMCAPTURE : WDA_NONE);
    result->Success(flutter::EncodableValue(exclude && done != FALSE));
  } else if (method == "moveToScreen") {
    const auto* id = Argument(args, "screenId");
    const auto* text = id ? std::get_if<std::string>(id) : nullptr;
    RECT screen;
    if (!text || !ScreenRect(*text, &screen)) {
      result->Success(flutter::EncodableValue(false));
      return;
    }
    // Into the middle of that monitor: full screen then covers it.
    RECT current;
    GetWindowRect(window, &current);
    const LONG width = current.right - current.left;
    const LONG height = current.bottom - current.top;
    const LONG x = screen.left + (screen.right - screen.left - width) / 2;
    const LONG y = screen.top + (screen.bottom - screen.top - height) / 2;
    SetWindowPos(window, nullptr, x, y, 0, 0,
                 SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
    result->Success(flutter::EncodableValue(true));
  } else if (method == "setInteractiveRegion") {
    interactive_rects_.clear();
    const auto* list = std::get_if<flutter::EncodableList>(args);
    if (!list) {
      // Every click is the window's again.
      region_active_ = false;
      KillTimer(window, kClickThroughTimer);
      SetClickThrough(false);
      result->Success();
      return;
    }
    // Logical pixels from Flutter, physical here.
    const double scale = FlutterDesktopGetDpiForHWND(window) / 96.0;
    for (const auto& item : *list) {
      const auto* values = std::get_if<flutter::EncodableList>(&item);
      if (!values || values->size() != 4) continue;
      const double left = AsDouble((*values)[0]) * scale;
      const double top = AsDouble((*values)[1]) * scale;
      const double width = AsDouble((*values)[2]) * scale;
      const double height = AsDouble((*values)[3]) * scale;
      interactive_rects_.push_back(
          {static_cast<LONG>(std::floor(left)), static_cast<LONG>(std::floor(top)),
           static_cast<LONG>(std::ceil(left + width)),
           static_cast<LONG>(std::ceil(top + height))});
    }
    region_active_ = true;
    SetTimer(window, kClickThroughTimer, 30, nullptr);
    UpdateClickThrough();
    result->Success();
  } else {
    result->NotImplemented();
  }
}

// Clicks pass through the window unless the pointer is over the bar. A
// window cannot pass on some clicks and keep others, so the choice follows
// the pointer.
void FlutterWindow::UpdateClickThrough() {
  if (!region_active_) return;
  POINT cursor;
  if (!GetCursorPos(&cursor)) return;
  ScreenToClient(GetHandle(), &cursor);
  bool over = false;
  for (const auto& rect : interactive_rects_) {
    if (PtInRect(&rect, cursor)) {
      over = true;
      break;
    }
  }
  SetClickThrough(!over);
}

void FlutterWindow::SetClickThrough(bool through) {
  if (through == click_through_) return;
  click_through_ = through;
  HWND window = GetHandle();
  LONG style = GetWindowLong(window, GWL_EXSTYLE);
  if (through) {
    style |= WS_EX_LAYERED | WS_EX_TRANSPARENT;
  } else {
    style &= ~(WS_EX_LAYERED | WS_EX_TRANSPARENT);
  }
  SetWindowLong(window, GWL_EXSTYLE, style);
  // A layered window shows nothing until its opacity is set.
  if (through) SetLayeredWindowAttributes(window, 0, 255, LWA_ALPHA);
}

#include "printer_channel.h"

#include <devguid.h>
#include <flutter/standard_method_codec.h>
#include <setupapi.h>
#include <winspool.h>

#include <algorithm>
#include <cstdint>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <system_error>
#include <thread>
#include <utility>
#include <vector>

namespace {

struct DeviceEntry {
  std::string name;
  std::string id;
  std::string detail;
};

struct Completion {
  std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result;
  std::unique_ptr<flutter::EncodableValue> value;
  std::string error_code;
  std::string error_message;
};

std::wstring ToLower(std::wstring text) {
  for (auto& ch : text) {
    if (ch >= L'A' && ch <= L'Z') {
      ch = static_cast<wchar_t>(ch - L'A' + L'a');
    }
  }
  return text;
}

std::string Utf8FromWide(const std::wstring& text) {
  if (text.empty()) return std::string();
  int size = WideCharToMultiByte(CP_UTF8, 0, text.data(),
                                 static_cast<int>(text.size()), nullptr, 0,
                                 nullptr, nullptr);
  if (size <= 0) return std::string();
  std::string out(static_cast<size_t>(size), '\0');
  WideCharToMultiByte(CP_UTF8, 0, text.data(),
                      static_cast<int>(text.size()), &out[0], size, nullptr,
                      nullptr);
  return out;
}

std::wstring WideFromUtf8(const std::string& text) {
  if (text.empty()) return std::wstring();
  int size = MultiByteToWideChar(CP_UTF8, 0, text.data(),
                                 static_cast<int>(text.size()), nullptr, 0);
  if (size <= 0) return std::wstring();
  std::wstring out(static_cast<size_t>(size), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.data(),
                      static_cast<int>(text.size()), &out[0], size);
  return out;
}

std::wstring ExtractComPort(const std::wstring& text) {
  for (size_t i = 0; i + 4 <= text.size(); ++i) {
    if ((text[i] == L'C' || text[i] == L'c') &&
        (text[i + 1] == L'O' || text[i + 1] == L'o') &&
        (text[i + 2] == L'M' || text[i + 2] == L'm')) {
      size_t end = i + 3;
      while (end < text.size() && text[end] >= L'0' && text[end] <= L'9') {
        ++end;
      }
      if (end > i + 3) {
        return L"COM" + text.substr(i + 3, end - (i + 3));
      }
    }
  }
  return std::wstring();
}

void SetWinError(DWORD err,
                 const char* fallback,
                 std::string* code,
                 std::string* message) {
  std::string detail = std::system_category().message(static_cast<int>(err));
  if (detail.empty()) detail = fallback;
  if (err == ERROR_ACCESS_DENIED) {
    *code = "PERMISSION";
  } else if (err == ERROR_INVALID_PRINTER_NAME || err == ERROR_INVALID_HANDLE ||
             err == ERROR_FILE_NOT_FOUND || err == ERROR_PATH_NOT_FOUND) {
    *code = "NOT_FOUND";
  } else if (err == ERROR_TIMEOUT || err == ERROR_OPERATION_ABORTED) {
    *code = "TIMEOUT";
  } else {
    *code = "PRINT_FAILED";
  }
  *message = detail + " (" + std::to_string(err) + ")";
}

bool ListBluetoothPorts(std::vector<DeviceEntry>* devices,
                        std::string* code,
                        std::string* message) {
  devices->clear();
  std::set<std::wstring> seen;
  HDEVINFO dev_info =
      SetupDiGetClassDevsW(&GUID_DEVCLASS_PORTS, nullptr, nullptr, DIGCF_PRESENT);
  if (dev_info != INVALID_HANDLE_VALUE) {
    SP_DEVINFO_DATA data{};
    for (DWORD index = 0;; ++index) {
      data.cbSize = sizeof(SP_DEVINFO_DATA);
      if (!SetupDiEnumDeviceInfo(dev_info, index, &data)) break;
      wchar_t friendly[512] = {0};
      DWORD type = 0;
      DWORD size = 0;
      bool has_friendly = SetupDiGetDeviceRegistryPropertyW(
                              dev_info, &data, SPDRP_FRIENDLYNAME, &type,
                              reinterpret_cast<PBYTE>(friendly),
                              sizeof(friendly), &size) != 0;
      std::wstring friendly_str = has_friendly ? std::wstring(friendly) : L"";
      wchar_t enumerator[256] = {0};
      type = 0;
      size = 0;
      bool has_enum = SetupDiGetDeviceRegistryPropertyW(
                          dev_info, &data, SPDRP_ENUMERATOR_NAME, &type,
                          reinterpret_cast<PBYTE>(enumerator),
                          sizeof(enumerator), &size) != 0;
      std::wstring enum_str = has_enum ? std::wstring(enumerator) : L"";
      std::wstring lower_friendly = ToLower(friendly_str);
      std::wstring lower_enum = ToLower(enum_str);
      bool is_bluetooth =
          lower_friendly.find(L"bluetooth") != std::wstring::npos ||
          lower_enum.find(L"bth") != std::wstring::npos;
      if (!is_bluetooth) continue;
      std::wstring com = ExtractComPort(friendly_str);
      if (com.empty() || !seen.insert(com).second) continue;
      std::wstring name = friendly_str.empty() ? com : friendly_str;
      devices->push_back(
          {Utf8FromWide(name), Utf8FromWide(com),
           Utf8FromWide(L"Porta serial Bluetooth")});
    }
    SetupDiDestroyDeviceInfoList(dev_info);
  }

  HKEY key = nullptr;
  if (RegOpenKeyExW(HKEY_LOCAL_MACHINE, L"HARDWARE\\DEVICEMAP\\SERIALCOMM",
                    0, KEY_READ, &key) == ERROR_SUCCESS) {
    for (DWORD index = 0;; ++index) {
      wchar_t name_buf[512];
      BYTE data_buf[256];
      DWORD name_len = sizeof(name_buf) / sizeof(wchar_t);
      DWORD data_len = sizeof(data_buf);
      DWORD type = 0;
      LONG rc = RegEnumValueW(key, index, name_buf, &name_len, nullptr, &type,
                              data_buf, &data_len);
      if (rc == ERROR_NO_MORE_ITEMS) break;
      if (rc != ERROR_SUCCESS || type != REG_SZ) continue;
      std::wstring value_name(name_buf, name_len);
      std::wstring lower_name = ToLower(value_name);
      if (lower_name.find(L"bth") == std::wstring::npos &&
          lower_name.find(L"bluetooth") == std::wstring::npos) {
        continue;
      }
      std::wstring com(reinterpret_cast<wchar_t*>(data_buf),
                       data_len / sizeof(wchar_t));
      while (!com.empty() && com.back() == L'\0') com.pop_back();
      if (com.empty() || !seen.insert(com).second) continue;
      devices->push_back(
          {Utf8FromWide(L"Bluetooth (" + com + L")"), Utf8FromWide(com),
           Utf8FromWide(L"Porta serial Bluetooth")});
    }
    RegCloseKey(key);
  }

  std::sort(devices->begin(), devices->end(),
            [](const DeviceEntry& a, const DeviceEntry& b) {
              return ToLower(WideFromUtf8(a.name)) <
                     ToLower(WideFromUtf8(b.name));
            });
  code->clear();
  message->clear();
  return true;
}

bool ListUsbPrinters(std::vector<DeviceEntry>* devices,
                     std::string* code,
                     std::string* message) {
  devices->clear();
  DWORD needed = 0;
  DWORD returned = 0;
  EnumPrintersW(PRINTER_ENUM_LOCAL | PRINTER_ENUM_CONNECTIONS, nullptr, 2,
                nullptr, 0, &needed, &returned);
  if (needed == 0) {
    code->clear();
    message->clear();
    return true;
  }
  std::vector<BYTE> buffer(needed);
  if (!EnumPrintersW(PRINTER_ENUM_LOCAL | PRINTER_ENUM_CONNECTIONS, nullptr, 2,
                     buffer.data(), needed, &needed, &returned)) {
    DWORD err = GetLastError();
    SetWinError(err, "EnumPrintersW", code, message);
    return false;
  }
  auto* info = reinterpret_cast<PRINTER_INFO_2W*>(buffer.data());
  for (DWORD i = 0; i < returned; ++i) {
    std::wstring name = info[i].pPrinterName ? info[i].pPrinterName : L"";
    if (name.empty()) continue;
    std::wstring lower = ToLower(name);
    if (lower.rfind(L"microsoft ", 0) == 0 || lower == L"fax" ||
        lower.find(L"onenote") != std::wstring::npos) {
      continue;
    }
    std::wstring port = info[i].pPortName ? info[i].pPortName : L"";
    std::wstring detail =
        port.empty() ? L"Fila de impressão do Windows"
                     : L"Fila do Windows · " + port;
    devices->push_back(
        {Utf8FromWide(name), Utf8FromWide(name), Utf8FromWide(detail)});
  }
  std::sort(devices->begin(), devices->end(),
            [](const DeviceEntry& a, const DeviceEntry& b) {
              return ToLower(WideFromUtf8(a.name)) <
                     ToLower(WideFromUtf8(b.name));
            });
  code->clear();
  message->clear();
  return true;
}

bool PrintRawQueue(const std::wstring& queue,
                   const std::vector<uint8_t>& bytes,
                   std::string* code,
                   std::string* message) {
  HANDLE printer = nullptr;
  if (!OpenPrinterW(const_cast<LPWSTR>(queue.c_str()), &printer, nullptr)) {
    SetWinError(GetLastError(), "OpenPrinterW", code, message);
    return false;
  }
  DOC_INFO_1W doc{};
  doc.pDocName = const_cast<LPWSTR>(L"POS ESC/POS");
  doc.pOutputFile = nullptr;
  doc.pDatatype = const_cast<LPWSTR>(L"RAW");
  bool ok = true;
  bool doc_started = false;
  DWORD err = 0;
  if (StartDocPrinterW(printer, 1, reinterpret_cast<LPBYTE>(&doc)) == 0) {
    err = GetLastError();
    ok = false;
  } else {
    doc_started = true;
  }
  bool page_started = false;
  if (ok) {
    page_started = StartPagePrinter(printer) != 0;
    if (!page_started) {
      err = GetLastError();
      ok = false;
    }
  }
  if (ok) {
    size_t offset = 0;
    while (offset < bytes.size()) {
      DWORD chunk = static_cast<DWORD>(
          std::min<size_t>(bytes.size() - offset, 65536));
      DWORD written = 0;
      if (!WritePrinter(printer, const_cast<uint8_t*>(bytes.data() + offset),
                        chunk, &written)) {
        err = GetLastError();
        ok = false;
        break;
      }
      if (written == 0) {
        err = ERROR_WRITE_FAULT;
        ok = false;
        break;
      }
      offset += written;
    }
  }
  if (page_started) EndPagePrinter(printer);
  if (doc_started) EndDocPrinter(printer);
  ClosePrinter(printer);
  if (!ok) {
    SetWinError(err, "WritePrinter", code, message);
    return false;
  }
  code->clear();
  message->clear();
  return true;
}

bool PrintComPort(const std::wstring& port,
                  const std::vector<uint8_t>& bytes,
                  std::string* code,
                  std::string* message) {
  std::wstring lower_port = ToLower(port);
  if (lower_port.size() < 4 || lower_port.substr(0, 3) != L"com") {
    *code = "NOT_FOUND";
    *message = "Invalid COM port";
    return false;
  }
  for (size_t i = 3; i < lower_port.size(); ++i) {
    if (lower_port[i] < L'0' || lower_port[i] > L'9') {
      *code = "NOT_FOUND";
      *message = "Invalid COM port";
      return false;
    }
  }
  std::wstring path = L"\\\\.\\" + port;
  HANDLE handle = CreateFileW(path.c_str(), GENERIC_READ | GENERIC_WRITE, 0,
                              nullptr, OPEN_EXISTING, 0, nullptr);
  if (handle == INVALID_HANDLE_VALUE) {
    SetWinError(GetLastError(), "CreateFileW", code, message);
    return false;
  }
  DCB dcb{};
  dcb.DCBlength = sizeof(dcb);
  if (GetCommState(handle, &dcb)) {
    dcb.BaudRate = CBR_115200;
    dcb.ByteSize = 8;
    dcb.Parity = NOPARITY;
    dcb.StopBits = ONESTOPBIT;
    dcb.fBinary = TRUE;
    dcb.fParity = FALSE;
    dcb.fOutxCtsFlow = FALSE;
    dcb.fOutxDsrFlow = FALSE;
    dcb.fDtrControl = DTR_CONTROL_ENABLE;
    dcb.fRtsControl = RTS_CONTROL_ENABLE;
    dcb.fOutX = FALSE;
    dcb.fInX = FALSE;
    SetCommState(handle, &dcb);
  }
  COMMTIMEOUTS timeouts{};
  timeouts.WriteTotalTimeoutMultiplier = 0;
  timeouts.WriteTotalTimeoutConstant = 5000;
  SetCommTimeouts(handle, &timeouts);
  bool ok = true;
  DWORD err = 0;
  size_t offset = 0;
  while (offset < bytes.size()) {
    DWORD chunk = static_cast<DWORD>(
        std::min<size_t>(bytes.size() - offset, 4096));
    DWORD written = 0;
    if (!WriteFile(handle, bytes.data() + offset, chunk, &written, nullptr)) {
      err = GetLastError();
      ok = false;
      break;
    }
    if (written == 0) {
      err = ERROR_WRITE_FAULT;
      ok = false;
      break;
    }
    offset += written;
  }
  FlushFileBuffers(handle);
  CloseHandle(handle);
  if (!ok) {
    SetWinError(err, "WriteFile", code, message);
    return false;
  }
  code->clear();
  message->clear();
  return true;
}

flutter::EncodableValue DevicesToValue(const std::vector<DeviceEntry>& devices) {
  flutter::EncodableList list;
  for (const auto& d : devices) {
    flutter::EncodableMap map;
    map[flutter::EncodableValue(std::string("name"))] =
        flutter::EncodableValue(d.name);
    map[flutter::EncodableValue(std::string("address"))] =
        flutter::EncodableValue(d.id);
    map[flutter::EncodableValue(std::string("device_name"))] =
        flutter::EncodableValue(d.id);
    map[flutter::EncodableValue(std::string("detail"))] =
        flutter::EncodableValue(d.detail);
    list.push_back(flutter::EncodableValue(std::move(map)));
  }
  return flutter::EncodableValue(std::move(list));
}

void PostCompletion(HWND hwnd, std::unique_ptr<Completion> completion) {
  LPARAM param = reinterpret_cast<LPARAM>(completion.get());
  if (!PostMessage(hwnd, PrinterChannel::kResultMessage, 0, param)) {
    return;
  }
  completion.release();
}

}  // namespace

PrinterChannel::PrinterChannel(flutter::BinaryMessenger* messenger, HWND hwnd)
    : channel_(std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger,
          "pos_staff/printer",
          &flutter::StandardMethodCodec::GetInstance())),
      hwnd_(hwnd) {
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) { HandleMethodCall(call, std::move(result)); });
}

PrinterChannel::~PrinterChannel() {
  if (channel_) channel_->SetMethodCallHandler(nullptr);
}

void PrinterChannel::HandleResultMessage(WPARAM wparam, LPARAM lparam) {
  (void)wparam;
  auto* completion = reinterpret_cast<Completion*>(lparam);
  if (!completion) return;
  std::unique_ptr<Completion> owned(completion);
  if (!owned->result) return;
  if (!owned->error_code.empty()) {
    owned->result->Error(owned->error_code, owned->error_message);
  } else if (owned->value) {
    owned->result->Success(*owned->value);
  } else {
    owned->result->Success();
  }
}

void PrinterChannel::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string method = call.method_name();
  const flutter::EncodableValue* args = call.arguments();
  const flutter::EncodableMap* map =
      args ? std::get_if<flutter::EncodableMap>(args) : nullptr;

  auto get_string = [map](const char* key) -> std::string {
    if (!map) return std::string();
    auto it = map->find(flutter::EncodableValue(std::string(key)));
    if (it == map->end()) return std::string();
    const auto* value = std::get_if<std::string>(&it->second);
    return value ? *value : std::string();
  };
  auto get_bytes = [map](const char* key) -> std::vector<uint8_t> {
    if (!map) return std::vector<uint8_t>();
    auto it = map->find(flutter::EncodableValue(std::string(key)));
    if (it == map->end()) return std::vector<uint8_t>();
    const auto* value = std::get_if<std::vector<uint8_t>>(&it->second);
    return value ? *value : std::vector<uint8_t>();
  };

  if (method == "listBluetoothDevices" || method == "listUsbDevices") {
    HWND hwnd = hwnd_;
    std::thread([hwnd, method, result = std::move(result)]() mutable {
      auto completion = std::make_unique<Completion>();
      completion->result = std::move(result);
      std::vector<DeviceEntry> devices;
      std::string code;
      std::string message;
      bool ok = method == "listBluetoothDevices"
                    ? ListBluetoothPorts(&devices, &code, &message)
                    : ListUsbPrinters(&devices, &code, &message);
      if (ok) {
        completion->value =
            std::make_unique<flutter::EncodableValue>(DevicesToValue(devices));
      } else {
        completion->error_code = code;
        completion->error_message = message;
      }
      PostCompletion(hwnd, std::move(completion));
    }).detach();
    return;
  }

  if (method == "printBluetooth" || method == "printUsb") {
    std::string target =
        method == "printBluetooth" ? get_string("address")
                                   : get_string("device_name");
    std::vector<uint8_t> bytes = get_bytes("data");
    if (target.empty() || bytes.empty()) {
      result->Error("ARGUMENT",
                    method == "printBluetooth"
                        ? "address and data are required"
                        : "device_name and data are required");
      return;
    }
    HWND hwnd = hwnd_;
    std::thread([hwnd, method, target = std::move(target),
                 bytes = std::move(bytes), result = std::move(result)]() mutable {
      auto completion = std::make_unique<Completion>();
      completion->result = std::move(result);
      std::string code;
      std::string message;
      bool ok = method == "printBluetooth"
                    ? PrintComPort(WideFromUtf8(target), bytes, &code, &message)
                    : PrintRawQueue(WideFromUtf8(target), bytes, &code, &message);
      if (!ok) {
        completion->error_code = code;
        completion->error_message = message;
      }
      PostCompletion(hwnd, std::move(completion));
    }).detach();
    return;
  }

  result->NotImplemented();
}

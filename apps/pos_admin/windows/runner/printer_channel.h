#ifndef RUNNER_PRINTER_CHANNEL_H_
#define RUNNER_PRINTER_CHANNEL_H_

#include <windows.h>

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/method_result.h>

#include <memory>

class PrinterChannel {
 public:
  static constexpr UINT kResultMessage = WM_APP + 0x51;

  PrinterChannel(flutter::BinaryMessenger* messenger, HWND hwnd);
  ~PrinterChannel();

  PrinterChannel(const PrinterChannel&) = delete;
  PrinterChannel& operator=(const PrinterChannel&) = delete;

  void HandleResultMessage(WPARAM wparam, LPARAM lparam);

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  HWND hwnd_ = nullptr;
};

#endif  // RUNNER_PRINTER_CHANNEL_H_

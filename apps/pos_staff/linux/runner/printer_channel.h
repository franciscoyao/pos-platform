#ifndef RUNNER_PRINTER_CHANNEL_H_
#define RUNNER_PRINTER_CHANNEL_H_

#include <flutter_linux/flutter_linux.h>

class PrinterChannel {
 public:
  explicit PrinterChannel(FlBinaryMessenger* messenger);
  ~PrinterChannel();

  PrinterChannel(const PrinterChannel&) = delete;
  PrinterChannel& operator=(const PrinterChannel&) = delete;

 private:
  static void HandleMethodCall(FlMethodChannel* channel,
                               FlMethodCall* method_call,
                               gpointer user_data);

  FlMethodChannel* channel_ = nullptr;
};

#endif  // RUNNER_PRINTER_CHANNEL_H_

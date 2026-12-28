import Cocoa
import FlutterMacOS

private final class ProcessTimeoutState {
  private let lock = NSLock()
  private var fired = false

  func markFired() {
    lock.lock()
    fired = true
    lock.unlock()
  }

  func isFired() -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return fired
  }
}

private func scheduleTermination(
  of process: Process,
  after seconds: TimeInterval,
  state: ProcessTimeoutState
) {
  DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + seconds) {
    if process.isRunning {
      state.markFired()
      process.terminate()
    }
  }
}

class MainFlutterWindow: NSWindow {
  private var printerChannel: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "pos_staff/printer",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handlePrinterCall(call, result: result)
    }
    printerChannel = channel

    super.awakeFromNib()
    makeKeyAndOrderFront(nil)
    NSApplication.shared.bringToFront()
  }

  private func handlePrinterCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]

    switch call.method {
    case "listBluetoothDevices":
      listCupsDevices(schemes: ["bluetooth"], kind: "Bluetooth", result: result)
    case "printBluetooth":
      guard let queue = args["address"] as? String, !queue.isEmpty else {
        result(FlutterError(code: "ARGUMENT", message: "address is required", details: nil))
        return
      }
      guard let typed = args["data"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "ARGUMENT", message: "data is required", details: nil))
        return
      }
      printViaCups(queue: queue, data: typed.data, result: result)
    case "listUsbDevices":
      listCupsDevices(schemes: ["usb", "ippusb", "epsonusb", "parallel"], kind: "USB", result: result)
    case "printUsb":
      guard let queue = args["device_name"] as? String, !queue.isEmpty else {
        result(FlutterError(code: "ARGUMENT", message: "device_name is required", details: nil))
        return
      }
      guard let typed = args["data"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "ARGUMENT", message: "data is required", details: nil))
        return
      }
      printViaCups(queue: queue, data: typed.data, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func listCupsDevices(
    schemes: Set<String>,
    kind: String,
    result: @escaping FlutterResult
  ) {
    DispatchQueue.global(qos: .userInitiated).async {
      var devices: [[String: Any]] = []
      let process = Process()
      process.executableURL = URL(fileURLWithPath: "/usr/bin/lpstat")
      process.arguments = ["-v"]
      process.standardInput = FileHandle.nullDevice
      let outPipe = Pipe()
      process.standardOutput = outPipe
      process.standardError = FileHandle.nullDevice
      let timeoutState = ProcessTimeoutState()
      do {
        try process.run()
        scheduleTermination(of: process, after: 5.0, state: timeoutState)
        let data = outPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        if process.terminationStatus == 0 && !timeoutState.isFired() {
          let text = String(data: data, encoding: .utf8) ?? ""
          devices = Self.parseCupsDestinations(text, schemes: schemes, kind: kind)
        }
      } catch {
        devices = []
      }
      DispatchQueue.main.async { result(devices) }
    }
  }

  private static func parseCupsDestinations(
    _ text: String,
    schemes: Set<String>,
    kind: String
  ) -> [[String: Any]] {
    let prefix = "device for "
    var seen = Set<String>()
    var devices: [[String: Any]] = []
    for rawLine in text.split(whereSeparator: \.isNewline) {
      let line = String(rawLine)
      guard line.hasPrefix(prefix) else { continue }
      let rest = line.dropFirst(prefix.count)
      guard let colon = rest.firstIndex(of: ":") else { continue }
      let name = String(rest[..<colon]).trimmingCharacters(in: .whitespacesAndNewlines)
      let uri = String(rest[rest.index(after: colon)...]).trimmingCharacters(in: .whitespacesAndNewlines)
      guard !name.isEmpty, let schemeRange = uri.range(of: "://") else { continue }
      let scheme = String(uri[..<schemeRange.lowerBound]).lowercased()
      guard schemes.contains(scheme), seen.insert(name).inserted else { continue }
      devices.append([
        "name": name,
        "address": name,
        "device_name": name,
        "detail": "Fila CUPS (\(kind))",
      ])
    }
    devices.sort { a, b in
      let an = a["name"] as? String ?? ""
      let bn = b["name"] as? String ?? ""
      return an.localizedCaseInsensitiveCompare(bn) == .orderedAscending
    }
    return devices
  }

  private func printViaCups(queue: String, data: Data, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let process = Process()
      process.executableURL = URL(fileURLWithPath: "/usr/bin/lp")
      process.arguments = ["-o", "raw", "-d", queue]
      let inPipe = Pipe()
      let errPipe = Pipe()
      process.standardInput = inPipe
      process.standardError = errPipe
      process.standardOutput = FileHandle.nullDevice
      let timeoutState = ProcessTimeoutState()
      do {
        try process.run()
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(
            code: "PRINT_FAILED",
            message: "Could not start CUPS lp: \(error.localizedDescription)",
            details: nil
          ))
        }
        return
      }
      scheduleTermination(of: process, after: 15.0, state: timeoutState)
      try? inPipe.fileHandleForWriting.write(contentsOf: data)
      try? inPipe.fileHandleForWriting.close()
      let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
      process.waitUntilExit()
      let errText = (String(data: errData, encoding: .utf8) ?? "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
      if process.terminationStatus == 0 {
        DispatchQueue.main.async { result(true) }
        return
      }
      if timeoutState.isFired() {
        DispatchQueue.main.async {
          result(FlutterError(
            code: "TIMEOUT",
            message: "Timed out sending to CUPS queue",
            details: nil
          ))
        }
        return
      }
      let lower = errText.lowercased()
      var code = "PRINT_FAILED"
      if lower.contains("unknown destination") || lower.contains("no such file") ||
        lower.contains("unknown printer") || lower.contains("no destination") {
        code = "NOT_FOUND"
      } else if lower.contains("permission") || lower.contains("forbidden") ||
        lower.contains("not authorized") || lower.contains("access denied") {
        code = "PERMISSION"
      } else if lower.contains("timeout") || lower.contains("timed out") {
        code = "TIMEOUT"
      }
      let message = errText.isEmpty
        ? "lp exited with code \(process.terminationStatus)"
        : errText
      DispatchQueue.main.async {
        result(FlutterError(code: code, message: message, details: nil))
      }
    }
  }
}

extension NSApplication {
  func bringToFront() {
    if #available(macOS 14.0, *) {
      activate()
    } else {
      activate(ignoringOtherApps: true)
    }
  }
}

import CoreBluetooth
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let printerController = PosPrinterController()
  private var printerChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "pos_staff/printer",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.printerController.handle(call, result: result)
    }
    printerChannel = channel
  }
}

final class PosPrinterController: NSObject, CBCentralManagerDelegate {
  private struct PendingCentralRequest {
    let action: (CBCentralManager) -> Void
    let result: FlutterResult
  }

  private var central: CBCentralManager?
  private var pendingCentralRequests: [PendingCentralRequest] = []
  private var scanResult: FlutterResult?
  private var scanTimer: DispatchSourceTimer?
  private var discovered: [UUID: (peripheral: CBPeripheral, name: String, rssi: Int)] = [:]
  private var bleSession: BlePrintSession?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "listBluetoothDevices":
      listBluetoothDevices(result)
    case "printBluetooth":
      guard let address = args["address"] as? String, !address.isEmpty else {
        result(FlutterError(code: "ARGUMENT", message: "address is required", details: nil))
        return
      }
      guard let typed = args["data"] as? FlutterStandardTypedData, !typed.data.isEmpty else {
        result(FlutterError(code: "ARGUMENT", message: "data is required", details: nil))
        return
      }
      printBluetooth(address: address, data: typed.data, result: result)
    case "listUsbDevices", "printUsb":
      result(FlutterError(
        code: "UNSUPPORTED_USB",
        message: "Direct USB printing is not supported on iOS.",
        details: nil
      ))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func listBluetoothDevices(_ result: @escaping FlutterResult) {
    withCentral(result) { [weak self] central in
      guard let self = self else { return }
      self.finishScan()
      self.discovered.removeAll()
      self.scanResult = result
      central.scanForPeripherals(
        withServices: nil,
        options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
      )
      let timer = DispatchSource.makeTimerSource(queue: .main)
      timer.schedule(deadline: .now() + 3.0)
      timer.setEventHandler { [weak self] in self?.finishScan() }
      self.scanTimer = timer
      timer.resume()
    }
  }

  private func finishScan() {
    guard let completion = scanResult else { return }
    scanResult = nil
    scanTimer?.cancel()
    scanTimer = nil
    central?.stopScan()
    let sorted = discovered.values.sorted { (a, b) -> Bool in
      let an = a.name.lowercased()
      let bn = b.name.lowercased()
      if an != bn { return an < bn }
      return a.rssi > b.rssi
    }
    var devices: [[String: Any]] = []
    for item in sorted {
      let name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
      if name.isEmpty { continue }
      devices.append([
        "name": name,
        "address": item.peripheral.identifier.uuidString,
        "detail": "Bluetooth BLE",
      ])
    }
    completion(devices)
  }

  private func withCentral(
    _ result: @escaping FlutterResult,
    _ action: @escaping (CBCentralManager) -> Void
  ) {
    if let central = central {
      switch central.state {
      case .poweredOn:
        action(central)
      case .unknown, .resetting:
        pendingCentralRequests.append(PendingCentralRequest(action: action, result: result))
      case .poweredOff:
        result(FlutterError(code: "DISABLED", message: "Bluetooth is turned off", details: nil))
      case .unauthorized:
        result(FlutterError(code: "PERMISSION", message: "Bluetooth permission denied", details: nil))
      case .unsupported:
        result(FlutterError(
          code: "UNSUPPORTED_BLUETOOTH",
          message: "Bluetooth LE is not supported on this device",
          details: nil
        ))
      @unknown default:
        result(FlutterError(
          code: "UNSUPPORTED_BLUETOOTH",
          message: "Bluetooth LE is not supported on this device",
          details: nil
        ))
      }
      return
    }
    let manager = CBCentralManager(
      delegate: self,
      queue: .main,
      options: [CBCentralManagerOptionShowPowerAlertKey: true]
    )
    central = manager
    pendingCentralRequests.append(PendingCentralRequest(action: action, result: result))
  }

  func centralManagerDidUpdateState(_ central: CBCentralManager) {
    let requests = pendingCentralRequests
    switch central.state {
    case .poweredOn:
      pendingCentralRequests.removeAll()
      for request in requests { request.action(central) }
    case .unknown, .resetting:
      break
    case .poweredOff:
      pendingCentralRequests.removeAll()
      bleSession?.abort(code: "DISABLED", message: "Bluetooth is turned off")
      for request in requests {
        request.result(FlutterError(code: "DISABLED", message: "Bluetooth is turned off", details: nil))
      }
    case .unauthorized:
      pendingCentralRequests.removeAll()
      bleSession?.abort(code: "PERMISSION", message: "Bluetooth permission denied")
      for request in requests {
        request.result(FlutterError(code: "PERMISSION", message: "Bluetooth permission denied", details: nil))
      }
    case .unsupported:
      pendingCentralRequests.removeAll()
      bleSession?.abort(
        code: "UNSUPPORTED_BLUETOOTH",
        message: "Bluetooth LE is not supported on this device"
      )
      for request in requests {
        request.result(FlutterError(
          code: "UNSUPPORTED_BLUETOOTH",
          message: "Bluetooth LE is not supported on this device",
          details: nil
        ))
      }
    @unknown default:
      pendingCentralRequests.removeAll()
      bleSession?.abort(
        code: "UNSUPPORTED_BLUETOOTH",
        message: "Bluetooth LE is not supported on this device"
      )
      for request in requests {
        request.result(FlutterError(
          code: "UNSUPPORTED_BLUETOOTH",
          message: "Bluetooth LE is not supported on this device",
          details: nil
        ))
      }
    }
  }

  func centralManager(
    _ central: CBCentralManager,
    didDiscover peripheral: CBPeripheral,
    advertisementData: [String: Any],
    rssi RSSI: NSNumber
  ) {
    guard scanResult != nil else { return }
    let name = peripheral.name
      ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
      ?? ""
    if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return }
    discovered[peripheral.identifier] = (
      peripheral: peripheral,
      name: name,
      rssi: RSSI.intValue
    )
  }

  func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
    guard let session = bleSession else { return }
    session.handleDidConnect(peripheral)
  }

  func centralManager(
    _ central: CBCentralManager,
    didFailToConnect peripheral: CBPeripheral,
    error: Error?
  ) {
    guard let session = bleSession else { return }
    session.handleDidFailToConnect(peripheral, error: error)
  }

  func centralManager(
    _ central: CBCentralManager,
    didDisconnectPeripheral peripheral: CBPeripheral,
    error: Error?
  ) {
    guard let session = bleSession else { return }
    session.handleDidDisconnect(peripheral, error: error)
  }

  private func printBluetooth(address: String, data: Data, result: @escaping FlutterResult) {
    if bleSession != nil {
      result(FlutterError(
        code: "PRINT_FAILED",
        message: "Another Bluetooth print is already in progress",
        details: nil
      ))
      return
    }
    guard let uuid = UUID(uuidString: address) else {
      result(FlutterError(
        code: "NOT_FOUND",
        message: "This Bluetooth printer id is not valid on iOS; select the printer again",
        details: nil
      ))
      return
    }
    withCentral(result) { [weak self] central in
      guard let self = self else { return }
      self.finishScan()
      let peripherals = central.retrievePeripherals(withIdentifiers: [uuid])
      guard let peripheral = peripherals.first else {
        result(FlutterError(
          code: "NOT_FOUND",
          message: "Bluetooth printer not found; open Ajustes → Impressora and select it again",
          details: nil
        ))
        return
      }
      let session = BlePrintSession(
        peripheral: peripheral,
        bytes: data,
        central: central,
        result: result,
        onFinish: { [weak self] in self?.bleSession = nil }
      )
      self.bleSession = session
      session.start()
    }
  }
}

final class BlePrintSession: NSObject, CBPeripheralDelegate {
  private let peripheral: CBPeripheral
  private let bytes: Data
  private let central: CBCentralManager
  private let result: FlutterResult
  private let onFinish: () -> Void
  private var finished = false
  private var timeoutTimer: DispatchSourceTimer?
  private var pendingServiceCallbacks = 0
  private var candidates: [(characteristic: CBCharacteristic, service: CBService)] = []
  private var characteristic: CBCharacteristic?
  private var writeWithoutResponse = false
  private var offset = 0
  private var waitingForReady = false

  init(
    peripheral: CBPeripheral,
    bytes: Data,
    central: CBCentralManager,
    result: @escaping FlutterResult,
    onFinish: @escaping () -> Void
  ) {
    self.peripheral = peripheral
    self.bytes = bytes
    self.central = central
    self.result = result
    self.onFinish = onFinish
  }

  func start() {
    peripheral.delegate = self
    let timer = DispatchSource.makeTimerSource(queue: .main)
    timer.schedule(deadline: .now() + 25.0)
    timer.setEventHandler { [weak self] in
      self?.fail(code: "TIMEOUT", message: "Bluetooth printer timed out")
    }
    timeoutTimer = timer
    timer.resume()
    central.connect(peripheral, options: nil)
  }

  private func completeSuccess() {
    guard !finished else { return }
    finished = true
    timeoutTimer?.cancel()
    timeoutTimer = nil
    central.cancelPeripheralConnection(peripheral)
    onFinish()
    result(true)
  }

  private func fail(code: String, message: String) {
    guard !finished else { return }
    finished = true
    timeoutTimer?.cancel()
    timeoutTimer = nil
    central.cancelPeripheralConnection(peripheral)
    onFinish()
    result(FlutterError(code: code, message: message, details: nil))
  }

  func handleDidConnect(_ peripheral: CBPeripheral) {
    guard !finished else { return }
    peripheral.discoverServices(nil)
  }

  func handleDidFailToConnect(_ peripheral: CBPeripheral, error: Error?) {
    let detail = error?.localizedDescription ?? "connection failed"
    fail(code: "PRINT_FAILED", message: "Could not connect to Bluetooth printer: \(detail)")
  }

  func handleDidDisconnect(_ peripheral: CBPeripheral, error: Error?) {
    if !finished {
      fail(code: "PRINT_FAILED", message: "Bluetooth printer disconnected")
    }
  }

  func abort(code: String, message: String) {
    fail(code: code, message: message)
  }

  func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
    guard !finished else { return }
    if let error = error {
      fail(code: "PRINT_FAILED", message: "Bluetooth service discovery failed: \(error.localizedDescription)")
      return
    }
    guard let services = peripheral.services, !services.isEmpty else {
      fail(code: "PRINT_FAILED", message: "No Bluetooth services found on this printer")
      return
    }
    pendingServiceCallbacks = services.count
    candidates.removeAll()
    for service in services {
      peripheral.discoverCharacteristics(nil, for: service)
    }
  }

  func peripheral(
    _ peripheral: CBPeripheral,
    didDiscoverCharacteristicsFor service: CBService,
    error: Error?
  ) {
    guard !finished else { return }
    if error == nil, let chars = service.characteristics {
      for c in chars
      where c.properties.contains(.write) || c.properties.contains(.writeWithoutResponse) {
        candidates.append((characteristic: c, service: service))
      }
    }
    pendingServiceCallbacks -= 1
    if pendingServiceCallbacks > 0 { return }
    guard let chosen = selectCharacteristic() else {
      fail(
        code: "PRINT_FAILED",
        message: "No writable Bluetooth characteristic found; this printer may not support ESC/POS BLE"
      )
      return
    }
    characteristic = chosen
    writeWithoutResponse = chosen.properties.contains(.writeWithoutResponse)
    offset = 0
    sendNextChunk()
  }

  private func selectCharacteristic() -> CBCharacteristic? {
    let knownChars: Set<String> = [
      "FFE1", "FF02", "2AF1",
      "E7810A71-73AE-499D-8C15-FAA9AEF0C3F2",
      "49535343-8841-43F4-A8D4-ECBE34729BB3",
      "0000FFE1-0000-1000-8000-00805F9B34FB",
      "0000FF02-0000-1000-8000-00805F9B34FB",
    ]
    let knownServices: Set<String> = [
      "FFE0", "FF00", "18F0",
      "E7810A71-73AE-499D-8C15-FAA9AEF0C3F2",
      "49535343-FE7D-4AE5-8FA9-9FAFD205E455",
      "0000FFE0-0000-1000-8000-00805F9B34FB",
      "0000FF00-0000-1000-8000-00805F9B34FB",
      "000018F0-0000-1000-8000-00805F9B34FB",
    ]
    func shortUuid(_ value: String) -> String {
      if value.count == 36, value.hasPrefix("0000"),
        value.hasSuffix("-0000-1000-8000-00805F9B34FB") {
        let start = value.index(value.startIndex, offsetBy: 4)
        let end = value.index(start, offsetBy: 4)
        return String(value[start..<end])
      }
      return value
    }
    var best: CBCharacteristic?
    var bestScore = -1
    for candidate in candidates {
      let c = candidate.characteristic
      let cu = c.uuid.uuidString.uppercased()
      let su = candidate.service.uuid.uuidString.uppercased()
      let cs = shortUuid(cu)
      let ss = shortUuid(su)
      var score = 0
      if knownChars.contains(cu) || knownChars.contains(cs) { score += 100 }
      if knownServices.contains(su) || knownServices.contains(ss) { score += 50 }
      if c.properties.contains(.writeWithoutResponse) { score += 20 }
      if c.properties.contains(.write) { score += 10 }
      if score > bestScore {
        bestScore = score
        best = c
      }
    }
    return best
  }

  private func sendNextChunk() {
    guard !finished, let char = characteristic else { return }
    if offset >= bytes.count {
      finishWriting()
      return
    }
    if writeWithoutResponse && !peripheral.canSendWriteWithoutResponse {
      waitingForReady = true
      return
    }
    let type: CBCharacteristicWriteType = writeWithoutResponse ? .withoutResponse : .withResponse
    let maxLength = peripheral.maximumWriteValueLength(for: type)
    let chunkSize = max(20, min(180, maxLength))
    let end = min(offset + chunkSize, bytes.count)
    let chunk = bytes.subdata(in: offset..<end)
    offset = end
    peripheral.writeValue(chunk, for: char, type: type)
    if writeWithoutResponse {
      if offset >= bytes.count {
        finishWriting()
      } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) { [weak self] in
          self?.sendNextChunk()
        }
      }
    }
  }

  func peripheral(
    _ peripheral: CBPeripheral,
    didWriteValueFor characteristic: CBCharacteristic,
    error: Error?
  ) {
    guard !finished else { return }
    if let error = error {
      fail(code: "PRINT_FAILED", message: "Bluetooth write failed: \(error.localizedDescription)")
      return
    }
    if offset >= bytes.count {
      finishWriting()
    } else {
      sendNextChunk()
    }
  }

  func peripheralIsReady(toSendWriteWithoutResponse peripheral: CBPeripheral) {
    guard !finished, waitingForReady else { return }
    waitingForReady = false
    sendNextChunk()
  }

  private func finishWriting() {
    guard !finished else { return }
    // Give the printer a moment to drain the BLE buffer before disconnecting.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
      self?.completeSuccess()
    }
  }
}

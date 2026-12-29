package com.posplatform.pos_staff

import android.Manifest
import android.app.PendingIntent
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbDeviceConnection
import android.hardware.usb.UsbEndpoint
import android.hardware.usb.UsbInterface
import android.hardware.usb.UsbManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "pos_staff/printer"
        private const val ACTION_USB_PERMISSION = "com.posplatform.pos_staff.USB_PERMISSION"
        private const val REQ_BLUETOOTH_CONNECT = 4101
        private const val EPSON_VENDOR_ID = 0x04B8
        private val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingBluetoothAction: (() -> Unit)? = null
    private var usbReceiver: BroadcastReceiver? = null
    private var usbPermissionSeq = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listBluetoothDevices" -> listBluetoothDevices(result)
                    "printBluetooth" -> printBluetooth(
                        call.argument<Any>("address"),
                        call.argument<Any>("data"),
                        result,
                    )
                    "listUsbDevices" -> listUsbDevices(result)
                    "printUsb" -> printUsb(
                        call.argument<Any>("device_name"),
                        call.argument<Any>("data"),
                        result,
                    )
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        usbReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: Exception) {
            }
            usbReceiver = null
        }
        executor.shutdown()
        super.onDestroy()
    }

    // --- Bluetooth -----------------------------------------------------------

    private fun hasBluetoothScanPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    private fun hasBluetoothPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            checkSelfPermission(Manifest.permission.BLUETOOTH) ==
                PackageManager.PERMISSION_GRANTED
        }
    }

    private fun withBluetoothPermission(result: MethodChannel.Result, action: () -> Unit) {
        if (hasBluetoothPermission()) {
            action()
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            result.error("PERMISSION", "Bluetooth permission not granted", null)
            return
        }
        if (pendingBluetoothAction != null) {
            result.error("BUSY", "A Bluetooth permission request is already in progress", null)
            return
        }
        pendingBluetoothAction = action
        requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), REQ_BLUETOOTH_CONNECT)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_BLUETOOTH_CONNECT) {
            val action = pendingBluetoothAction
            pendingBluetoothAction = null
            action?.invoke()
        }
    }

    private fun isLikelyPrinterName(name: String): Boolean {
        val upper = name.uppercase()
        return upper.contains("EPSON") ||
            upper.contains("TM-") ||
            upper.contains("TM30") ||
            upper.contains("STAR") ||
            upper.contains("PRINT") ||
            upper.contains("POS") ||
            upper.contains("BIXOLON")
    }

    private fun listBluetoothDevices(result: MethodChannel.Result) {
        withBluetoothPermission(result) {
            try {
                val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
                val adapter = manager.adapter
                if (adapter == null) {
                    result.error("UNSUPPORTED", "Bluetooth is not supported on this device", null)
                    return@withBluetoothPermission
                }
                if (!adapter.isEnabled) {
                    result.error("DISABLED", "Bluetooth is turned off", null)
                    return@withBluetoothPermission
                }
                val devices = adapter.bondedDevices
                    .map { device ->
                        val label = device.name ?: device.address
                        val likely = isLikelyPrinterName(label)
                        Triple(
                            likely,
                            label,
                            mapOf(
                                "name" to label,
                                "address" to device.address,
                                "detail" to if (likely) {
                                    "Impressora Bluetooth SPP · ${device.address}"
                                } else {
                                    "Bluetooth SPP · ${device.address}"
                                },
                            ),
                        )
                    }
                    .sortedWith(
                        compareByDescending<Triple<Boolean, String, Map<String, String>>> { it.first }
                            .thenBy { it.second.lowercase() },
                    )
                    .map { it.third }
                result.success(devices)
            } catch (e: SecurityException) {
                result.error("PERMISSION", e.message ?: "Bluetooth permission denied", null)
            } catch (e: Exception) {
                result.error("ERROR", e.message ?: "Failed to list Bluetooth devices", null)
            }
        }
    }

    private fun printBluetooth(address: Any?, data: Any?, result: MethodChannel.Result) {
        val mac = address as? String
        val bytes = data as? ByteArray
        if (mac.isNullOrBlank() || bytes == null) {
            result.error("ARGUMENT", "address and data are required", null)
            return
        }
        withBluetoothPermission(result) {
            executor.execute {
                try {
                    if (!hasBluetoothPermission()) {
                        throw SecurityException("Bluetooth permission denied")
                    }
                    val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
                    val adapter = manager.adapter ?: throw IOException("Bluetooth is not supported")
                    if (!adapter.isEnabled) throw IOException("Bluetooth is turned off")
                    val device = adapter.getRemoteDevice(mac)
                    // cancelDiscovery() requires BLUETOOTH_SCAN on Android 12+; guard it
                    // so printing to paired devices never throws SecurityException.
                    if (hasBluetoothScanPermission()) {
                        try {
                            adapter.cancelDiscovery()
                        } catch (_: SecurityException) {
                        }
                    }

                    // Try secure SPP first; fall back to insecure RFCOMM because some
                    // Android tablets require it for Epson TM-m30II Classic Bluetooth.
                    var lastError: IOException? = null
                    var printed = false
                    for (insecure in listOf(false, true)) {
                        val socket: BluetoothSocket = if (insecure) {
                            device.createInsecureRfcommSocketToServiceRecord(SPP_UUID)
                        } else {
                            device.createRfcommSocketToServiceRecord(SPP_UUID)
                        }
                        try {
                            runWithSocketTimeout(socket, 12000) {
                                socket.connect()
                                val output = socket.outputStream
                                output.write(bytes)
                                output.flush()
                                Thread.sleep(250)
                            }
                            printed = true
                            break
                        } catch (e: IOException) {
                            lastError = e
                        } finally {
                            try {
                                socket.close()
                            } catch (_: IOException) {
                            }
                        }
                    }
                    if (!printed) {
                        throw lastError ?: IOException("Bluetooth print failed")
                    }
                    mainHandler.post { result.success(true) }
                } catch (e: Exception) {
                    mainHandler.post {
                        result.error("PRINT_FAILED", e.message ?: "Bluetooth print failed", null)
                    }
                }
            }
        }
    }

    private fun runWithSocketTimeout(
        socket: BluetoothSocket,
        timeoutMs: Long,
        action: () -> Unit,
    ) {
        val finished = AtomicBoolean(false)
        val watchdog = Thread {
            try {
                Thread.sleep(timeoutMs)
                if (!finished.get()) {
                    try {
                        socket.close()
                    } catch (_: IOException) {
                    }
                }
            } catch (_: InterruptedException) {
            }
        }
        watchdog.isDaemon = true
        watchdog.start()
        try {
            action()
        } finally {
            finished.set(true)
            watchdog.interrupt()
        }
    }

    // --- USB -----------------------------------------------------------------

    private fun hasPrinterInterface(device: UsbDevice): Boolean {
        if (device.deviceClass == UsbConstants.USB_CLASS_PRINTER) return true
        for (i in 0 until device.interfaceCount) {
            if (device.getInterface(i).interfaceClass == UsbConstants.USB_CLASS_PRINTER) {
                return true
            }
        }
        return false
    }

    private fun listUsbDevices(result: MethodChannel.Result) {
        try {
            val manager = getSystemService(Context.USB_SERVICE) as UsbManager
            val devices = manager.deviceList.values
                .map { device ->
                    val label = try {
                        device.productName
                    } catch (_: SecurityException) {
                        null
                    }
                    val isEpson = device.vendorId == EPSON_VENDOR_ID
                    val isPrinter = isEpson || hasPrinterInterface(device)
                    val vidHex = device.vendorId.toString(16).padStart(4, '0').uppercase()
                    val pidHex = device.productId.toString(16).padStart(4, '0').uppercase()
                    val detailPrefix = when {
                        isEpson -> "Epson USB Printer"
                        isPrinter -> "USB Printer"
                        else -> "USB"
                    }
                    Triple(
                        isEpson,
                        isPrinter,
                        mapOf(
                            "device_name" to device.deviceName,
                            "name" to (label?.takeIf { it.isNotBlank() } ?: device.deviceName),
                            "vendor_id" to vidHex,
                            "product_id" to pidHex,
                            "detail" to "$detailPrefix · VID $vidHex · PID $pidHex",
                            "has_permission" to manager.hasPermission(device),
                        ),
                    )
                }
                .sortedWith(
                    compareByDescending<Triple<Boolean, Boolean, Map<String, Any>>> { it.first }
                        .thenByDescending { it.second }
                        .thenBy { (it.third["name"] as String).lowercase() },
                )
                .map { it.third }
            result.success(devices)
        } catch (e: Exception) {
            result.error("ERROR", e.message ?: "Failed to list USB devices", null)
        }
    }

    private fun printUsb(deviceName: Any?, data: Any?, result: MethodChannel.Result) {
        val name = deviceName as? String
        val bytes = data as? ByteArray
        if (name.isNullOrBlank() || bytes == null) {
            result.error("ARGUMENT", "device_name and data are required", null)
            return
        }
        val manager = getSystemService(Context.USB_SERVICE) as UsbManager
        val device = manager.deviceList.values.firstOrNull { it.deviceName == name }
        if (device == null) {
            result.error("NOT_FOUND", "USB device not found", null)
            return
        }
        if (!manager.hasPermission(device)) {
            requestUsbPermission(manager, device, bytes, result)
            return
        }
        writeUsbAsync(manager, device, bytes, result)
    }

    private fun writeUsbAsync(
        manager: UsbManager,
        device: UsbDevice,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        executor.execute {
            val error = writeUsb(manager, device, bytes)
            mainHandler.post {
                if (error == null) {
                    result.success(true)
                } else {
                    result.error("PRINT_FAILED", error, null)
                }
            }
        }
    }

    private fun requestUsbPermission(
        manager: UsbManager,
        device: UsbDevice,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        usbReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: Exception) {
            }
        }
        val replied = AtomicBoolean(false)
        lateinit var receiver: BroadcastReceiver
        receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                if (intent.action != ACTION_USB_PERMISSION) return
                try {
                    unregisterReceiver(this)
                } catch (_: Exception) {
                }
                if (usbReceiver === this) usbReceiver = null
                if (!replied.compareAndSet(false, true)) return
                val granted = intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false)
                if (!granted) {
                    result.error("PERMISSION", "USB permission denied", null)
                    return
                }
                writeUsbAsync(manager, device, bytes, result)
            }
        }
        usbReceiver = receiver
        val filter = IntentFilter(ACTION_USB_PERMISSION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        val permissionIntent = Intent(ACTION_USB_PERMISSION).apply { setPackage(packageName) }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            ++usbPermissionSeq,
            permissionIntent,
            flags,
        )
        manager.requestPermission(device, pendingIntent)
    }

    private fun selectPrinterEndpoint(device: UsbDevice): Pair<UsbInterface, UsbEndpoint>? {
        var fallback: Pair<UsbInterface, UsbEndpoint>? = null
        // Multi-interface printers like the Epson TM-m30II expose a dedicated
        // USB_CLASS_PRINTER (7) interface; prefer it over any other bulk OUT.
        for (i in 0 until device.interfaceCount) {
            val intf = device.getInterface(i)
            val isPrinterClass = intf.interfaceClass == UsbConstants.USB_CLASS_PRINTER
            for (e in 0 until intf.endpointCount) {
                val ep = intf.getEndpoint(e)
                if (ep.type == UsbConstants.USB_ENDPOINT_XFER_BULK &&
                    ep.direction == UsbConstants.USB_DIR_OUT
                ) {
                    if (isPrinterClass) return Pair(intf, ep)
                    if (fallback == null) fallback = Pair(intf, ep)
                }
            }
        }
        return fallback
    }

    private fun writeUsb(manager: UsbManager, device: UsbDevice, bytes: ByteArray): String? {
        val selected = selectPrinterEndpoint(device)
            ?: return "No bulk OUT endpoint found on the USB device"
        val (intf, endpoint) = selected
        val connection: UsbDeviceConnection = manager.openDevice(device)
            ?: return "Could not open the USB device"
        try {
            if (!connection.claimInterface(intf, true)) {
                return "Could not claim the USB interface"
            }
            var offset = 0
            val chunkSize = 4096
            while (offset < bytes.size) {
                val len = minOf(chunkSize, bytes.size - offset)
                val chunk = bytes.copyOfRange(offset, offset + len)
                val sent = connection.bulkTransfer(endpoint, chunk, len, 5000)
                if (sent <= 0) return "USB write failed"
                offset += sent
            }
            try {
                Thread.sleep(150)
            } catch (_: InterruptedException) {
            }
            return null
        } catch (e: Exception) {
            return e.message ?: "USB write failed"
        } finally {
            try {
                connection.releaseInterface(intf)
            } catch (_: Exception) {
            }
            connection.close()
        }
    }
}

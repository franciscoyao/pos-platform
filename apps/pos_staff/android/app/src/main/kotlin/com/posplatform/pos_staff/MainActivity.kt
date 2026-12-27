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
        private val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingBluetoothAction: (() -> Unit)? = null
    private var usbReceiver: BroadcastReceiver? = null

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
                val devices = adapter.bondedDevices.map { device ->
                    mapOf(
                        "name" to (device.name ?: device.address),
                        "address" to device.address,
                    )
                }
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
                    adapter.cancelDiscovery()
                    val socket: BluetoothSocket = device.createRfcommSocketToServiceRecord(SPP_UUID)
                    try {
                        runWithSocketTimeout(socket, 12000) {
                            socket.connect()
                            val output = socket.outputStream
                            output.write(bytes)
                            output.flush()
                            Thread.sleep(200)
                        }
                    } finally {
                        try {
                            socket.close()
                        } catch (_: IOException) {
                        }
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

    private fun listUsbDevices(result: MethodChannel.Result) {
        try {
            val manager = getSystemService(Context.USB_SERVICE) as UsbManager
            val devices = manager.deviceList.values.map { device ->
                val label = try {
                    device.productName
                } catch (_: SecurityException) {
                    null
                }
                mapOf(
                    "device_name" to device.deviceName,
                    "name" to (label ?: device.deviceName),
                    "vendor_id" to device.vendorId,
                    "product_id" to device.productId,
                    "has_permission" to manager.hasPermission(device),
                )
            }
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
        lateinit var receiver: BroadcastReceiver
        receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                if (intent.action != ACTION_USB_PERMISSION) return
                try {
                    unregisterReceiver(this)
                } catch (_: Exception) {
                }
                if (usbReceiver === this) usbReceiver = null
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
        val pendingIntent = PendingIntent.getBroadcast(this, 0, permissionIntent, flags)
        manager.requestPermission(device, pendingIntent)
    }

    private fun writeUsb(manager: UsbManager, device: UsbDevice, bytes: ByteArray): String? {
        var targetInterface: UsbInterface? = null
        var targetEndpoint: UsbEndpoint? = null
        for (i in 0 until device.interfaceCount) {
            val intf = device.getInterface(i)
            for (e in 0 until intf.endpointCount) {
                val ep = intf.getEndpoint(e)
                if (ep.type == UsbConstants.USB_ENDPOINT_XFER_BULK &&
                    ep.direction == UsbConstants.USB_DIR_OUT
                ) {
                    targetInterface = intf
                    targetEndpoint = ep
                    break
                }
            }
            if (targetEndpoint != null) break
        }
        val intf = targetInterface
        val endpoint = targetEndpoint
        if (intf == null || endpoint == null) {
            return "No bulk OUT endpoint found on the USB device"
        }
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

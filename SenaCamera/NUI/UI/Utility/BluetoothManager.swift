import CoreBluetooth

protocol BluetoothManagerDelegate: AnyObject {
    func bluetoothManagerDidUpdateState(_ isPoweredOn: Bool)
    func bluetoothManagerDidDiscoverDevice(_ name: String?, uuid: UUID, serial: String)
    func bluetoothManagerDidConnect(_ peripheral: CBPeripheral)
    func bluetoothManagerDidFailToConnect(_ peripheral: CBPeripheral, error: Error?)
    func bluetoothManagerDidDisconnect(_ peripheral: CBPeripheral, error: Error?)
    func bluetoothManagerDidDiscoverCharacteristics()
    func bluetoothManagerDidSetUUID(_ serviceUUID: CBUUID) // For compatibility
}

struct DiscoveredDevice {
    let peripheral: CBPeripheral
    let serial: String
}

class BluetoothManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private var centralManager: CBCentralManager
    private var discoveredPeripheral: CBPeripheral?
    private var isScanning: Bool = false
    var isSending: Bool = false // Your flag
    private var reconnectionAttempts: Int = 0
    private let maxReconnectionAttempts: Int = 3
    weak var delegate: BluetoothManagerDelegate?
    weak var commandManager: DeviceCommandManager?
    var writeCharacteristic: CBCharacteristic?
    var notifyCharacteristic: CBCharacteristic?
    
    var discoveredDevices: [DiscoveredDevice] = []
    
    var connectedPeripheral: CBPeripheral? {
        return discoveredPeripheral
    }
    
    // Hardcoded UUIDs
    // private let serviceUUID = CBUUID()
    var commandCharacteristicUUID: CBUUID?
    
    override init() {
        centralManager = CBCentralManager(delegate: nil, queue: .main)
        super.init()
        centralManager.delegate = self
    }
    
    func startScanning() {
        guard centralManager.state == .poweredOn, !isScanning else {
            print("⚠️ Cannot scan: Bluetooth not powered on or already scanning.")
            return
        }
        isScanning = true
        discoveredDevices.removeAll()
        centralManager.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
        print("🔵 Started BLE scanning for services.")
    }
    
    func stopScanning() {
        if isScanning {
            centralManager.stopScan()
            isScanning = false
            print("🔵 Stopped BLE scanning.")
        }
    }
    
    func connect(to peripheral: CBPeripheral) {
        discoveredPeripheral = peripheral
        discoveredPeripheral?.delegate = self
        centralManager.connect(peripheral, options: [CBConnectPeripheralOptionRequiresANCS: false])
        print("🔵 Attempting to connect to: \(peripheral.name ?? "Unknown")")
        stopScanning()
    }
    
    func writeValue(_ data: Data, forCharacteristicUUID uuid: CBUUID, to peripheral: CBPeripheral, type: CBCharacteristicWriteType = .withResponse) {
//        guard let characteristic = findCharacteristic(with: uuid, in: peripheral) else {
//            commandManager?.delegate?.deviceCommandManagerDidFailWithError(CommandError.characteristicNotFound)
//            print("❌ Characteristic \(uuid.uuidString) not found.")
//            return
//        }
        
        guard let characteristic = writeCharacteristic else {
            commandManager?.delegate?.deviceCommandManagerDidFailWithError(CommandError.characteristicNotFound)
            print("❌ Characteristic \(uuid.uuidString) not found.")
            return
        }
        
        print("properties", characteristic.properties)
        if type == .withoutResponse && !characteristic.properties.contains(.writeWithoutResponse) {
            print("⚠️ Characteristic \(uuid.uuidString) does not support withoutResponse. Falling back to withResponse.")
            peripheral.writeValue(data, for: characteristic, type: .withResponse)
        } else {
            peripheral.writeValue(data, for: characteristic, type: type)
        }
        print("🔵 Wrote data to characteristic \(uuid.uuidString) with type \(type == .withResponse ? "withResponse" : "writeWithoutResponse"): \(data.hexEncodedString())")
        isSending = false // Reset flag
    }
    
    private func findCharacteristic(with uuid: CBUUID, in peripheral: CBPeripheral) -> CBCharacteristic? {
        return peripheral.services?.flatMap { $0.characteristics ?? [] }.first { $0.uuid == uuid }
    }
    
    // MARK: - CBCentralManagerDelegate
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            print("🔵 Bluetooth is powered on.")
            delegate?.bluetoothManagerDidUpdateState(true)
            if !isScanning {
                // startScanning()
            }
        case .poweredOff:
            print("⚠️ Bluetooth is powered off.")
            delegate?.bluetoothManagerDidUpdateState(false)
            stopScanning()
        case .unauthorized:
            print("❌ Bluetooth unauthorized. Check app permissions.")
            delegate?.bluetoothManagerDidUpdateState(false)
        case .unsupported:
            print("❌ Bluetooth not supported on this device.")
            delegate?.bluetoothManagerDidUpdateState(false)
        default:
            print("⚠️ Bluetooth state: \(central.state)")
            delegate?.bluetoothManagerDidUpdateState(false)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        print("🔵 Discovered BLE device: \(peripheral.name ?? "Unknown") (\(peripheral.identifier.uuidString)), RSSI: \(RSSI)")
        
        if let manufacturerData = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data {
            
            if peripheral.name == nil {
                return
            }

            if !peripheral.name!.lowercased().contains("phantom") && !peripheral.name!.lowercased().contains("prism") {
                return
            }
            
            let dData = manufacturerData.dropFirst(2)
            let bytes = [UInt8](dData)
                
            guard bytes.count >= 2 else {
                print("❌ Not enough data in manufacturerData.")
                return
            }
            
            let idBytes = dData.prefix(2)
            let idHex = idBytes.map { String(format: "%02X", $0) }.joined()
            
            let productIdFromData = String(format: "%02X%02X", bytes[1], bytes[0]) // 6538
            
            let expectedProductId = AppUtility.firmwareManager.getProductId()
            
//            if expectedProductId != nil {
//                if productIdFromData != expectedProductId {
//                    print("❌ Product ID mismatch: \(productIdFromData) != \(expectedProductId)")
//                    return
//                }
//            } else {
//                print("expectedProductId is nil")
//                return
//            }
            
            let rest = dData.dropFirst(2)

            // Convert to ASCII string
            let asciiString = String(data: rest, encoding: .ascii) ?? ""
            let reversedHex = reorderString(asciiString)
            // Get the last 3 bytes as hex string (6 characters)
//            let last3Bytes = rest.suffix(3)
//            let hexTail = last3Bytes.map { String(format: "%02X", $0) }.joined()

            let finalString = "\(idHex)-\(reversedHex)"
            // Print all advertisement data
            for (key, value) in advertisementData {
                print("🔑 Key: \(key), 🔸 Value: \(value)")
            }
           
            // Print manufacturer data as hex string
//            let hexString = manufacturerData
//                .dropFirst(2) // Drop first 3 bytes
//                .map { String(format: "%02X", $0) } // Convert to hex
//                .joined()
            
            delegate?.bluetoothManagerDidDiscoverDevice(peripheral.name, uuid: peripheral.identifier, serial: finalString)
            
            print("hex string: \(finalString)")
            // Connect to peripheral-
            //connect(to: peripheral)
            if !discoveredDevices.contains(where: { $0.peripheral.identifier == peripheral.identifier }) {
                let newDevice = DiscoveredDevice(peripheral: peripheral, serial: finalString)
                discoveredDevices.append(newDevice)
            }
            
        } else {
            print("❌ Manufacturer data missing or peripheral doesn't match.")
        }
        
//        if peripheral.name == "Prism_2" {
//            connect(to: peripheral)
//        }
    }
    
    func reorderString(_ str: String) -> String {
        guard str.count == 6 else { return str } // sanity check

        return String(str.reversed().map { $0 == "\0" ? "0" : $0 })
    }
    
    func reverseBytePairs(from hexString: String) -> String {
        guard hexString.count % 2 == 0 else { return hexString }

        var pairs: [String] = []
        for i in stride(from: 0, to: hexString.count, by: 2) {
            let start = hexString.index(hexString.startIndex, offsetBy: i)
            let end = hexString.index(start, offsetBy: 2)
            let pair = String(hexString[start..<end])
            pairs.append(pair)
        }

        return pairs.reversed().joined()
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        print("✅ Connected to BLE device: \(peripheral.name ?? "Unknown") \(peripheral.identifier.uuidString)")
        reconnectionAttempts = 0
        isSending = false // Reset on connect
        delegate?.bluetoothManagerDidConnect(peripheral)
        peripheral.readRSSI() // Trigger bonding
        peripheral.discoverServices([])
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        print("❌ Failed to connect to \(peripheral.name ?? "Unknown"): \(error?.localizedDescription ?? "Unknown error")")
        discoveredPeripheral = nil
        isSending = false // Reset on failure
        delegate?.bluetoothManagerDidFailToConnect(peripheral, error: error)
        if central.state == .poweredOn {
            startScanning()
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        print("🔵 Disconnected from \(peripheral.name ?? "Unknown"): \(error?.localizedDescription ?? "No error")")
        discoveredPeripheral = nil
        isSending = false // Reset on disconnect
        delegate?.bluetoothManagerDidDisconnect(peripheral, error: error)
        if central.state == .poweredOn, reconnectionAttempts < maxReconnectionAttempts {
            reconnectionAttempts += 1
            print("🔵 Attempting to reconnect (\(reconnectionAttempts)/\(maxReconnectionAttempts))")
            connect(to: peripheral)
        } else {
            startScanning()
        }
    }
    
    // MARK: - CBPeripheralDelegate
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            print("❌ Error discovering services: \(error.localizedDescription)")
            return
        }
        guard let services = peripheral.services else {
            print("❌ No services found.")
            return
        }
        print("🔵 Discovered services: \(services.map { $0.uuid.uuidString })")
        services.forEach { peripheral.discoverCharacteristics(nil, for: $0) }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let error = error {
            print("❌ Error discovering characteristics: \(error.localizedDescription)")
            return
        }
        guard let characteristics = service.characteristics else {
            print("❌ No characteristics found for service: \(service.uuid.uuidString)")
            return
        }
        
        let serviceUUID = service.uuid.uuidString
        print("🔵 Discovered characteristics for service \(serviceUUID):")
        
        if (serviceUUID.contains("2EAB")) {
            characteristics.forEach { characteristic in
                let properties = characteristicPropertiesDescription(characteristic)
                let characterUUID = characteristic.uuid.uuidString
                print("  - Characteristic: \(characterUUID), Properties: \(properties)")
                
                if characterUUID.contains("2EAB") {
                    commandCharacteristicUUID = characteristic.uuid
                    if characteristic.properties.contains(.write) {
                        self.writeCharacteristic = characteristic
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                           self.delegate?.bluetoothManagerDidDiscoverCharacteristics()
                           self.delegate?.bluetoothManagerDidSetUUID(characteristic.uuid) // For compatibility
                       }
                    } else if characteristic.properties.contains(.notify) {
                        self.notifyCharacteristic = characteristic
                        peripheral.setNotifyValue(true, for: characteristic)
                        print("  Enabled notify, Properties: \(properties)")
                    }
                    // self.writeCharacteristic = characteristic
                    
                    
                }
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        if let error = error {
            print("❌ Error reading RSSI: \(error.localizedDescription)")
            return
        }
        print("🔵 RSSI read: \(RSSI) dBm")
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error = error {
            print("❌ Error reading characteristic: \(error.localizedDescription)")
            return
        }
        if let value = characteristic.value {
            print("🔵 Received data from characteristic \(characteristic.uuid.uuidString): \(value.hexEncodedString())")
            commandManager?.handleReceivedData(value, for: characteristic)
        }
    }
    
    private func characteristicPropertiesDescription(_ characteristic: CBCharacteristic) -> String {
        var properties: [String] = []
        if characteristic.properties.contains(.read) { properties.append("read") }
        if characteristic.properties.contains(.write) { properties.append("write") }
        if characteristic.properties.contains(.notify) { properties.append("notify") }
        if characteristic.properties.contains(.writeWithoutResponse) { properties.append("writeWithoutResponse") }
        return properties.joined(separator: ", ")
    }
}

extension Data {
    func hexEncodedString() -> String {
        return map { String(format: "%02hhx", $0) }.joined()
    }
}

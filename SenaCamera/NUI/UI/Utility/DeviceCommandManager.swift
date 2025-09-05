import Foundation
import CoreBluetooth

protocol DeviceCommandManagerDelegate: AnyObject {
    func deviceCommandManagerDidReceiveUsername(_ username: String)
    func deviceCommandManagerDidFailWithError(_ error: Error)
    // Future delegate methods
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String)
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool)
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool)
    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool)
    func deviceCommandManagerDidCameraConfigurationChanged()
    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String)
}

enum CommandError: Error {
    case invalidResponse
    case characteristicNotFound
    case peripheralNotConnected
    case alreadySending
}

class DeviceCommandManager {
    weak var delegate: DeviceCommandManagerDelegate?
    private weak var bluetoothManager: BluetoothManager?
    
    // Use discovered characteristic UUID
    private var commandCharacteristicUUID: CBUUID? {
        return bluetoothManager?.commandCharacteristicUUID
    }
    
    init(bluetoothManager: BluetoothManager) {
        self.bluetoothManager = bluetoothManager
    }
    
    func sendCommandIdByParameter(_ commandID: [UInt8]) {
        guard let peripheral = bluetoothManager?.connectedPeripheral else {
            delegate?.deviceCommandManagerDidFailWithError(CommandError.peripheralNotConnected)
            return
        }

        guard let uuid = commandCharacteristicUUID else {
            delegate?.deviceCommandManagerDidFailWithError(CommandError.characteristicNotFound)
            return
        }

        guard !bluetoothManager!.isSending else {
            delegate?.deviceCommandManagerDidFailWithError(CommandError.alreadySending)
            print("❌ Already sending a command.")
            return
        }

        DispatchQueue.main.async {
            let commandData = Data(commandID)
            self.bluetoothManager?.writeValue(commandData, forCharacteristicUUID: uuid, to: peripheral, type: .withoutResponse)
            print("🔵 Sent command: \(commandData.hexEncodedString()) without response")
        }
    }
    
    func getWifiInfo() {
        print("Call get wifi info")
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x09, 0x91, 0x00]
        sendCommandIdByParameter(commandID)
    }
    
    func getCameraStatus() {
        print("Call get camera status")
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x05, 0x90, 0x00]
        sendCommandIdByParameter(commandID)
    }
    
    func getFirmwareVersion() {
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x05, 0x02, 0x00]
        sendCommandIdByParameter(commandID)
    }
    
    func getUsername() {
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x01, 0x02, 0x00]
        sendCommandIdByParameter(commandID)
    }
    
    func setCameraOnOff(value: Bool) {
        print("Call camera onoff")
        let isOnOff: UInt8 = value ? 0x01 : 0x00
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x09, 0x93, isOnOff]
        sendCommandIdByParameter(commandID)
    }
    
    func setWifiOnOff(value: Bool) {
        print("Call wifi onoff")
        let isOnOff: UInt8 = value ? 0x01 : 0x00
        let commandID: [UInt8] = [0xff, 0x01, 0x00, 0x01, 0x09, 0x90, isOnOff]
        sendCommandIdByParameter(commandID)
    }
    
    func getCamOnOffStatus() {
    }
     
    func setWiFiInfo(ssid: String, password: String) {
        // Format SSID and password to 32 bytes each, padded with 0x00
        let ssidData = ssid.padding(toLength: 32, withPad: "\0", startingAt: 0).data(using: .utf8)!
        let passwordData = password.padding(toLength: 32, withPad: "\0", startingAt: 0).data(using: .utf8)!
        
        // Construct command: [0xff, 0x01, 0x00, 0x41, 0x09, 0x92, 0x00, ssid, password]
        var commandID: [UInt8] = [0xff, 0x01, 0x00, 0x40, 0x09, 0x92]
        commandID.append(contentsOf: ssidData)
        commandID.append(contentsOf: passwordData)
        
        sendCommandIdByParameter(commandID)
    }
    
    func setWiFiStatus(isOn: Bool) {
        // TODO: Implement 0x0990 command
        print("🔵 Set WiFi Status not implemented yet")
    }
    
    func setCameraStatus(isOn: Bool) {
        // TODO: Implement 0x0993 command
        print("🔵 Set Camera Status not implemented yet")
    }
    
    func handleReceivedData(_ data: Data, for characteristic: CBCharacteristic) {
//        guard characteristic.uuid == bluetoothManager?.commandCharacteristicUUID else {
//            print("🔵 Ignoring data from unknown characteristic: \(characteristic.uuid.uuidString)")
//            return
//        }
        
        print("🔵 Received data: \(data.hexEncodedString())")
        
        // Validate header, length, and command ID
        guard data.count >= 6
        else {
            delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
            print("❌ Invalid response format: \(data.hexEncodedString())")
            return
        }
        
        let commandID = (data[4], data[5])
        print("🔵 commandID: \(commandID)")
        
        switch commandID {
        case (0x81, 0x02): // Get Username
            let payload = data.subdata(in: 8..<data.count)
            if let nullIndex = payload.firstIndex(of: 0x00),
               let username = String(data: payload[..<nullIndex], encoding: .utf8) {
                delegate?.deviceCommandManagerDidReceiveUsername(username)
                print("✅ Received username: \(username)")
            } else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Failed to decode username: \(data.hexEncodedString())")
            }
        case (0x89, 0x93): // Get Version Info
            let payload = data.subdata(in: 6..<data.count)
            guard payload.count >= 1 else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Payload too short for camera onoff: \(payload.hexEncodedString())")
                return
            }
            
            let status = payload[0]
            if (status == 1) {
                delegate?.deviceCommandManagerDidReceiveCameraStatus(true)
            }
            print("camera onoff status \(status)")
        case (0x89, 0x90): // Get Version Info
            let payload = data.subdata(in: 6..<data.count)
            guard payload.count >= 1 else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Payload too short for version info: \(payload.hexEncodedString())")
                return
            }
            
            let status = payload[0]
            if (status == 1 || status == 0) {
                delegate?.deviceCommandManagerDidReceiveWifiOnOffStatus(true)
            }
            print("camera wifi status \(status)")
        case (0x85, 0x02): // Get Version Info
            let payload = data.subdata(in: 6..<data.count)
            guard payload.count >= 5 else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Payload too short for version info: \(payload.hexEncodedString())")
                return
            }
            
            let major = payload[0]
            let minor = payload[1]
            let sub = payload[3]
            let version = "\(major).\(minor).\(sub)"
            
            //delegate?.deviceCommandManagerDidReceiveVersion(version)
            print("✅ Received version: \(version)")
            AppUtility.currentFirmwareVersion = version
            delegate?.deviceCommandManagerDidReceiveFirmwareVersionStatus(version)
        case (0x89, 0x91): // Get WiFi Info
            if (data.count > 8) {
                guard data.count >= 7 + 64 else {
                    delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                    print("❌ Payload too short for Wi-Fi info: \(data.hexEncodedString())")
                    return
                }

                let payload = data.subdata(in: 7..<data.count) // Skip up to status code

                let ssidData = payload.subdata(in: 0..<32)
                let passwordData = payload.subdata(in: 32..<64)

                let ssid = String(bytes: ssidData.prefix { $0 != 0 }, encoding: .utf8) ?? "(invalid ssid)"
                let password = String(bytes: passwordData.prefix { $0 != 0 }, encoding: .utf8) ?? "(invalid password)"

                AppUtility.wifiSSID = ssid
                AppUtility.wifiPassword = password
                print("✅ Received WiFi SSID: \(ssid)")
                print("✅ Received WiFi Password: \(password)")
            }
        case (0x89, 0x92): // Set WiFi Info
            if data.count >= 9 {
                let payload = data.subdata(in: 7..<data.count) // Skip up to status code

                let ssidData = payload.subdata(in: 0..<32)
                let passwordData = payload.subdata(in: 32..<64)
                
                let ssid = String(bytes: ssidData.prefix { $0 != 0 }, encoding: .utf8) ?? "(invalid ssid)"
                let password = String(bytes: passwordData.prefix { $0 != 0 }, encoding: .utf8) ?? "(invalid password)"
                
                AppUtility.wifiSSID = ssid
                AppUtility.wifiPassword = password
                // delegate?.deviceCommandManagerDidReceiveWiFiSetStatus(success: success)
                
                delegate?.deviceCommandManagerDidReceiveWiFiInfo(ssid: ssid, password: password)
            } else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Invalid WiFi set response: \(data.hexEncodedString())")
            }
        case (0x89, 0x90): // WiFi On/Off
            if data.count >= 9 {
                let isOn = data[8] == 0x01
                // delegate?.deviceCommandManagerDidReceiveWiFiStatus(isOn: isOn)
                print("✅ WiFi Status: \(isOn ? "On" : "Off")")
            } else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Invalid WiFi status response: \(data.hexEncodedString())")
            }
        case (0x0c, 0x07): // WiFi On/Off
            print("Camera status changed \(data.count)")
            if data.count >= 5 {
                delegate?.deviceCommandManagerDidCameraConfigurationChanged()
            } else {
                delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
                print("❌ Invalid WiFi status response: \(data.hexEncodedString())")
            }
        default:
            delegate?.deviceCommandManagerDidFailWithError(CommandError.invalidResponse)
            print("❌ Unknown command ID: \(data.hexEncodedString())")
        }
    }
}


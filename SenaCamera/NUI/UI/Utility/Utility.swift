import UIKit
import SystemConfiguration.CaptiveNetwork
import CoreLocation
import AVFoundation
import NetworkExtension

// Global helper to control orientation lock
struct AppUtility {
    static var isBLEConnected: Bool = false
    static var latestFirmwareVersion: String = ""
    static var currentFirmwareVersion: String = ""
    static var wifiSSID: String = ""
    static var wifiPassword: String = ""
    static var isUpdatingFirmware: Bool = false
    // static var isStoppedSearching: Bool = false
    static var changingDevicePassword: String = ""
    static var bluetoothManager: BluetoothManager?
    static var firmwareManager = FirmwareManager()
    
    static func lockOrientation(_ orientation: UIInterfaceOrientationMask, andRotateTo rotateOrientation: UIInterfaceOrientation? = nil) {
        if let delegate = UIApplication.shared.delegate as? AppDelegate {
            delegate.orientationLock = orientation
        }

        if let rotateOrientation = rotateOrientation {
            UIDevice.current.setValue(rotateOrientation.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
    
    static var hasAcceptedTerms: Bool {
        get { UserDefaults.standard.bool(forKey: "hasAcceptedTerms") }
        set { UserDefaults.standard.set(newValue, forKey: "hasAcceptedTerms") }
    }
    
    static var hasLaunchedBefore: Bool {
        get { UserDefaults.standard.bool(forKey: "hasLaunchedBefore") }
        set { UserDefaults.standard.set(newValue, forKey: "hasLaunchedBefore") }
    }
    
    static var lastDeviceUUID: String? {
        get { UserDefaults.standard.string(forKey: "lastDeviceUUID") }
        set { UserDefaults.standard.set(newValue, forKey: "lastDeviceUUID") }
    }

    static func getWiFiSSID() -> String? {
        guard let interfaces = CNCopySupportedInterfaces() as? [String] else {
            print("❌ No supported interfaces")
            return nil
        }

        for interface in interfaces {
            if let info = CNCopyCurrentNetworkInfo(interface as CFString) as NSDictionary? {
                if let ssid = info["SSID"] as? String {
                    return ssid
                }
            }
        }

        print("❌ SSID not found")
        return nil

    }
    
    static func connectToCameraWiFi(ssid: String, password: String, completion: @escaping (String) -> Void) {
        print("🔵 Connecting to camera Wi-Fi: \(ssid), \(password)")
        
        let configuration = NEHotspotConfiguration(ssid: ssid, passphrase: password, isWEP: false)
        configuration.joinOnce = false

        // Optional: remove old config to ensure callback is triggered cleanly
        NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: ssid)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NEHotspotConfigurationManager.shared.apply(configuration) { error in
                DispatchQueue.main.async {
                    if let error = error {
                        if (error as NSError).code == NEHotspotConfigurationError.alreadyAssociated.rawValue {
                            print("✅ Already connected to \(ssid)")
                            completion("success")
                        } else {
                            print("❌ Failed to connect: \(error.localizedDescription)")
                            completion(error.localizedDescription)
                        }
                    } else {
                        print("✅ Successfully connected to \(ssid)")
                        completion("success")
                    }
                }
            }
        }
    }
    
    static func isConnected() -> Bool {
        var ret = false
        
        var ssid = ""
        var deviceSSID = AppUtility.wifiSSID
        
        if deviceSSID == "" {
            let lastItem = DeviceManager.shared.latestConnectedDevice()
            deviceSSID = lastItem?.ssid ?? ""
        }
        
        let lastDevice = DeviceManager.shared.latestConnectedDevice()
        
        if let ssidStr = AppUtility.getWiFiSSID() {
            ssid = ssidStr
            print("connected Wifi SSID: \(ssid)")
            if deviceSSID != "" {
                if ssid == deviceSSID {
                    ret = true
                }
            } else {
                // Check if current SSID matches any saved device
                for device in DeviceManager.shared.devices {
                    if ssid == device.ssid {
                        ret = true
                        break
                    }
                }
            }
            
        } else {
            print("Not connected to WiFi")
        }
        
        return ret;
    }
    
    static func fetchAppStoreVersion(bundleID: String, completion: @escaping (String?) -> Void) {
        let urlString = "https://itunes.apple.com/lookup?bundleId=\(bundleID)"
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        let task = URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let results = json["results"] as? [[String: Any]],
                   let appInfo = results.first,
                   let appStoreVersion = appInfo["version"] as? String {
                    completion(appStoreVersion)
                } else {
                    completion(nil)
                }
            } catch {
                completion(nil)
            }
        }
        task.resume()
    }
    
    static func applyLineHeight(label: UILabel, text: String, lineHeightMultiplier: CGFloat) {
        guard let font = label.font else { return }
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = font.pointSize * lineHeightMultiplier
        paragraphStyle.maximumLineHeight = font.pointSize * lineHeightMultiplier
        paragraphStyle.alignment = .center
        
        let attributedText = NSAttributedString(
            string: text,
            attributes: [
                .paragraphStyle: paragraphStyle,
                .baselineOffset: (paragraphStyle.minimumLineHeight - font.lineHeight) / 4,
                .font: font
            ]
        )
        
        label.attributedText = attributedText
    }
    
   static func playShutterSound() {
        var shutterPlayer: AVAudioPlayer?

        guard let url = Bundle.main.url(forResource: "Capture_Shutter", withExtension: "wav") else { return }
        do {
            shutterPlayer = try AVAudioPlayer(contentsOf: url)
            shutterPlayer?.prepareToPlay()
            shutterPlayer?.play()
        } catch {
            print("Error playing shutter sound: \(error)")
        }
    }
    
    static func translateSecsToString(mseconds: UInt) -> String {
        let seconds = mseconds / 1000
        // let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}

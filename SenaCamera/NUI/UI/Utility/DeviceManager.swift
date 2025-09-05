import Foundation

struct DeviceItem: Codable, Equatable {
    let uuid: String
    var deviceName: String
    var productId: String
    var date: Date
    var ssid: String
    var password: String
    var serialNumber: String
    var isFirstUse: Bool
    var isPasswordConfirmed: Bool
}

class DeviceManager {
    static let shared = DeviceManager()
    
    private let key = "SavedDeviceItems"
    private(set) var devices: [DeviceItem] = []

    private init() {}

    // Load saved devices
    func loadDevices() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([DeviceItem].self, from: data) else {
            devices = []
            return
        }
        devices = decoded
    }

    func setDevices(_ newDevices: [DeviceItem]) {
        devices = newDevices
        saveDevices()
    }
    
    // Save devices to UserDefaults
    private func saveDevices() {
        if let data = try? JSONEncoder().encode(devices) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // Add device if not duplicate
    func addDevice(_ device: DeviceItem) {
        if !devices.contains(where: { $0.uuid == device.uuid }) {
            devices.append(device)
            saveDevices()
        }
    }

    // Update existing device
    func updateDevice(_ updated: DeviceItem) {
        if let index = devices.firstIndex(where: { $0.uuid == updated.uuid }) {
            devices[index] = updated
            saveDevices()
        }
    }

    // Remove by UUID
    func removeDevice(uuid: String) {
        devices.removeAll { $0.uuid == uuid }
        saveDevices()
    }

    func latestConnectedDevice() -> DeviceItem? {
        return devices.max(by: { $0.date < $1.date })
    }
    
    // Clear all devices
    func clearAll() {
        devices = []
        UserDefaults.standard.removeObject(forKey: key)
    }
}

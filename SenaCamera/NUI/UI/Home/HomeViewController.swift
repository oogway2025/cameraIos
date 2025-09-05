// MARK: - Modified HomeViewController
import UIKit
import Foundation
import CoreLocation
import CoreBluetooth

class TopAlignedLabel: UILabel {
    override func drawText(in rect: CGRect) {
        let textRect = super.textRect(forBounds: rect, limitedToNumberOfLines: numberOfLines)
        super.drawText(in: CGRect(x: rect.origin.x,
                                  y: rect.origin.y,
                                  width: textRect.width,
                                  height: textRect.height))
    }
}

class HomeViewController: UIViewController, BluetoothManagerDelegate, DeviceCommandManagerDelegate, DeviceListViewControllerDelegate  {
    @IBOutlet weak var labelVersion: UILabel!
    @IBOutlet weak var imgSD: UIImageView!
    @IBOutlet weak var imgBattery: UIImageView!
    @IBOutlet weak var imgDevice: UIImageView!
    @IBOutlet weak var labelBatteryPercentage: UILabel!
    @IBOutlet weak var labelDeviceName: UILabel!
    @IBOutlet weak var labelMedia: UILabel!
    @IBOutlet weak var labelPreference: UILabel!
    @IBOutlet weak var viewInfo: UIView!
    @IBOutlet weak var btnPreview: UIButton!
    @IBOutlet weak var btnPreference: UIButton!
    @IBOutlet weak var labelNotConnected: UILabel!
    @IBOutlet weak var imgNotConnected: UIImageView!

    private var loadingBarView: LoadingBarView!
    private var isProcessing = false
    
    var isVersionLatest: Bool  = false
    var isConnected: Bool = false
    var isDeviceNew = false
    var isConnecting: Bool = false

    private var bluetoothManager: BluetoothManager!
    private var deviceCommandManager: DeviceCommandManager?
    private var firmwareFilePaths: [String]? // Store split file paths
    
    private var isDoingOnHome: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !isDeviceNew {
            fetchFirmware()
        }
        
        DeviceManager.shared.loadDevices()
        print("Loaded devices: \(DeviceManager.shared.devices)")
        setUIStyle()
        setupLoadingBar()
        
        if isDeviceNew {
            bluetoothManager = AppUtility.bluetoothManager
        } else {
            bluetoothManager = BluetoothManager()
            AppUtility.bluetoothManager = bluetoothManager
        }
        
        deviceCommandManager = DeviceCommandManager(bluetoothManager: bluetoothManager)
        bluetoothManager.commandManager = deviceCommandManager
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSDKDisconnection),
            name: NSNotification.Name("SDKDisconnectedNotification"),
            object: nil
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        bluetoothManager.delegate = self
        deviceCommandManager?.delegate = self
        isConnected = AppUtility.isConnected()
        updateUI()
        DeviceManager.shared.loadDevices()
        isDoingOnHome = true
        if isDeviceNew {
            if isConnected {
                // No action needed
            } else {
                destrotySDK()
            }
        } else {
            if isConnected {
                loadingBarView.show() // Show loading bar
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                    let uuid = AppUtility.lastDeviceUUID
                    connectDevice()
//                    if let discoveredDevice = bluetoothManager.discoveredDevices.first(where: { $0.peripheral.identifier.uuidString == uuid }) {
//                        self.bluetoothManager.connect(to: discoveredDevice.peripheral)
//                    }
                }
            } else {
                destrotySDK()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                    onPreview(self)
                }
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        bluetoothManager.stopScanning()
        isDoingOnHome = false
    }
    
    func setUIStyle() {
        viewInfo.layer.cornerRadius = 24
        viewInfo.clipsToBounds = true
    
        labelVersion.layer.cornerRadius = 6
        labelVersion.clipsToBounds = true
        labelVersion.font = AppFonts.dR14
        
        let versionTap = UITapGestureRecognizer(target: self, action: #selector(showVersionTooltip))
        labelVersion.isUserInteractionEnabled = true
        labelVersion.addGestureRecognizer(versionTap)
        
        if isVersionLatest {
            labelVersion.backgroundColor = UIColor(named: "Gray600")
            labelVersion.textColor = UIColor(named: "Gray100")
        } else {
            labelVersion.backgroundColor = UIColor(named: "PointOrange")
            labelVersion.textColor = UIColor(named: "GrayWhite")
        }
        
        labelDeviceName.font = AppFonts.hB24
        labelBatteryPercentage.font = AppFonts.nSB14
        labelMedia.font = AppFonts.bR16
        labelPreference.font = AppFonts.bR16
        
        btnPreview.layer.cornerRadius = 16
        btnPreview.titleLabel?.font = AppFonts.bB16
        
        labelNotConnected.font = AppFonts.bM16
        labelNotConnected.textColor = UIColor(named: "Gray300")
    }

    func updateUI() {
        labelVersion.isHidden = !isConnected
        imgSD.isHidden = !isConnected
        imgBattery.isHidden = !isConnected
        labelBatteryPercentage.isHidden = !isConnected
        
        labelNotConnected.isHidden = isConnected
        imgNotConnected.isHidden = isConnected
        
        btnPreview.backgroundColor = UIColor(named: isConnected ? "PrimaryDefault" : "Gray700")
        btnPreview.setTitleColor(UIColor(named: isConnected ? "Gray900" : "GrayWhite"), for: .normal)
        btnPreview.setTitle(isConnected ? "Preview" : "Connect", for: .normal)
        
        btnPreference.isEnabled = isConnected
        
        labelDeviceName.text = DeviceManager.shared.latestConnectedDevice()?.deviceName
    }

    func getAppVersion() {
        let currentVersion = AppUtility.currentFirmwareVersion
        let latestVersion = AppUtility.latestFirmwareVersion

        if (latestVersion == currentVersion) {
            labelVersion.backgroundColor = UIColor(named: "Gray600")
            labelVersion.textColor = UIColor(named: "Gray100")
        } else {
            labelVersion.backgroundColor = UIColor(named: "PointOrange")
            labelVersion.textColor = UIColor(named: "GrayWhite")
        }
        
        let versionWithPrefix = "v\(currentVersion)"
        labelVersion.text = versionWithPrefix
    }

    func updateDeviceStatus() {
        let isSDExist = SDKBridgeWrapper.checkSDCardExist()
        DispatchQueue.main.async {
            self.imgSD.isHidden = !isSDExist
        }
        
        let batteryLevel = SDKBridgeWrapper.getBatteryLevel()
        print("Battery level \(batteryLevel)");
        updateBatteryStatus(UInt(batteryLevel))
        
        if isDeviceNew {
            showConnectionResultModalWithStatus(isSuccess: SDKBridgeWrapper.isSDKInitialized())
        }
        
        if SDKBridgeWrapper.isSDKInitialized() {
            var item = DeviceManager.shared.latestConnectedDevice()
            item?.date = Date()
            
            guard let updated = item else {
                return
            }
            
            DeviceManager.shared.updateDevice(updated)
        }
    }

    func updateBatteryStatus(_ level: UInt) {
        let imageName: String

        switch level {
        case 0...10:
            imageName = "ic_home_battery10"
        case 11...20:
            imageName = "ic_home_battery20"
        case 21...40:
            imageName = "ic_home_battery40"
        case 41...60:
            imageName = "ic_home_battery60"
        case 61...80:
            imageName = "ic_home_battery80"
        case 81...100:
            imageName = "ic_home_battery100"
        default:
            imageName = "ic_home_battery100" // fallback
        }

        DispatchQueue.main.async {
            self.imgBattery.image = UIImage(named: imageName)
            self.labelBatteryPercentage.text = "\(level)%"
        }
    }
    
    private func connectDevice() {
        DispatchQueue.global().async {
            let totalCheckCount = 8
            var remainingChecks = totalCheckCount
            var isInitialized = false
            
            if SDKBridgeWrapper.isSDKInitialized() {
                print("✅ SDK is already initialized 1.")
                self.updateDeviceStatus()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                    self.checkFirmwareVersion()
                }
                self.loadingBarView.hide()
                return
            }
                
            while remainingChecks > 0 {
                if isInitialized {
                    print("✅ SDK is already initialized.")
                    self.updateDeviceStatus()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                        self.checkFirmwareVersion()
                    }
                    break  // Exit the loop if the SDK has been successfully initialized
                }

                print("🔄 Attempting to initialize SDK... (\(totalCheckCount - remainingChecks + 1)/\(totalCheckCount))")

                if SDKBridgeWrapper.initializeSDK() {
                    DispatchQueue.main.async {
                        if SDKBridgeWrapper.isSDKInitialized() {
                            print("✅ SDK initialized successfully.")
                            isInitialized = true
                            self.updateDeviceStatus()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                                self.checkFirmwareVersion()
                            }
                        } else {
                            print("⚠️ SDK initialization called but still not initialized.")
                        }
                        self.loadingBarView.hide()
                    }
                } else {
                    remainingChecks -= 1
                    print("SDK initialization failed. Retry attempt \(totalCheckCount - remainingChecks)")
                    sleep(3)
                }
            }
            
            if remainingChecks <= 0 {
                DispatchQueue.main.async {
                    print("Failed to initialize SDK after multiple attempts.")
                    self.isConnected = AppUtility.isConnected()
                    self.updateUI()
                    self.loadingBarView.hide()
                    self.showConnectionResultModalWithStatus(isSuccess: false)
                }
            }
        }
    }
    
    private func destrotySDK() {
        DispatchQueue.global().async {
            if SDKBridgeWrapper.isSDKInitialized() {
                SDKBridgeWrapper.destorySDK()
                print("SDK is destoryed.")
            }
        }
    }

    private func setupLoadingBar() {
        loadingBarView = LoadingBarView()
        loadingBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingBarView)
        
        NSLayoutConstraint.activate([
            loadingBarView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingBarView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showAgreeModal(onContinue: @escaping () -> Void) {
        let modal = AgreeConfirmPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Set up your device before connecting to the app. Any changes you make will be applied once connected."
        modal.contentString = "Don't show again"
        modal.btnOkString = " Agree"
        present(modal, animated: true, completion: nil)
    }
    
    private func showFirmwareUpdateModal(onContinue: @escaping () -> Void) {
        let modal = FirmwareUpdatePopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "New Firmware Available"
        modal.contentString = "Keep your device up to date with the latest features."
        modal.btnOkString = "Update Firmware"
        present(modal, animated: true, completion: nil)
    }
    
    private func showConnectionResultModal(onContinue: @escaping () -> Void, isSuccess: Bool) {
        let modal = ConnectionResultPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.isSuccess = isSuccess
        modal.topTitle = isSuccess ? "You're Ready!" : "Connection Failed"
        modal.contentString = isSuccess ? "Start exploring your device by checking the \"User Guide\"." : "Make sure Bluetooth is enabled and your device is turned on."
        modal.btnString = isSuccess ? "User Guide" : "How to Connect"
        present(modal, animated: true, completion: nil)
    }
    
    private func showConnectionResultModalWithStatus(isSuccess: Bool) {
        DispatchQueue.main.async { [self] in
            if isSuccess {
                showConnectionResultModal(onContinue: { [weak self] in
                    // self?.showModalAndConnectDevice()
                    self?.performSegue(withIdentifier: "toPDF", sender: nil)
                }, isSuccess: true)
            } else {
                isConnected = AppUtility.isConnected()
                updateUI()
                showConnectionResultModal(onContinue: { [weak self] in
                    // self?.showModalAndConnectDevice()
                    self?.performSegue(withIdentifier: "toHowToConnect", sender: nil)
                }, isSuccess: false)
            }
        }
    }
    
    private func showConnectingModal(onContinue: @escaping () -> Void, name: String, uuid: String) {
        let modal = ConnectingPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = name
        
        let lastFour = uuid.suffix(4)
        modal.contentString = "B/D: \(uuid)"
        present(modal, animated: true, completion: nil)
    }
    
    private func showConnectedModal(onContinue: @escaping () -> Void) {
        let modal = ConnectedPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Connected"
        modal.btnString = "Ok"
        present(modal, animated: true, completion: nil)
    }
    
    @objc private func showVersionTooltip() {
        if isVersionLatest {
            return
        }
        
        view.subviews.filter { $0 is TooltipView }.forEach { $0.removeFromSuperview() }
        let tooltip = TooltipView(text: "New firmware now available!")
        tooltip.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tooltip)
        view.bringSubviewToFront(tooltip)

        NSLayoutConstraint.activate([
            tooltip.topAnchor.constraint(equalTo: labelVersion.bottomAnchor, constant: 8),
            tooltip.leadingAnchor.constraint(equalTo: labelVersion.leadingAnchor, constant: -8),
            tooltip.widthAnchor.constraint(lessThanOrEqualToConstant: 269),
            tooltip.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
            tooltip.heightAnchor.constraint(equalToConstant: 54) // Match intrinsic height
        ])

        view.setNeedsLayout()
        view.layoutIfNeeded()
        print("TooltipView frame after layout: \(tooltip.frame)")
    }

    private func fetchFirmware() {
        AppUtility.firmwareManager.fetchXMLContent { [weak self] result in
            guard self != nil else { return }
            
            switch result {
            case .success(let packages):
                print("Available firmware packages:")
                for package in packages {
                    print("URL: \(package.url), Size: \(package.size) bytes, Language: \(package.language ?? "Unknown")")
                }
            case .failure(let error):
                print("Failed to fetch firmware packages: \(error)")
            }
        }
    }
    
    func checkFirmwareVersion() {
        print("Current version: \(AppUtility.currentFirmwareVersion), Latest Version: \(AppUtility.latestFirmwareVersion)")
        if (AppUtility.currentFirmwareVersion == "" || AppUtility.latestFirmwareVersion == "")
        {
            return
        }
            
        if (AppUtility.currentFirmwareVersion != AppUtility.latestFirmwareVersion) {
            isVersionLatest = false
            showFirmwareUpdateModal {
                self.performSegue(withIdentifier: "toFirmwareUpdate", sender: nil)
            }
        } else {
            print("Firmware is latest")
            isVersionLatest = true
        }
    }
    
    // MARK: - BluetoothManagerDelegate
    
    func bluetoothManagerDidUpdateState(_ isPoweredOn: Bool) {
        print("🔵 Bluetooth state updated: \(isPoweredOn)")
        if isPoweredOn {
            bluetoothManager.startScanning()
        } else if !isPoweredOn {
            print("⚠️ Bluetooth is off or unauthorized.")
        }
    }
    
    func bluetoothManagerDidDiscoverDevice(_ name: String?, uuid: UUID, serial: String) {
        print("🔵 Discovered device: \(name ?? "Unknown") (\(uuid))")
    }
    
    func bluetoothManagerDidConnect(_ peripheral: CBPeripheral) {
        print("✅ BLE connected: \(peripheral.name ?? "Unknown")")
        DispatchQueue.main.async { [self] in
            AppUtility.isBLEConnected = true
        }
    }
    
    func bluetoothManagerDidFailToConnect(_ peripheral: CBPeripheral, error: Error?) {
        print("❌ BLE connection failed: \(peripheral.name ?? "Unknown")")
        DispatchQueue.main.async {
            // self.isConnected = false
            // self.updateUI()
        }
    }
    
    func bluetoothManagerDidDisconnect(_ peripheral: CBPeripheral, error: Error?) {
        print("🔵 BLE disconnected: \(peripheral.name ?? "Unknown")")
        DispatchQueue.main.async {
            AppUtility.isBLEConnected = false
        }
    }
    
    func bluetoothManagerDidSetUUID(_ uuid: CBUUID) {
        print("✅ UUID setted: \(uuid)")
        if isConnected {
            loadingBarView.show(text: "")
            DispatchQueue.main.async { [self] in
                self.deviceCommandManager?.getFirmwareVersion()
            }
        }
    }
    
    func bluetoothManagerDidDiscoverCharacteristics() {
        // No action needed here
    }

    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String) {
        print("Current version \(version), isUpdating: \(AppUtility.isUpdatingFirmware)")
        getAppVersion()
        if isConnected {
            if isDeviceNew {
                showConnectionResultModalWithStatus(isSuccess: true)
                self.checkFirmwareVersion()
                self.connectDevice()
            } else {
                self.checkFirmwareVersion()
                self.connectDevice()
            }
        } else {
            self.deviceCommandManager?.setWifiOnOff(value: true)
        }
    }

    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool) {
        if !isDoingOnHome && isProcessing {
            return;
        }
        
        isProcessing = true
        print("Call connect wifi")
        if !AppUtility.isUpdatingFirmware {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                AppUtility.connectToCameraWiFi(ssid: AppUtility.wifiSSID, password: AppUtility.wifiPassword) { [self] success in
                    if success == "success" {
                        isConnected = AppUtility.isConnected()
                        updateUI()
                        loadingBarView.show(text: "")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
                            connectDevice()
                        }
                        
                        isProcessing = false
                        print("🚀 Ready to communicate with camera!")
                    } else {
                        if success.contains("user's approval") {
                            loadingBarView.hide()
                            // if isDeviceNew {
                            showConnectionResultModalWithStatus(isSuccess: false)
                            isProcessing = false
                            // }
                        }
                        
                        if success.contains("Failed to connect to camera Wi-Fi") {
                            loadingBarView.hide()
                            showConnectionResultModalWithStatus(isSuccess: false)
                            isProcessing = false
                        }
                        print("❌ Failed to connect to camera Wi-Fi.")
                    }
                }
            }
        }
    }
    
    // MARK: - DeviceCommandManagerDelegate
    
    func deviceCommandManagerDidReceiveUsername(_ username: String) {
        DispatchQueue.main.async {
            print("✅ Username: \(username)")
        }
    }
    
    func deviceCommandManagerDidFailWithError(_ error: Error) {
        DispatchQueue.main.async {
            print("❌ Command error: \(error.localizedDescription)")
        }
    }

    func deviceCommandManagerDidCameraConfigurationChanged() {}
    
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String) {
        if (isProcessing) {
            return
        }
        
        isProcessing = true
        print("get wifi value in home")
        if isDeviceNew {
            AppUtility.lastDeviceUUID = bluetoothManager.connectedPeripheral?.identifier.uuidString
            
            guard let uuid = bluetoothManager.connectedPeripheral?.identifier.uuidString,
                  let deviceName = bluetoothManager.connectedPeripheral?.name else {
                print("Unable to save device to database")
                isProcessing = false
                return
            }
            
            if let discoveredDevice = bluetoothManager.discoveredDevices.first(where: { $0.peripheral.identifier.uuidString == uuid }) {
                let item = DeviceItem(
                    uuid: uuid,
                    deviceName: deviceName,
                    productId: "SC100",
                    date: Date(),
                    ssid: AppUtility.wifiSSID,
                    password: AppUtility.wifiPassword,
                    serialNumber: discoveredDevice.serial,
                    isFirstUse: true,
                    isPasswordConfirmed: false
                )

                DeviceManager.shared.addDevice(item)
            }
        }
        
        loadingBarView.show(text: "")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [self] in
            isProcessing = false
            self.deviceCommandManager?.getFirmwareVersion()
        }
    }
    
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool) {
        print("camera turned off")
    }
    
    @objc private func handleSDKDisconnection() {
        if AppUtility.isUpdatingFirmware {
            return
        }

        DispatchQueue.main.async { [self] in
            isConnected = false
            updateUI()
            destrotySDK()
            showConnectionResultModalWithStatus(isSuccess: false)
        }
    }
    
    func didRequestAddNewDevice(_ controller: DeviceListViewController) {
        if isDeviceNew {
        } else {
            if let appAllowVC = self.presentingViewController as? AllowAppViewController {
                self.dismiss(animated: true) {
                    appAllowVC.presentConnectingViewController()
                }
            }
        }
    }
    
    @IBAction func onDeviceList(_ sender: Any) {
        performSegue(withIdentifier: "toDeviceList", sender: nil)
    }
    
    @IBAction func onSetting(_ sender: Any) {
        performSegue(withIdentifier: "toSettings", sender: nil)
    }
    
    @IBAction func onPreview(_ sender: Any) {
        if isConnected {
            if SDKBridgeWrapper.isSDKInitialized() {
                performSegue(withIdentifier: "toPreview", sender: nil)
            } else {
                self.isConnecting = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [self] in
                    connectDevice()
                }
            }
        } else {
            let uuid = isDeviceNew ? bluetoothManager.connectedPeripheral?.identifier.uuidString : AppUtility.lastDeviceUUID

            print("Discovered devices \(bluetoothManager.discoveredDevices)")
            if let discoveredDevice = bluetoothManager.discoveredDevices.first(where: { $0.peripheral.identifier.uuidString == uuid }) {
                self.isConnecting = true
                showConnectingModal(onContinue: {
                    if AppUtility.isBLEConnected {
                        self.showConnectedModal {
                            self.isConnecting = false
                            self.loadingBarView.show(text: "")
                            DispatchQueue.main.async { [self] in
                                self.deviceCommandManager?.getFirmwareVersion()
                                self.deviceCommandManager?.getWifiInfo()
                            }
                        }
                    } else {
                        DispatchQueue.main.async { [self] in
                            showConnectionResultModalWithStatus(isSuccess: false)
                        }
                    }
                }, name: discoveredDevice.peripheral.name ?? "unknown", uuid: discoveredDevice.serial)
                self.bluetoothManager.connect(to: discoveredDevice.peripheral)
            } else {
                DispatchQueue.main.async { [self] in
                    showConnectionResultModalWithStatus(isSuccess: false)
                }
            }
        }
    }

    @IBAction func onMedia(_ sender: Any) {
        if isConnected {
            performSegue(withIdentifier: "toMedia", sender: nil)
        } else {
            showAgreeModal {
                self.performSegue(withIdentifier: "toMedia", sender: nil)
            }
        }
    }
    
    @IBAction func onPreference(_ sender: Any) {
        performSegue(withIdentifier: "toPreference", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toFirmwareupdate",
           let firmwareUpdateVC = segue.destination as? FirmwareUpdateViewController {
            firmwareUpdateVC.bluetoothManager = self.bluetoothManager
            firmwareUpdateVC.deviceCommandManager = self.deviceCommandManager
        }
        
        if segue.identifier == "toSettings",
           let setttingsVC = segue.destination as? SettingsViewController {
            setttingsVC.bluetoothManager = self.bluetoothManager
            setttingsVC.deviceCommandManager = self.deviceCommandManager
        }
        
        if segue.identifier == "toPreview",
           let previewVC = segue.destination as? PreviewViewController {
            previewVC.bluetoothManager = self.bluetoothManager
            previewVC.deviceCommandManager = self.deviceCommandManager
        }
        
        if segue.identifier == "toDeviceList",
           let deviceListVC = segue.destination as? DeviceListViewController {
            deviceListVC.delegate = self
        }
    }
}

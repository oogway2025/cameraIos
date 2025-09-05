import UIKit

class SetDeviceViewController: UIViewController, DeviceCommandManagerDelegate {
    var isDeviceNew: Bool = true
    
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let centerImageView = UIImageView()
    private let nextButton = AppButton(type: .default)

    private let deviceNameContainer = UIView()
    private let deviceNameLabel = UILabel()
    private let editIconView = UIImageView()
    private var currentDevice: DeviceItem?
    
    var deviceCommandManager: DeviceCommandManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        DeviceManager.shared.loadDevices()
        loadCurrentDevicec()
        setupUI()
        updateUI()
        deviceCommandManager = DeviceCommandManager(bluetoothManager: AppUtility.bluetoothManager!)
        deviceCommandManager?.delegate = self
        AppUtility.bluetoothManager?.commandManager = deviceCommandManager
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

    }

    private func loadCurrentDevicec() {
        currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid ==  AppUtility.bluetoothManager?.connectedPeripheral?.identifier.uuidString})
        
        if !isDeviceNew {
            AppUtility.wifiSSID = currentDevice?.ssid ?? AppUtility.wifiSSID
            AppUtility.lastDeviceUUID = currentDevice?.uuid
        }
        
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(named: "GrayBackground")
        // Title Label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFonts.hB28
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 64),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])

        // Message Label
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = AppFonts.bR18
        messageLabel.textColor = UIColor(named: "Gray200")
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 2
        view.addSubview(messageLabel)

        NSLayoutConstraint.activate([
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 35),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -35)
        ])

        // Static center view
        centerImageView.translatesAutoresizingMaskIntoConstraints = false
        centerImageView.image = UIImage(named: "img_device_prism2")
        centerImageView.contentMode = .scaleAspectFit
        view.addSubview(centerImageView)

        NSLayoutConstraint.activate([
            centerImageView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 64),
            centerImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            centerImageView.widthAnchor.constraint(equalToConstant: 200),
            centerImageView.heightAnchor.constraint(equalToConstant: 200)
        ])

        // Device Name Container
        deviceNameContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deviceNameContainer)

        NSLayoutConstraint.activate([
            deviceNameContainer.topAnchor.constraint(equalTo: centerImageView.bottomAnchor, constant: 0),
            deviceNameContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            deviceNameContainer.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            deviceNameContainer.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])

        // Label
        deviceNameLabel.translatesAutoresizingMaskIntoConstraints = false
        deviceNameLabel.font = AppFonts.hB24
        deviceNameLabel.textColor = .white
        deviceNameLabel.numberOfLines = 0
        deviceNameLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        // Icon
        editIconView.translatesAutoresizingMaskIntoConstraints = false
        editIconView.image = UIImage(named: "ic_common_edit_nor") // replace with actual asset
        editIconView.contentMode = .scaleAspectFit
        NSLayoutConstraint.activate([
            editIconView.widthAnchor.constraint(equalToConstant: 40),
            editIconView.heightAnchor.constraint(equalToConstant: 40)
        ])

        let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(onEditTapped))
        editIconView.addGestureRecognizer(tapGesture1)
        editIconView.isUserInteractionEnabled = true
        
        // StackView to hold label + icon
        let nameStack = UIStackView(arrangedSubviews: [deviceNameLabel, editIconView])
        nameStack.axis = .horizontal
        nameStack.alignment = .top
        nameStack.spacing = 4
        nameStack.translatesAutoresizingMaskIntoConstraints = false

        deviceNameContainer.addSubview(nameStack)

        NSLayoutConstraint.activate([
            nameStack.leadingAnchor.constraint(equalTo: deviceNameContainer.leadingAnchor, constant: 24),
            nameStack.trailingAnchor.constraint(equalTo: deviceNameContainer.trailingAnchor),
            nameStack.topAnchor.constraint(equalTo: deviceNameContainer.topAnchor),
            nameStack.bottomAnchor.constraint(equalTo: deviceNameContainer.bottomAnchor)
        ])
        
        if !isDeviceNew {
            let changePasswordView = UIView()
            changePasswordView.translatesAutoresizingMaskIntoConstraints = false
            changePasswordView.backgroundColor = UIColor(named: "Gray700") // or any background
            changePasswordView.layer.cornerRadius = 30
            changePasswordView.clipsToBounds = true
            view.addSubview(changePasswordView)

            NSLayoutConstraint.activate([
                changePasswordView.topAnchor.constraint(equalTo: deviceNameContainer.bottomAnchor, constant: 32),
                changePasswordView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                changePasswordView.heightAnchor.constraint(equalToConstant: 56)
            ])

            // Icon
            let iconView = UIImageView()
            iconView.translatesAutoresizingMaskIntoConstraints = false
            iconView.image = UIImage(named: "ic_conndev_pwd_nor") // your asset
            iconView.contentMode = .scaleAspectFit
            iconView.widthAnchor.constraint(equalToConstant: 32).isActive = true
            iconView.heightAnchor.constraint(equalToConstant: 32).isActive = true

            // Label
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = "Change Password"
            label.font = AppFonts.bR16
            label.textColor = UIColor(named: "Gray100")
            label.setContentHuggingPriority(.defaultLow, for: .horizontal)

            // Stack
            let hStack = UIStackView(arrangedSubviews: [iconView, label])
            hStack.axis = .horizontal
            hStack.spacing = 4
            hStack.alignment = .center
            hStack.translatesAutoresizingMaskIntoConstraints = false
            changePasswordView.addSubview(hStack)

            NSLayoutConstraint.activate([
                hStack.leadingAnchor.constraint(equalTo: changePasswordView.leadingAnchor, constant: 16),
                hStack.trailingAnchor.constraint(equalTo: changePasswordView.trailingAnchor, constant: -24),
                hStack.topAnchor.constraint(equalTo: changePasswordView.topAnchor),
                hStack.bottomAnchor.constraint(equalTo: changePasswordView.bottomAnchor)
            ])
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(changePasswordTapped))
            changePasswordView.addGestureRecognizer(tapGesture)
            changePasswordView.isUserInteractionEnabled = true
        }
        
        // Retry Button
        nextButton.setTitle("Next", for: .normal)
        nextButton.addTarget(self, action: #selector(onNextTapped), for: .touchUpInside)
        view.addSubview(nextButton)

        NSLayoutConstraint.activate([
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nextButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            nextButton.heightAnchor.constraint(equalToConstant: 64) 
        ])

    }

    private func updateUI() {
        titleLabel.text = "Set your device"
        messageLabel.text = "Set your device name and a new password."
        deviceNameLabel.text = AppUtility.wifiSSID
        AppUtility.applyLineHeight(label: messageLabel, text: messageLabel.text!, lineHeightMultiplier: 1.5)
        AppUtility.applyLineHeight(label: deviceNameLabel, text: deviceNameLabel.text ?? "", lineHeightMultiplier: 1.5)
    }
    
    private func updateCurrentDevice() {
        
//        DeviceManager.shared.updateDevice(currentDevice)
//        
//        deviceCommandManager?.setWiFiInfo(ssid: <#T##String#>, password: <#T##String#>)
    }
    
    private func goToSetPasswordPage() {
        performSegue(withIdentifier: "toSetPassword", sender: nil)
    }
    
    @objc private func goToMainPage() {
        performSegue(withIdentifier: "toMain", sender: nil)
    }
    
    @objc private func changePasswordTapped() {
        performSegue(withIdentifier: "toChangePassword", sender: nil)
    }
    
    @objc private func onNextTapped() {
        if AppUtility.wifiSSID.lowercased().contains("phantom") {
            print("aaaa")
//            AppUtility.wifiSSID = "PHANTOM_CAM_1e4414"
//            if AppUtility.isConnected() {
//                goToMainPage()
//            } else {
//                deviceCommandManager?.setCameraOnOff(value: false)
//                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
//                    self.deviceCommandManager?.setCameraOnOff(value: true)
//                    self.deviceCommandManager?.getWifiInfo()
//    //                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
//    //                    self.deviceCommandManager?.setWifiOnOff(value: true)
//    //                }
//                }
        //    }
        } else {
            if isDeviceNew {
                goToSetPasswordPage()
            } else {
                AppUtility.wifiSSID = currentDevice?.ssid ?? AppUtility.wifiSSID
                goToMainPage()
            }
        }
       
//        if isDeviceNew {
//            goToSetPasswordPage()
//        } else {
//            AppUtility.wifiSSID = currentDevice?.ssid ?? AppUtility.wifiSSID
//            goToMainPage()
//        }
        // goToMainPage()
    }
    
    @objc private func onEditTapped() {
        performSegue(withIdentifier: "toEditDeviceName", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toEditDeviceName",
           let editionVC = segue.destination as? EditDeviceNameViewController {
            editionVC.currentName = AppUtility.wifiSSID
            editionVC.onNameChanged = { [weak self] name in
                print("value \(name)")
                self!.deviceNameLabel.text = name
                AppUtility.wifiSSID = name
            }
        }
    }
    
    func deviceCommandManagerDidReceiveUsername(_ username: String) {}
    
    func deviceCommandManagerDidFailWithError(_ error: any Error) {}
    
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String) {}
    
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            AppUtility.connectToCameraWiFi(ssid: "PHANTOM_CAM_1e4414", password: "sena0000") { [self] success in
                if success == "success" {
                    AppUtility.wifiSSID = "PHANTOM_CAM_1e4414"
                    print("🚀 Ready to communicate with camera!")
                    goToMainPage()
                } else {
                   
                    print("❌ Failed to connect to camera Wi-Fi.")
                }
            }
        }
    }
    
    func deviceCommandManagerDidCameraConfigurationChanged() {}
    
    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String) {}
    
}

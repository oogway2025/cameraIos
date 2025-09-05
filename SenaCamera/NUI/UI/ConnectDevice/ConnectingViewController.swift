import UIKit
import CoreBluetooth

class ConnectingViewController: UIViewController, BluetoothManagerDelegate {
    
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let centerImageView = UIImageView()
    private let rotatingRingView = UIImageView()
    
    private let guideView = UIView()
    private let retryButton = AppButton(type: .gray)
    var isFromHome = false
    var isStopped = false
    
    private var isConnecting = true {
        didSet {
            updateUI()
        }
    }
    
    private let bluetoothManager = BluetoothManager()
    private var discoveredDevices: [SearchDevice] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTopBar()
        setupUI()
        updateUI()
        bluetoothManager.delegate = self
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DeviceManager.shared.loadDevices()
        if isConnecting {
            isStopped = false
            rotatingRingView.startRotating()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                startSearchingDevice()
            }
        }
    }
    
    private func setupTopBar() {
        let topBar = UIView()
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)
        
        let backButton = UIButton()
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
        backButton.addTarget(self, action: #selector(onBackTapped), for: .touchUpInside)
        topBar.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 44),
            
            backButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        print("isHiddedn \(isFromHome)")
        topBar.isHidden = !isFromHome
    }
    
    private func setupUI() {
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
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
        
        // Rotating ring view
        rotatingRingView.translatesAutoresizingMaskIntoConstraints = false
        rotatingRingView.image = UIImage(named: "img_ble_ecllipse_540")
        rotatingRingView.contentMode = .scaleAspectFit
        rotatingRingView.clipsToBounds = false
        view.addSubview(rotatingRingView)
        
        NSLayoutConstraint.activate([
            rotatingRingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            rotatingRingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            rotatingRingView.widthAnchor.constraint(equalToConstant: 220),
            rotatingRingView.heightAnchor.constraint(equalToConstant: 220)
        ])
        
        // Static center view
        centerImageView.translatesAutoresizingMaskIntoConstraints = false
        centerImageView.image = UIImage(named: "img_ble_center")
        centerImageView.contentMode = .scaleAspectFit
        view.addSubview(centerImageView)
        
        NSLayoutConstraint.activate([
            centerImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            centerImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            centerImageView.widthAnchor.constraint(equalToConstant: 72),
            centerImageView.heightAnchor.constraint(equalToConstant: 72)
        ])
        
        // Retry Button
        retryButton.setTitle("Retry", for: .normal)
        retryButton.addTarget(self, action: #selector(onRetryTapped), for: .touchUpInside)
        view.addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            retryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            retryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            retryButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            retryButton.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        // Guide View
        guideView.translatesAutoresizingMaskIntoConstraints = false
        guideView.backgroundColor = UIColor(named: "Gray800")
        guideView.layer.cornerRadius = 20
        view.addSubview(guideView)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onGuideTapped))
        guideView.addGestureRecognizer(tapGesture)
        guideView.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            guideView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            guideView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            guideView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            guideView.heightAnchor.constraint(equalToConstant: 132)
        ])
        
        setupGuideView()
    }
    
    private func setupGuideView() {
        let guideImageView = UIImageView()
        guideImageView.translatesAutoresizingMaskIntoConstraints = false
        guideImageView.image = UIImage(named: "img_connect_guide")
        guideImageView.contentMode = .scaleAspectFit
        guideView.addSubview(guideImageView)
        
        let guideTitleLabel = UILabel()
        guideTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        guideTitleLabel.text = "How to Connect?"
        guideTitleLabel.font = AppFonts.hB16
        guideTitleLabel.textColor = UIColor(named: "Gray200")
        
        let guideDescLabel = UILabel()
        guideDescLabel.translatesAutoresizingMaskIntoConstraints = false
        guideDescLabel.text = "Find out how to connect your device to your phone."
        guideDescLabel.font = AppFonts.bR14
        guideDescLabel.textColor = UIColor(named: "Gray300")
        guideDescLabel.numberOfLines = 2
        
        let textStack = UIStackView(arrangedSubviews: [guideTitleLabel, guideDescLabel])
        textStack.axis = .vertical
        textStack.spacing = 8
        textStack.translatesAutoresizingMaskIntoConstraints = false
        
        guideView.addSubview(textStack)
        
        NSLayoutConstraint.activate([
            guideImageView.leadingAnchor.constraint(equalTo: guideView.leadingAnchor, constant: 16),
            guideImageView.centerYAnchor.constraint(equalTo: guideView.centerYAnchor),
            guideImageView.widthAnchor.constraint(equalToConstant: 84),
            guideImageView.heightAnchor.constraint(equalToConstant: 84),
            
            textStack.leadingAnchor.constraint(equalTo: guideImageView.trailingAnchor, constant: 8),
            textStack.trailingAnchor.constraint(equalTo: guideView.trailingAnchor, constant: -16),
            textStack.centerYAnchor.constraint(equalTo: guideView.centerYAnchor)
        ])
    }
    
    private func updateUI() {
        if isConnecting {
            titleLabel.text = "Connecting"
            messageLabel.text = "Keep your device on."
            rotatingRingView.image = UIImage(named: "img_ble_ecllipse_540")
            centerImageView.isHidden = false
            retryButton.isHidden = true
            guideView.isHidden = false
            rotatingRingView.startRotating()
        } else {
            titleLabel.text = "Failed to Find Device"
            messageLabel.text = "To connect the device, power on the device and press the button below."
            rotatingRingView.image = UIImage(named: "img_searching_failed")
            centerImageView.isHidden = true
            retryButton.isHidden = false
            guideView.isHidden = true
            rotatingRingView.stopRotating()
        }
        
        AppUtility.applyLineHeight(label: messageLabel, text: messageLabel.text!, lineHeightMultiplier: 1.5)
    }
    
    private func startSearchingDevice() {
        discoveredDevices.removeAll()
        bluetoothManager.startScanning()
        
        // Timeout after 10 seconds if no devices are found
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) { [weak self] in
            guard let self = self, self.isConnecting else { return }
            if self.discoveredDevices.isEmpty {
                self.isConnecting = false
                self.bluetoothManager.stopScanning()
            }
        }
    }
    
    private func goToSearchDevicePage() {
        if isStopped {
            return
        }
        
        rotatingRingView.stopRotating()
        bluetoothManager.stopScanning()
        performSegue(withIdentifier: "toSearchingDevice", sender: discoveredDevices)
    }
    
    private func goToForgotPasswordPage() {
        bluetoothManager.stopScanning()
        rotatingRingView.stopRotating()
        performSegue(withIdentifier: "toForgotPassword", sender: nil)
    }
    
    @objc private func onGuideTapped() {
        isStopped = true
        bluetoothManager.stopScanning()
        rotatingRingView.stopRotating()
        performSegue(withIdentifier: "toHowToConnect1", sender: nil)
    }
    
    @objc private func onRetryTapped() {
        isConnecting = true
        startSearchingDevice()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
//        if segue.identifier == "toSearchingDevice",
//           let destination = segue.destination as? SearchingDeviceViewController,
//           let devices = sender as? [SearchDevice] {
//            destination.setDevices(devices)
//        }
    }
    
    // MARK: - BluetoothManagerDelegate
    
    func bluetoothManagerDidUpdateState(_ isPoweredOn: Bool) {
        if !isPoweredOn {
            isConnecting = false
            print("Bluetooth turned off, stopping scan")
        }
    }
    
    func bluetoothManagerDidDiscoverDevice(_ name: String?, uuid: UUID, serial: String) {
        guard let name = name, name.lowercased().contains("phantom") || name.lowercased().contains("prism")  else { return }

        let deviceUUID = uuid.uuidString

        // ✅ Check if the device already exists in saved device list
        if DeviceManager.shared.devices.contains(where: { $0.uuid == deviceUUID /*&& $0.isPasswordConfirmed*/}) {
            print("🔁 Device already exists in saved list, skipping: \(deviceUUID)")
            return
        }

        // ✅ Check if already discovered in current scan
        if discoveredDevices.contains(where: { $0.uuid == deviceUUID}) {
            return
        }

        let device = SearchDevice(
            name: name,
            uuid: deviceUUID,
            image: UIImage(named: "img_device_prism2"),
            serial: serial
        )

        discoveredDevices.append(device)

        // Navigate when at least one new device is found
        if discoveredDevices.count > 0 {
            goToSearchDevicePage()
        }
    }

    
    func bluetoothManagerDidConnect(_ peripheral: CBPeripheral) {
        print("Connected to device: \(peripheral.name ?? "Unknown")")
        // Handle successful connection (e.g., show password modal or navigate)
//        showChekPasswordModal {
//            print("Password entered, proceeding")
//            // Navigate to next screen if needed
//        }
    }
    
    func bluetoothManagerDidFailToConnect(_ peripheral: CBPeripheral, error: Error?) {
        print("Failed to connect: \(error?.localizedDescription ?? "Unknown error")")
        isConnecting = false
    }
    
    func bluetoothManagerDidDisconnect(_ peripheral: CBPeripheral, error: Error?) {
        print("Disconnected: \(error?.localizedDescription ?? "No error")")
        isConnecting = false
    }
    
    func bluetoothManagerDidDiscoverCharacteristics() {
        print("Characteristics discovered")
    }
    
    func bluetoothManagerDidSetUUID(_ serviceUUID: CBUUID) {
        print("Service UUID set: \(serviceUUID.uuidString)")
    }
    
    @objc private func onBackTapped() {
        dismiss(animated: true, completion: nil)
    }
}

extension UIView {
    func startRotating(duration: Double = 2.0) {
        let rotationKey = "rotationAnimation"
        if layer.animation(forKey: rotationKey) != nil { return }
        
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.toValue = NSNumber(value: Double.pi * 2)
        rotation.duration = duration
        rotation.isCumulative = true
        rotation.repeatCount = .infinity
        layer.add(rotation, forKey: rotationKey)
    }
    
    func stopRotating() {
        layer.removeAnimation(forKey: "rotationAnimation")
    }
}

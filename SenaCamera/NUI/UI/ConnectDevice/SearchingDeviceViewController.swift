import UIKit
import CoreBluetooth

struct SearchDevice {
    let name: String
    let uuid: String
    let image: UIImage?
    let serial: String
}

class SearchingDeviceViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, BluetoothManagerDelegate {
    
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    
    private let retryButton = AppButton(type: .default)
    
    private let tableView = UITableView()
    private var devices: [SearchDevice] = []
    private let loadingIndicator = EllipseSpinnerView()
    
    private let bluetoothManager = BluetoothManager()
    private var selectedPeripheral: CBPeripheral?
    private var isCheckingPassword = false
    private var isDeviceNew = true
    
    private var isSearching = true {
        didSet {
            updateUI()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateUI()
        bluetoothManager.delegate = self
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isDeviceNew = true
        
        if isSearching {
            loadingIndicator.isHidden = false
            startSearchingDevice()
        }
        
        if isCheckingPassword {
            showChekPasswordModal {
                self.isDeviceNew = false
                self.updateCurrentDevice()
                self.goToSetDevicePage()
            }
        }
    }
    
    func setDevices(_ devices: [SearchDevice]) {
        self.devices = devices
        tableView.reloadData()
        startSearchingDevice()
    }
    
    private func setupUI() {
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setImage(UIImage(named: "ic_common_close_nor"), for: .normal)
        closeButton.tintColor = UIColor(named: "GrayWhite")
        closeButton.addTarget(self, action: #selector(onCloseTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 0),
            closeButton.widthAnchor.constraint(equalToConstant: 40),
            closeButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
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
        
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingIndicator)
        
        retryButton.setTitle("Retry", for: .normal)
        retryButton.addTarget(self, action: #selector(onRetryTapped), for: .touchUpInside)
        view.addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            retryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            retryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            retryButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            retryButton.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: retryButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: retryButton.centerYAnchor),
            loadingIndicator.widthAnchor.constraint(equalToConstant: 24),
            loadingIndicator.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(DeviceCell.self, forCellReuseIdentifier: "DeviceCell")
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 48),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: retryButton.topAnchor, constant: -24)
        ])
    }
    
    private func updateUI() {
        if isSearching {
            titleLabel.text = "Searching"
            messageLabel.text = "Make sure your device is turned on."
            retryButton.isHidden = true
        } else {
            titleLabel.text = "Select Your Device"
            messageLabel.text = "Keep your device on."
            retryButton.isHidden = false
        }
        
        loadingIndicator.isHidden = !isSearching
        AppUtility.applyLineHeight(label: messageLabel, text: messageLabel.text!, lineHeightMultiplier: 1.5)
    }
    
    private func startSearchingDevice() {
        devices.removeAll()
        tableView.reloadData()
        bluetoothManager.startScanning()
        
        // Timeout after 10 seconds if no devices are found
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) { [weak self] in
            guard let self = self, self.isSearching else { return }
            // if self.devices.isEmpty {
            self.isSearching = false
            self.bluetoothManager.stopScanning()
            // }
        }
    }

    @objc private func onCloseTapped() {
        dismiss(animated: true)
    }
    
    @objc private func onRetryTapped() {
        isSearching = true
        startSearchingDevice()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return devices.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 138
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "DeviceCell", for: indexPath) as? DeviceCell else {
            return UITableViewCell()
        }
        cell.configure(with: devices[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedDevice = devices[indexPath.row]
        // Find the corresponding peripheral
        // Note: You'll need to modify BluetoothManager to provide access to discovered peripherals
        // For now, assume we store peripherals in BluetoothManager
        if let discoveredDevice = bluetoothManager.discoveredDevices.first(where: { $0.peripheral.identifier.uuidString == selectedDevice.uuid }) {
            selectedPeripheral = discoveredDevice.peripheral
            showModalAndConnectDevice()
        }
    }
    
    private func showModalAndConnectDevice() {
        guard let selectedDevice = devices.first(where: { $0.uuid == selectedPeripheral?.identifier.uuidString }) else { return }
        
        showConnectingModal { [weak self] in
            print("Continue tapped for device: \(selectedDevice.name)")
            if let peripheral = self?.selectedPeripheral {
                self?.bluetoothManager.connect(to: peripheral)
            }
        }
    }
    
    private func updateCurrentDevice() {
        guard var currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid == bluetoothManager.connectedPeripheral?.identifier.uuidString}) else {
          return
        }
        
        currentDevice.isPasswordConfirmed = true
        DeviceManager.shared.updateDevice(currentDevice)
    }
    private func goToSetDevicePage() {
        isCheckingPassword = false
        performSegue(withIdentifier: "toSetDevice", sender: nil)
    }
    
    private func goToForgotPasswordPage() {
        performSegue(withIdentifier: "toForgotPassword", sender: nil)
//        let modal = ForgotPasswordViewController()
//        modal.modalPresentationStyle = .overFullScreen
//        modal.modalTransitionStyle = .coverVertical
//        present(modal, animated: true, completion: nil)
    }
    
    private func showChekPasswordModal(onContinue: @escaping () -> Void) {
        let currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid == bluetoothManager.connectedPeripheral?.identifier.uuidString})
        
        let modal = CheckPasswordPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.onForgotPassword = goToForgotPasswordPage
        modal.topTitle = "Password"
        modal.btnString = "Done"
        modal.password = currentDevice?.password ?? ""
        present(modal, animated: true, completion: nil)
    }
    

    private func showConnectingModal(onContinue: @escaping () -> Void) {
        guard let selectedDevice = devices.first(where: { $0.uuid == selectedPeripheral?.identifier.uuidString }) else { return }
        
        let modal = ConnectingPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = selectedDevice.name
        
//        let lastFour = selectedDevice.uuid.suffix(4)
//        modal.contentString = "B/D: ********\(lastFour)"
        modal.contentString = "B/D: \(selectedDevice.serial)"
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
        modal.btnString = isSuccess ? "User Guide" : "Retry"
        present(modal, animated: true, completion: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toSetDevice",
           let destination = segue.destination as? SetDeviceViewController {
            destination.isDeviceNew = isDeviceNew
        }
    }
    
    // MARK: - BluetoothManagerDelegate
    
    func bluetoothManagerDidUpdateState(_ isPoweredOn: Bool) {
        if !isPoweredOn {
            isSearching = false
            bluetoothManager.stopScanning()
        }
    }
    
    func bluetoothManagerDidDiscoverDevice(_ name: String?, uuid: UUID, serial: String) {
        guard let name = name, name.lowercased().contains("phantom") || name.lowercased().contains("prism") else { return }

        let uuidString = uuid.uuidString

        // ✅ Skip if device already saved
        if DeviceManager.shared.devices.contains(where: { $0.uuid == uuidString /*&& $0.isPasswordConfirmed*/}) {
            print("🔁 Skipping already saved device: \(uuidString)")
            return
        }

        // ✅ Skip if already in devices list
        if devices.contains(where: { $0.uuid == uuidString }) {
            return
        }

        let device = SearchDevice(
            name: name,
            uuid: uuidString,
            image: UIImage(named: "img_device_prism2"),
            serial: serial
        )

        devices.append(device)
        tableView.insertRows(at: [IndexPath(row: devices.count - 1, section: 0)], with: .fade)
    }

    
    func bluetoothManagerDidConnect(_ peripheral: CBPeripheral) {
        print("Connected to device: \(peripheral.name ?? "Unknown")")
//        showConnectionResultModal(onContinue: { [weak self] in
//            self?.goToSetDevicePage()
//        }, isSuccess: true)
        AppUtility.bluetoothManager = bluetoothManager
        AppUtility.wifiSSID = peripheral.name ?? "Unknown"
        
        self.goToSetDevicePage()
        
//        let currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid == peripheral.identifier.uuidString})
//        
//        guard let ccDevice = currentDevice else {
//            goToSetDevicePage()
//            return
//        }
//        
//        if !ccDevice.isPasswordConfirmed {
//            isCheckingPassword = true
//            showChekPasswordModal{
//                self.isDeviceNew = false
//                self.updateCurrentDevice()
//                self.goToSetDevicePage()
//            }
//        } else {
//            self.goToSetDevicePage()
//        }
    }
    
    func bluetoothManagerDidFailToConnect(_ peripheral: CBPeripheral, error: Error?) {
        print("Failed to connect: \(error?.localizedDescription ?? "Unknown error")")
        showConnectionResultModal(onContinue: { [weak self] in
            self?.showModalAndConnectDevice()
        }, isSuccess: false)
    }
    
    func bluetoothManagerDidDisconnect(_ peripheral: CBPeripheral, error: Error?) {
        print("Disconnected: \(error?.localizedDescription ?? "No error")")
        isSearching = false
    }
    
    func bluetoothManagerDidDiscoverCharacteristics() {
        print("Characteristics discovered")
    }
    
    func bluetoothManagerDidSetUUID(_ serviceUUID: CBUUID) {
        print("Service UUID set: \(serviceUUID.uuidString)")
    }
}

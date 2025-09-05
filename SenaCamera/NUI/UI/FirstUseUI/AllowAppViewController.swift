import UIKit
import CoreBluetooth

class AllowAppViewController: UIViewController {
    private let topImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private var bottomButton: UIButton!
    
    private let checkContainer = UIView()
    private let checkBox = UIImageView()
    private let checkLabel = UILabel()
    
    private var centralManager: CBCentralManager?
    private var systemAlertClosed = false // Flag to track if system alert's "Close" was clicked
    private var isAllowCheck = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        DeviceManager.shared.loadDevices()
        print("AllowAppViewController \(DeviceManager.shared.devices)")
        // Check Bluetooth state early to avoid UI setup if navigating away
        if AppUtility.hasLaunchedBefore {
            
            initializeCentralManager()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [self] in
                guard let centralManager = self.centralManager else { return }
                if centralManager.state == .poweredOn && isBluetoothPermissionAllowed() {
                    print("Bluetooth on and permission allowed, navigating to Connecting")
                    let lastDevice = DeviceManager.shared.latestConnectedDevice()
                    AppUtility.lastDeviceUUID = lastDevice?.uuid
                    guard let device = lastDevice else {
                        self.goToConnecting()
                        return
                    }
                    
                    if AppUtility.lastDeviceUUID != nil /*&& device.isPasswordConfirmed*/ {
                        self.goToMainPage()
                    } else {
                        self.goToConnecting()
                    }
                    return // Skip UI setup
                } else {
                    setupUI()
                    setupBottomButton()
                    setupCheckView()
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        self.isAllowCheck = true
                        self.checkBluetoothState()
                    }
                }
            }
        } else {
            // Setup UI only if not navigating away
            setupUI()
            setupBottomButton()
            setupCheckView()
            
            bottomButton.setTitle("OK", for: .normal)
            isAllowCheck = true
        }
        
        
//        if AppUtility.hasLaunchedBefore {
//            initializeCentralManager()
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
//                self.checkBluetoothState()
//            }
//        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        print("AllowAppViewController viewWillAppear, centralManager state: \(centralManager?.state.rawValue ?? -1)")
        // Reinitialize centralManager only if it was previously initialized or on subsequent launches
        if centralManager != nil || AppUtility.hasLaunchedBefore {
            initializeCentralManager()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.checkBluetoothState()
            }
        }
    }

    private func initializeCentralManager() {
        centralManager = CBCentralManager(delegate: self, queue: nil, options: [
            CBCentralManagerOptionShowPowerAlertKey: true
        ])
        systemAlertClosed = false // Reset flag when reinitializing
        print("CentralManager initialized, state: \(centralManager?.state.rawValue ?? -1)")
    }

    private func isBluetoothPermissionAllowed() -> Bool {
        if #available(iOS 13.0, *) {
            return CBCentralManager.authorization == .allowedAlways
        } else {
            return CBPeripheralManager.authorizationStatus() == .authorized
        }
    }

    private func setupUI() {
        view.backgroundColor = UIColor(red: 31/255.0, green: 31/255.0, blue: 31/255.0, alpha: 1.0)
        topImageView.translatesAutoresizingMaskIntoConstraints = false
        topImageView.image = UIImage(named: "ic_startup_permission")
        topImageView.contentMode = .scaleAspectFit
        view.addSubview(topImageView)
        
        NSLayoutConstraint.activate([
            topImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            topImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            topImageView.widthAnchor.constraint(equalToConstant: 64),
            topImageView.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Allow App Permissions"
        titleLabel.font = AppFonts.hB28
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: titleLabel, text: titleLabel.text!, lineHeightMultiplier: 1.5)
        titleLabel.textAlignment = .left
        view.addSubview(titleLabel)
                
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topImageView.bottomAnchor, constant: 48),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.widthAnchor.constraint(equalToConstant: 295)
        ])
        
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = "Bluetooth permission is required to connect devices. Depending on the OS requirements, it might request access to location to find nearby devices. We do not obtain or store your actual location data."
        descriptionLabel.font = AppFonts.bR18
        descriptionLabel.textColor = UIColor(named: "Gray300")
        descriptionLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: descriptionLabel, text: descriptionLabel.text!, lineHeightMultiplier: 1.5)
        descriptionLabel.textAlignment = .left
        view.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func setupBottomButton() {
        bottomButton = AppButton(type: .default)
        bottomButton.setTitle("OK", for: .normal)
        bottomButton.addTarget(self, action: #selector(onBottomButtonTapped), for: .touchUpInside)
        
        view.addSubview(bottomButton)
        NSLayoutConstraint.activate([
            bottomButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottomButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            bottomButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func setupCheckView() {
        checkContainer.translatesAutoresizingMaskIntoConstraints = false
        checkContainer.isHidden = true
        view.addSubview(checkContainer)

        checkBox.translatesAutoresizingMaskIntoConstraints = false
        checkBox.image = UIImage(named: "ic_common_info")
        checkBox.contentMode = .scaleAspectFit
        checkContainer.addSubview(checkBox)

        checkLabel.translatesAutoresizingMaskIntoConstraints = false
        checkLabel.text = "You must allow permissions before you can use the app. Please allow in your phone settings."
        checkLabel.font = AppFonts.bR16
        checkLabel.textColor = UIColor(named: "Gray300")
        checkLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: checkLabel, text: checkLabel.text!, lineHeightMultiplier: 1.5)
        checkLabel.textAlignment = .left
        checkContainer.addSubview(checkLabel)

        NSLayoutConstraint.activate([
            checkContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            checkContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            checkContainer.bottomAnchor.constraint(equalTo: bottomButton.topAnchor, constant: -32),
            checkBox.leadingAnchor.constraint(equalTo: checkContainer.leadingAnchor),
            checkBox.topAnchor.constraint(equalTo: checkContainer.topAnchor),
            checkBox.widthAnchor.constraint(equalToConstant: 24),
            checkBox.heightAnchor.constraint(equalToConstant: 24),
            checkLabel.leadingAnchor.constraint(equalTo: checkBox.trailingAnchor, constant: 8),
            checkLabel.trailingAnchor.constraint(equalTo: checkContainer.trailingAnchor, constant: -8),
            checkLabel.topAnchor.constraint(equalTo: checkContainer.topAnchor, constant: 0),
            checkLabel.bottomAnchor.constraint(equalTo: checkContainer.bottomAnchor)
        ])
    }
    
    private func showBluetoothOffAlert() {
        let alert = UIAlertController(
            title: "Turn on Bluetooth in Settings",
            message: "'Sena Camera' uses Bluetooth for new connections.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Close", style: .default) { _ in
            self.systemAlertClosed = true
        })
        present(alert, animated: true)
    }
    
    private func showAlertToOpenSettings() {
        let alert = UIAlertController(
            title: "Permission Required",
            message: "You need to allow required permissions to use this service.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            self.updateCheckViewVisibility()
        })
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            self.openBluetoothSettings()
        })
        present(alert, animated: true)
    }
    
    private func checkBluetoothState() {
        guard let centralManager = centralManager else { return }
        if !isAllowCheck {
            return
        }
        print("Checking Bluetooth state: \(centralManager.state.rawValue)")
        switch centralManager.state {
        case .unauthorized:
            updateButtonForSettings()
            updateCheckViewVisibility()
            showAlertToOpenSettings()
        case .poweredOff:
            updateCheckViewVisibility()
            
            if systemAlertClosed {
                showBluetoothOffAlert()
            }
            // System alert is handled by CBCentralManager otherwise
        case .poweredOn:
            updateCheckViewVisibility()
            if isBluetoothPermissionAllowed() {
                goToConnecting()
            } else {
                showAlertToOpenSettings()
            }
        case .unsupported:
            updateButtonForSettings()
            updateCheckViewVisibility()
            let alert = UIAlertController(
                title: "Bluetooth Unsupported",
                message: "This device does not support Bluetooth.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true)
        default:
            updateCheckViewVisibility()
        }
    }
    
    private func openBluetoothSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func updateButtonForSettings() {
        bottomButton.setTitle("Go to Settings", for: .normal)
    }
    
    private func updateCheckViewVisibility() {
        checkContainer.isHidden = centralManager?.state != .unauthorized
    }
    
    @objc private func onBottomButtonTapped() {
        print("Bottom button tapped, title: \(bottomButton.title(for: .normal) ?? "nil")")
        if centralManager == nil || bottomButton.title(for: .normal) == "OK" {
            // Initialize or reinitialize centralManager to trigger system Bluetooth alert or permission popup
            initializeCentralManager()
            AppUtility.hasLaunchedBefore = true
        } else {
            openBluetoothSettings()
        }
    }
    
    private func goToConnecting() {
        print("Navigating to Connecting screen")
        performSegue(withIdentifier: "toConnecting", sender: nil)
    }
    
    private func goToMainPage() {
        print("Navigating to Main screen")
        performSegue(withIdentifier: "toMain", sender: nil)
    }
}

extension AllowAppViewController: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        print("CentralManager state updated: \(central.state.rawValue)")
        checkBluetoothState()
    }
    
    func presentConnectingViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let connectingVC = storyboard.instantiateViewController(withIdentifier: "ConnectingVC") as? ConnectingViewController else {
            print("❌ Could not find ConnectingViewController")
            return
        }

        let nav = UINavigationController(rootViewController: connectingVC)
        nav.modalPresentationStyle = .fullScreen
        self.present(nav, animated: true, completion: nil)
    }
}

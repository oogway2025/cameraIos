// SettingsViewController.swift
import UIKit
import CoreBluetooth

enum FirmwareUIStatus {
    case versionCompare
    case installing
    case completed
}

class FirmwareUpdateViewController: UIViewController, BluetoothManagerDelegate, DeviceCommandManagerDelegate {
    @IBOutlet weak var titleLabel: UILabel!

    private var mainView: UIView!
    private var versionView: UIView!
    private var installingView: UIView!
    private var percentageLabel: UILabel!
    private var completeView: UIView!
    private var languageSelectView: UIView!
    private var startInfoView: UIView!
    private var installingInfoView: UIView!
    
    private var currentVersionLabel: UILabel!
    private var latestVersionLabel: UILabel!
    private var completeVersionLabel: UILabel!
    private var selectedLanguageLabel: UILabel!
    
    private var updateButton: UIButton!
    
    private var progressView: RoundedProgressView!
    
    private var currentUIStatus: FirmwareUIStatus = .versionCompare
    
    public var firmwareManager: FirmwareManager = AppUtility.firmwareManager
    public var bluetoothManager = BluetoothManager()
    public var deviceCommandManager: DeviceCommandManager?
    
    private var updateNotifyCount = 0
    
    private var timer: Timer?
    
    private var selectedLanguage: String = "English" {
        didSet {
            selectedLanguageLabel?.text = selectedLanguage
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20

        setupMainView()
        setupLanguageSelectView()
        setupStartInfoView()
        setupInstallingInfoView()
        setupUpdateButton()
        checkAndSetVersion()
        
        bluetoothManager.delegate = self
        deviceCommandManager?.delegate = self
        updateNotifyCount = 0;
        // self.deviceCommandManager?.getCameraStatus()
    }

    private func setupMainView() {
        mainView = UIView()
        mainView.translatesAutoresizingMaskIntoConstraints = false
        mainView.backgroundColor = UIColor(named: "Gray850")
        mainView.layer.cornerRadius = 24
        view.addSubview(mainView)

        NSLayoutConstraint.activate([
            mainView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            mainView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainView.heightAnchor.constraint(equalToConstant: 293)
        ])

        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        mainView.addSubview(contentView)

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: mainView.topAnchor, constant: 16),
            contentView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor, constant: 16),
            contentView.trailingAnchor.constraint(equalTo: mainView.trailingAnchor, constant: -16),
            contentView.bottomAnchor.constraint(equalTo: mainView.bottomAnchor, constant: -16)
        ])

        // Device image
        let deviceImageView = UIImageView()
        deviceImageView.translatesAutoresizingMaskIntoConstraints = false
        deviceImageView.contentMode = .scaleAspectFit
        deviceImageView.image = UIImage(named: "img_device_prism2")
        contentView.addSubview(deviceImageView)

        NSLayoutConstraint.activate([
            deviceImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            deviceImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            deviceImageView.widthAnchor.constraint(equalToConstant: 160),
            deviceImageView.heightAnchor.constraint(equalToConstant: 160)
        ])

        // Version view
        versionView = UIView()
        versionView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(versionView)

        NSLayoutConstraint.activate([
            versionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            versionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            versionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            versionView.heightAnchor.constraint(equalToConstant: 69)
        ])

        // Left (Current Version) View
        let leftView = UIView()
        leftView.translatesAutoresizingMaskIntoConstraints = false
        versionView.addSubview(leftView)

        NSLayoutConstraint.activate([
            leftView.leadingAnchor.constraint(equalTo: versionView.leadingAnchor),
            leftView.topAnchor.constraint(equalTo: versionView.topAnchor),
            leftView.bottomAnchor.constraint(equalTo: versionView.bottomAnchor),
            leftView.widthAnchor.constraint(equalTo: versionView.widthAnchor, multiplier: 0.5)
        ])

        
        currentVersionLabel = UILabel()
        currentVersionLabel.text = AppUtility.currentFirmwareVersion
        currentVersionLabel.font = AppFonts.hB24
        currentVersionLabel.textColor = .white
        currentVersionLabel.textAlignment = .center
        currentVersionLabel.translatesAutoresizingMaskIntoConstraints = false

        let currentTitleLabel = UILabel()
        currentTitleLabel.text = "Current Version"
        currentTitleLabel.font = AppFonts.bR14
        currentTitleLabel.textColor = UIColor(named: "Gray300")
        currentTitleLabel.textAlignment = .center
        currentTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        leftView.addSubview(currentVersionLabel)
        leftView.addSubview(currentTitleLabel)

        NSLayoutConstraint.activate([
            currentVersionLabel.centerXAnchor.constraint(equalTo: leftView.centerXAnchor),
            currentVersionLabel.topAnchor.constraint(equalTo: leftView.topAnchor),
            currentVersionLabel.heightAnchor.constraint(equalToConstant: 36),

            currentTitleLabel.centerXAnchor.constraint(equalTo: leftView.centerXAnchor),
            currentTitleLabel.bottomAnchor.constraint(equalTo: leftView.bottomAnchor),
            currentTitleLabel.heightAnchor.constraint(equalToConstant: 21)
        ])

        let dividerView = UIView()
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        dividerView.backgroundColor = .white.withAlphaComponent(0.05)
        versionView.addSubview(dividerView)

        NSLayoutConstraint.activate([
            dividerView.centerXAnchor.constraint(equalTo: versionView.centerXAnchor),
            dividerView.topAnchor.constraint(equalTo: versionView.topAnchor),
            dividerView.bottomAnchor.constraint(equalTo: versionView.bottomAnchor),
            dividerView.widthAnchor.constraint(equalToConstant: 1)
        ])
        
        // Right (Latest Version) View
        let rightView = UIView()
        rightView.translatesAutoresizingMaskIntoConstraints = false
        versionView.addSubview(rightView)

        NSLayoutConstraint.activate([
            rightView.trailingAnchor.constraint(equalTo: versionView.trailingAnchor),
            rightView.topAnchor.constraint(equalTo: versionView.topAnchor),
            rightView.bottomAnchor.constraint(equalTo: versionView.bottomAnchor),
            rightView.widthAnchor.constraint(equalTo: versionView.widthAnchor, multiplier: 0.5)
        ])

        latestVersionLabel = UILabel()
        latestVersionLabel.text = AppUtility.latestFirmwareVersion
        latestVersionLabel.font = AppFonts.hB24
        latestVersionLabel.textAlignment = .center
        latestVersionLabel.textColor = .white
        latestVersionLabel.translatesAutoresizingMaskIntoConstraints = false

        let versionIcon = UIImageView()
        versionIcon.translatesAutoresizingMaskIntoConstraints = false
        versionIcon.image = UIImage(named: "ic_common_firmware_new") // Replace with your actual icon
        versionIcon.contentMode = .scaleAspectFit

        let latestTitleLabel = UILabel()
        latestTitleLabel.text = "Latest Version"
        latestTitleLabel.font = AppFonts.bR14
        latestTitleLabel.textColor = UIColor(named: "Gray300")
        latestTitleLabel.textAlignment = .center
        latestTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        rightView.addSubview(latestVersionLabel)
        rightView.addSubview(versionIcon)
        rightView.addSubview(latestTitleLabel)

        NSLayoutConstraint.activate([
            latestVersionLabel.centerXAnchor.constraint(equalTo: rightView.centerXAnchor),
            latestVersionLabel.topAnchor.constraint(equalTo: rightView.topAnchor),
            latestVersionLabel.heightAnchor.constraint(equalToConstant: 36),

            versionIcon.leadingAnchor.constraint(equalTo: latestVersionLabel.trailingAnchor, constant: 8),
            versionIcon.topAnchor.constraint(equalTo: rightView.topAnchor),
            versionIcon.widthAnchor.constraint(equalToConstant: 16),
            versionIcon.heightAnchor.constraint(equalToConstant: 16),

            latestTitleLabel.centerXAnchor.constraint(equalTo: rightView.centerXAnchor),
            latestTitleLabel.bottomAnchor.constraint(equalTo: rightView.bottomAnchor),
            latestTitleLabel.heightAnchor.constraint(equalToConstant: 21),
        ])
        
    
        // installingView
        installingView = UIView()
        installingView.translatesAutoresizingMaskIntoConstraints = false
        installingView.backgroundColor = .clear
        installingView.isHidden = true
        contentView.addSubview(installingView)

        NSLayoutConstraint.activate([
            installingView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            installingView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            installingView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            installingView.heightAnchor.constraint(equalToConstant: 60)
        ])

        // Centered horizontal container for loading + text
        let loadingContainer = UIView()
        loadingContainer.translatesAutoresizingMaskIntoConstraints = false
        installingView.addSubview(loadingContainer)

        NSLayoutConstraint.activate([
            loadingContainer.centerXAnchor.constraint(equalTo: installingView.centerXAnchor),
            loadingContainer.topAnchor.constraint(equalTo: installingView.topAnchor),
            loadingContainer.heightAnchor.constraint(equalToConstant: 20)
        ])

        let spinner = EllipseSpinnerView()
        spinner.translatesAutoresizingMaskIntoConstraints = false
        loadingContainer.addSubview(spinner)

        percentageLabel = UILabel()
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        percentageLabel.text = "Update...0%"
        percentageLabel.font = AppFonts.bM16
        percentageLabel.textColor = .white
        percentageLabel.textAlignment = .center

        loadingContainer.addSubview(percentageLabel)

        NSLayoutConstraint.activate([
            spinner.leadingAnchor.constraint(equalTo: loadingContainer.leadingAnchor),
            spinner.centerYAnchor.constraint(equalTo: loadingContainer.centerYAnchor),
            spinner.widthAnchor.constraint(equalToConstant: 18),
            spinner.heightAnchor.constraint(equalToConstant: 18),
            loadingContainer.widthAnchor.constraint(equalToConstant: 132),

            percentageLabel.leadingAnchor.constraint(equalTo: spinner.trailingAnchor, constant: 8),
            //percentageLabel.trailingAnchor.constraint(equalTo: loadingContainer.trailingAnchor),
            percentageLabel.centerYAnchor.constraint(equalTo: loadingContainer.centerYAnchor)
        ])

        // Progress bar at bottom
        progressView = RoundedProgressView(progressViewStyle: .default)
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progress = 0
        progressView.progressTintColor = UIColor(named: "PrimaryDefault")
        if let primaryDefault = UIColor(named: "PrimaryDefault") {
            progressView.trackTintColor = primaryDefault.withAlphaComponent(0.2)
        }
        installingView.addSubview(progressView)

        NSLayoutConstraint.activate([
            progressView.leadingAnchor.constraint(equalTo: installingView.leadingAnchor, constant: 8),
            progressView.trailingAnchor.constraint(equalTo: installingView.trailingAnchor, constant: -8),
            progressView.bottomAnchor.constraint(equalTo: installingView.bottomAnchor),
            progressView.heightAnchor.constraint(equalToConstant: 12)
        ])
        
        
        // completeView
        completeView = UIView()
        completeView.translatesAutoresizingMaskIntoConstraints = false
        completeView.backgroundColor = .clear
        completeView.isHidden = true
        contentView.addSubview(completeView)

        NSLayoutConstraint.activate([
            completeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            completeView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            completeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            completeView.heightAnchor.constraint(equalToConstant: 69)
        ])

        let versionContainer = UIView()
        versionContainer.translatesAutoresizingMaskIntoConstraints = false
        completeView.addSubview(versionContainer)

        NSLayoutConstraint.activate([
            versionContainer.centerXAnchor.constraint(equalTo: completeView.centerXAnchor),
            versionContainer.topAnchor.constraint(equalTo: completeView.topAnchor),
            versionContainer.heightAnchor.constraint(equalToConstant: 36)
        ])

        let checkIcon = UIImageView()
        checkIcon.translatesAutoresizingMaskIntoConstraints = false
        checkIcon.image = UIImage(named: "ic_common_firmware_check") // replace with your actual image
        checkIcon.contentMode = .scaleAspectFit

        completeVersionLabel = UILabel()
        completeVersionLabel.translatesAutoresizingMaskIntoConstraints = false
        completeVersionLabel.text = AppUtility.latestFirmwareVersion
        completeVersionLabel.font = AppFonts.hB24
        completeVersionLabel.textColor = .white
        completeVersionLabel.textAlignment = .center

        versionContainer.addSubview(checkIcon)
        versionContainer.addSubview(completeVersionLabel)

        NSLayoutConstraint.activate([
            checkIcon.leadingAnchor.constraint(equalTo: completeVersionLabel.trailingAnchor, constant: 8),
            checkIcon.centerYAnchor.constraint(equalTo: versionContainer.centerYAnchor),
            checkIcon.widthAnchor.constraint(equalToConstant: 16),
            checkIcon.heightAnchor.constraint(equalToConstant: 16),
            completeVersionLabel.centerXAnchor.constraint(equalTo: versionContainer.centerXAnchor),
            completeVersionLabel.centerYAnchor.constraint(equalTo: versionContainer.centerYAnchor)
        ])

        let completeTitleLabel = UILabel()
        completeTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        completeTitleLabel.text = "Latest Version"
        completeTitleLabel.font = AppFonts.bR14
        completeTitleLabel.textColor = UIColor(named: "Gray300")
        completeTitleLabel.textAlignment = .center

        completeView.addSubview(completeTitleLabel)
        completeView.addSubview(completeTitleLabel)

        NSLayoutConstraint.activate([
            completeTitleLabel.topAnchor.constraint(equalTo: versionContainer.bottomAnchor, constant: 12),
            completeTitleLabel.centerXAnchor.constraint(equalTo: completeView.centerXAnchor),
            completeTitleLabel.heightAnchor.constraint(equalToConstant: 21)
        ])
    }


    private func setupLanguageSelectView() {
        // Container view
        languageSelectView = UIView()
        languageSelectView.translatesAutoresizingMaskIntoConstraints = false
        languageSelectView.backgroundColor = UIColor(named: "Gray850")
        languageSelectView.layer.cornerRadius = 16
        view.addSubview(languageSelectView)

        NSLayoutConstraint.activate([
            languageSelectView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            languageSelectView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            languageSelectView.topAnchor.constraint(equalTo: mainView.bottomAnchor, constant: 24),
            languageSelectView.heightAnchor.constraint(equalToConstant: 88)
        ])

        // Left label
        let languageTitleLabel = UILabel()
        languageTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        languageTitleLabel.text = "Language"
        languageTitleLabel.font = AppFonts.bR18
        languageTitleLabel.textColor = .white
        languageSelectView.addSubview(languageTitleLabel)

        NSLayoutConstraint.activate([
            languageTitleLabel.leadingAnchor.constraint(equalTo: languageSelectView.leadingAnchor, constant: 24),
            languageTitleLabel.centerYAnchor.constraint(equalTo: languageSelectView.centerYAnchor)
        ])

        // Right label + dropdown icon
        let languageStack = UIStackView()
        languageStack.translatesAutoresizingMaskIntoConstraints = false
        languageStack.axis = .horizontal
        languageStack.alignment = .center
        languageStack.spacing = 6

        selectedLanguageLabel = UILabel()
        selectedLanguageLabel.text = selectedLanguage
        selectedLanguageLabel.font = AppFonts.bM16
        selectedLanguageLabel.textColor = UIColor(named: "Gray200")

        let dropdownIcon = UIImageView()
        dropdownIcon.image = UIImage(named: "ic_common_arrow_right_nor")
        dropdownIcon.contentMode = .scaleAspectFit
        dropdownIcon.tintColor = .white
        dropdownIcon.translatesAutoresizingMaskIntoConstraints = false
        dropdownIcon.widthAnchor.constraint(equalToConstant: 24).isActive = true
        dropdownIcon.heightAnchor.constraint(equalToConstant: 24).isActive = true

        languageStack.addArrangedSubview(selectedLanguageLabel)
        languageStack.addArrangedSubview(dropdownIcon)
        languageSelectView.addSubview(languageStack)

        NSLayoutConstraint.activate([
            languageStack.trailingAnchor.constraint(equalTo: languageSelectView.trailingAnchor, constant: -16),
            languageStack.centerYAnchor.constraint(equalTo: languageSelectView.centerYAnchor)
        ])

        // Optional tap
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onLanguageSelectTapped))
        languageSelectView.addGestureRecognizer(tapGesture)
    }

    private func setupStartInfoView() {
        startInfoView = UIView()
        startInfoView.translatesAutoresizingMaskIntoConstraints = false
        startInfoView.backgroundColor = .clear
        view.addSubview(startInfoView)

        NSLayoutConstraint.activate([
            startInfoView.topAnchor.constraint(equalTo: languageSelectView.bottomAnchor, constant: 24),
            startInfoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            startInfoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        startInfoView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: startInfoView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: startInfoView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: startInfoView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: startInfoView.trailingAnchor)
        ])

        // First sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_set_info_translate",
            text: "Select your device language."
        ))

        // Second sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_set_info_battery",
            text: "Charge the battery to at least 50% to proceed with the firmware update."
        ))
    }

    private func setupInstallingInfoView() {
        installingInfoView = UIView()
        installingInfoView.translatesAutoresizingMaskIntoConstraints = false
        installingInfoView.backgroundColor = .clear
        view.addSubview(installingInfoView)

        NSLayoutConstraint.activate([
            installingInfoView.topAnchor.constraint(equalTo: mainView.bottomAnchor, constant: 24),
            installingInfoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            installingInfoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        installingInfoView.addSubview(stackView)
        installingInfoView.isHidden = true

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: installingInfoView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: installingInfoView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: installingInfoView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: installingInfoView.trailingAnchor)
        ])

        // First sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_set_info_power",
            text: "Do not turn off your device during the update."
        ))

        // Second sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_set_info_phone",
            text: "Do not close the app, and keep your device nearby."
        ))
    }
    
    private func makeInfoRow(iconName: String, text: String) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.alignment = .top
        container.spacing = 8
        container.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView()
        iconView.image = UIImage(named: iconName)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24)
        ])

        let label = UILabel()
        label.text = text
        label.textColor = UIColor(named: "Gray300")
        label.font = AppFonts.bR16
        AppUtility.applyLineHeight(label: label, text: text, lineHeightMultiplier: 1.5)
        label.textAlignment = .left
        label.numberOfLines = 0

        container.addArrangedSubview(iconView)
        container.addArrangedSubview(label)

        return container
    }
    
    private func setupUpdateButton() {
        updateButton = UIButton(type: .system)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setTitle("Update", for: .normal)
        updateButton.titleLabel?.font = AppFonts.hB18
        updateButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        updateButton.backgroundColor = UIColor(named: "PrimaryDefault")
        updateButton.layer.cornerRadius = 16
        updateButton.addTarget(self, action: #selector(onUpdateTapped), for: .touchUpInside)

        view.addSubview(updateButton)

        NSLayoutConstraint.activate([
            updateButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            updateButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            updateButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -48),
            updateButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func updateUI() {
        switch currentUIStatus {
        case .versionCompare:
            versionView.isHidden = false
            languageSelectView.isHidden = false
            startInfoView.isHidden = false
            installingView.isHidden = true
            installingInfoView.isHidden = true
            completeView.isHidden = true

            updateButton.setTitle("Update", for: .normal)
            updateButton.isHidden = false

        case .installing:
            versionView.isHidden = true
            languageSelectView.isHidden = true
            startInfoView.isHidden = true
            completeView.isHidden = true

            installingView.isHidden = false
            installingInfoView.isHidden = false

            updateButton.isHidden = true

        case .completed:
            versionView.isHidden = true
            languageSelectView.isHidden = true
            startInfoView.isHidden = true
            installingView.isHidden = true
            installingInfoView.isHidden = true

            completeView.isHidden = false
            updateButton.isHidden = false
            updateButton.setTitle("OK", for: .normal)
        }
    }

    private func showFirmwareFailedModal(onContinue: @escaping () -> Void, onCancel: @escaping () -> Void) {
        let modal = CommonOnBtnPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Update Failed"
        modal.contentString = "Unable to install the firmware. Please fully charge the battery and try again."
        modal.btnOkString = "Continue"
        present(modal, animated: true, completion: nil)
    }
    
    private func showLowBatteryModal(onContinue: @escaping () -> Void) {
        let modal = LowBatteryPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Low Battery"
        modal.contentString = "Charge the battery at least to 50% to proceed with the firmware update."
        modal.btnOkString = "Ok"
        present(modal, animated: true, completion: nil)
    }
    
    private func checkAndSetVersion() {
        let curVersion  = AppUtility.currentFirmwareVersion
        let latestVersion = AppUtility.latestFirmwareVersion
        
        if (curVersion == latestVersion) {
            self.completeVersionLabel.text = latestVersion
            self.currentUIStatus = .completed
        } else {
            self.currentVersionLabel.text = curVersion
            self.latestVersionLabel.text = latestVersion
            self.currentUIStatus = .versionCompare
        }
        
        self.updateUI()
    }

    private func checkBatteryPercentage() -> Bool {
        var ret = false
        
        if SDKBridgeWrapper.isSDKInitialized() {
            let batteryLevel = SDKBridgeWrapper.getBatteryLevel()
            if (batteryLevel >= 50) {
                ret = true
            }
        }
        
        return ret;
    }
    
    private func getFirmwareFilePaths(firmwareFilePaths: [String]) -> [String]? {
        if firmwareFilePaths.count != 2 {
            print("Expected 2 firmware files, found: \(firmwareFilePaths.count)")
            return nil
        }
        
        
        if !FileManager.default.fileExists(atPath: firmwareFilePaths[0]) || !FileManager.default.fileExists(atPath: firmwareFilePaths[1]) {
            print("Files do not exist: \(firmwareFilePaths)")
            return nil
        }
        
        print("Selected firmware files: \(firmwareFilePaths)")
        return firmwareFilePaths
    }
    
    private func uploadFirmwareFiles(filePaths: [String]) {
        DispatchQueue.global().async {
            guard !filePaths.isEmpty else {
                print("❌ No firmware files provided")
                return
            }
            
            let brnPath = filePaths[0]
            
            let fileManager = FileManager.default
            guard fileManager.fileExists(atPath: brnPath) else {
                print("❌ SPHOST.BRN not found: \(brnPath)")
                return
            }
            guard let attributes = try? fileManager.attributesOfItem(atPath: brnPath),
                  let fileSize = attributes[.size] as? UInt64, fileSize > 0 else {
                print("❌ Invalid SPHOST.BRN: \(brnPath)")
                return
            }
            
            let imgPath = filePaths[1]
            print("Uploading PRISM_2.img: \(imgPath) to /PRISM_2.img")
            if SDKBridgeWrapper.uploadFile(imgPath, remoteFilePath: "/PRISM_2.img") {
                print("Uploading PRISM_2.BRN: \(brnPath) to /PRISM_2.BRN")
                SDKBridgeWrapper.updateFW(brnPath)
                print("✅ Successfully uploaded PRISM_2.img")
            } else {
                print("❌ Failed to upload PRISM_M.img")
            }
        }
    }
    
    private func downloadAndSplitFirmware() {
        if (firmwareManager == nil) {
            return
        }

        DispatchQueue.main.async { [self] in
            if let englishPackage = firmwareManager.firmwarePackages.first {
                self.firmwareManager.downloadFirmware(from: englishPackage, progress: { progress in
                        print("Download progress: \(Int(progress * 100))%")
                }, completion: { result in
                    switch result {
                    case .success(let localURL):
                        print("Firmware downloaded to: \(localURL)")
                        
                        self.firmwareManager.splitFirmware(at: localURL) { [self] splitResult in
                            switch splitResult {
                            case .success(let splitResult):
                                // self.firmwareFilePaths = splitResult.filePaths
                                let files = splitResult.filePaths.map { URL(fileURLWithPath: $0).lastPathComponent }.joined(separator: ", ")
                                print("Split files: \(files)")
                                let filePaths = getFirmwareFilePaths(firmwareFilePaths: splitResult.filePaths)
                                
                                guard let filePathsT = filePaths else {
                                    print("Split filePaths is nil")
                                    return
                                }
                                
                                uploadFirmwareFiles(filePaths: filePathsT)
                                
                            case .failure(let error):
                                print("Split failed: \(error)")
                            }
                        }
                    case .failure(let error):
                        print("Firmware download failed: \(error)")
                    }
                })
            } else {
                print("No English firmware found")
            }
        }
    }

    @objc private func onUpdateTapped() {
        switch currentUIStatus {
        case .versionCompare:
            let isOver50 = checkBatteryPercentage()
            if isOver50 {
                currentUIStatus = .installing
                AppUtility.isUpdatingFirmware = true
                updateUI()

                var progress: Float = 0.0
                percentageLabel.text = "Update...0%"
                progressView.setProgress(0, animated: false)

                // Store timer for external invalidation
                let timer = Timer.scheduledTimer(withTimeInterval: 2.4, repeats: true) { [weak self] timer in
                    guard let self = self else {
                        timer.invalidate()
                        return
                    }
                    progress += 0.01
                    self.progressView.setProgress(progress, animated: true)
                    let percent = Int(progress * 100)
                    self.percentageLabel.text = "Update...\(percent)%"

                    // Check for timeout (200s) without completion
                    if progress >= 1.0 && self.updateNotifyCount < 3 {
                        timer.invalidate()
                        DispatchQueue.main.async { [weak self] in
                            self?.showFirmwareFailedModal(
                                onContinue: {
                                    self?.currentUIStatus = .versionCompare
                                    self?.updateUI()
                                    self?.updateNotifyCount = 0
                                },
                                onCancel: {
                                    self?.currentUIStatus = .versionCompare
                                    self?.updateUI()
                                    self?.updateNotifyCount = 0
                                }
                            )
                        }
                    }
                }

                // Store timer in a property to allow invalidation
                self.timer = timer
                downloadAndSplitFirmware()
            } else {
                showLowBatteryModal {
                    self.currentUIStatus = .versionCompare
                    self.updateUI()
                }
            }
        case .completed:
            navigationController?.popViewController(animated: true)
        default:
            break
        }
    }
    
    func deviceCommandManagerDidReceiveUsername(_ username: String) {
        
    }
    
    func deviceCommandManagerDidFailWithError(_ error: any Error) {
        
    }
    
    func bluetoothManagerDidUpdateState(_ isPoweredOn: Bool) {}
    
    func bluetoothManagerDidDiscoverDevice(_ name: String?, uuid: UUID, serial: String) {}
    
    func bluetoothManagerDidConnect(_ peripheral: CBPeripheral) {}
    
    func bluetoothManagerDidFailToConnect(_ peripheral: CBPeripheral, error: (any Error)?) {}
    
    func bluetoothManagerDidDisconnect(_ peripheral: CBPeripheral, error: (any Error)?) {}
    
    func bluetoothManagerDidDiscoverCharacteristics() {}
    
    func bluetoothManagerDidSetUUID(_ serviceUUID: CBUUID) {}
    
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String) {
        print("changed password and id in firmware")
    }
    
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool) {
        print("call did wifi on \(AppUtility.isUpdatingFirmware)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            AppUtility.connectToCameraWiFi(ssid: AppUtility.wifiSSID, password: AppUtility.wifiPassword) { [self] success in
                if success == "success" {
                    print("🚀 Ready to communicate with camera!")
                    // Start sending commands, streaming, etc.
                } else {
                    print("❌ Failed to connect to camera Wi-Fi.")
                    // Retry or notify user
                }
            }
        }
        
    }
    
    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String) {}

    func deviceCommandManagerDidCameraConfigurationChanged() {
        if AppUtility.isUpdatingFirmware {
            updateNotifyCount += 1
            
            print("Update notify count: \(updateNotifyCount)")
//            if (updateNotifyCount == 2) {
//                self.deviceCommandManager?.getCameraStatus()
//            }
            if (updateNotifyCount == 3) {
                print("update finished")
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.timer?.invalidate()
                    self.progressView.setProgress(1.0, animated: true)
                    self.percentageLabel.text = "Update...100%"
                    self.currentUIStatus = .completed
                    self.updateUI()
                    updateNotifyCount = 0;
                    AppUtility.isUpdatingFirmware = false
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        // self.deviceCommandManager?.getWifiInfo()
                        // self.deviceCommandManager?.setWifiOnOff(value: true)
                        var itemDevice = DeviceManager.shared.latestConnectedDevice()
                        print("wifi info \(AppUtility.wifiSSID), \(AppUtility.wifiPassword)")
                        AppUtility.wifiSSID = itemDevice?.deviceName ?? AppUtility.wifiSSID
                        AppUtility.wifiPassword = "sena0000"
                        itemDevice?.ssid = AppUtility.wifiSSID
                        DeviceManager.shared.updateDevice(itemDevice!)
                       // self.deviceCommandManager?.setWifiOnOff(value: true)
                        SDKBridgeWrapper.destorySDK()
                    }
                    //self.deviceCommandManager?.setWifiOnOff(value: true)
//                    AppUtility.connectToCameraWiFi(ssid: AppUtility.wifiSSID, password: AppUtility.wifiPassword) { [self] success in
//                        if success {a
//                            print("🚀 Ready to communicate with camera!")
//                            // Start sending commands, streaming, etc.
//                        } else {
//                            print("❌ Failed to connect to camera Wi-Fi.")
//                            // Retry or notify user
//                        }
//                    }
                }
            }
        }
    }
    
    @objc private func onLanguageSelectTapped() {
        print("Language select tapped")
        self.performSegue(withIdentifier: "toLanguageSetting", sender: nil)
        // Present picker or language selection view
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toLanguageSetting",
           let languageVC = segue.destination as? SelectionViewController {
            languageVC.selectedOption = selectedLanguage
            languageVC.titleText = "Language"
            languageVC.options = ["English", "Deutsch", "Français", "Italiano", "Español", "日本語", "简体中文", "繁體中文", "한국어"]
            languageVC.onOptionSelected = { [weak self] newLanguage, index in
                self?.selectedLanguage = newLanguage
            }
        }
    }
    
    func checkFirmwareVersion() -> Bool {
        // Dummy check – replace with actual logic
        return true // or false based on your condition
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

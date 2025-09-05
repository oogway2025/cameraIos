import UIKit

class ChangePasswordViewController: UIViewController, DeviceCommandManagerDelegate {
    // MARK: - UI Elements
    
    // --- Top header ---
    private let headerContainer = UIView()
    private let backIconView = UIImageView()
    private let headerLabel = UILabel()
    
    // --- Scrollable middle content ---
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let contentStack = UIStackView()
    
    // New Password part
    private let newPasswordTitleLabel = UILabel()
    private let newPasswordInput = PasswordTextField()
    private let newPasswordRulesStack = UIStackView()
    private let ruleView1 = RuleView(ruleText: "Between 8 and 12 characters")
    private lazy var ruleView2 = RuleView(ruleText: "", attributedText: styledRuleLabelAttributedText())
    
    // Confirm Password part
    private let confirmPasswordTitleLabel = UILabel()
    private let confirmPasswordInput = PasswordTextField()
    private let confirmRuleView = RuleView(ruleText: "Passwords match")
    
    // --- Bottom fixed button container ---
    private let buttonContainer = UIView()
    private let buttonMaskView = UIView()
    private let okButton = AppButton(type: .default)
    
    // MARK: - State
    
    private var newPassword: String = ""
    
    private var scrollViewBottomConstraint: NSLayoutConstraint?
    
    private var loadingBarView: LoadingBarView!
    
    var deviceCommandManager: DeviceCommandManager?
    
    var isDoingOnHere = false
    // MARK: - Life Cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "GrayBackground")
        DeviceManager.shared.loadDevices()
        setupHeader()
        setupScrollView()
        setupNewPasswordPart()
        setupConfirmPasswordPart()
        setupButtonContainer()
        setupConstraints()
        setupActions()
        setupLoadingBar()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChange(notification:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        
        deviceCommandManager = DeviceCommandManager(bluetoothManager: AppUtility.bluetoothManager!)
        deviceCommandManager?.delegate = self
        AppUtility.bluetoothManager?.commandManager = deviceCommandManager
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        isDoingOnHere = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isDoingOnHere = false
    }
    
    // MARK: - Setup
    
    private func setupHeader() {
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerContainer)
        
        backIconView.translatesAutoresizingMaskIntoConstraints = false
        backIconView.image = UIImage(named: "ic_common_back_nor")
        backIconView.isUserInteractionEnabled = true
        headerContainer.addSubview(backIconView)
        backIconView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onBackTapped)))
        
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Change Password"
        headerLabel.font = AppFonts.hB20
        headerLabel.textColor = .white
        headerLabel.textAlignment = .center
        headerContainer.addSubview(headerLabel)
    }
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        contentStack.axis = .vertical
        contentStack.spacing = 48
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(contentStack)
    }
    
    private func setupNewPasswordPart() {
        // Title
        newPasswordTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        newPasswordTitleLabel.text = "New Password"
        newPasswordTitleLabel.font = AppFonts.bR14
        newPasswordTitleLabel.textColor = UIColor(named: "Gray200")
        
        // Input
        newPasswordInput.translatesAutoresizingMaskIntoConstraints = false
        
        // Rules stack
        newPasswordRulesStack.axis = .vertical
        newPasswordRulesStack.spacing = 0
        newPasswordRulesStack.translatesAutoresizingMaskIntoConstraints = false
        newPasswordRulesStack.addArrangedSubview(ruleView1)
        newPasswordRulesStack.addArrangedSubview(ruleView2)
        
        let newPasswordTitleLabelWithMargins = wrappedWithMargins(newPasswordTitleLabel, top: 0, bottom: 0, left: 8)
        let newPasswordInputWithMargins = wrappedWithMargins(newPasswordInput, top: 8, bottom: 16, left: 0)
        
        // Assemble new password stack
        let newPassStack = UIStackView(arrangedSubviews: [newPasswordTitleLabelWithMargins, newPasswordInputWithMargins, newPasswordRulesStack])
        newPassStack.axis = .vertical
        newPassStack.spacing = 0
        newPassStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentStack.addArrangedSubview(newPassStack)
    }
    
    private func setupConfirmPasswordPart() {
        // Title
        confirmPasswordTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        confirmPasswordTitleLabel.text = "Confirm Password"
        confirmPasswordTitleLabel.font = AppFonts.bR14
        confirmPasswordTitleLabel.textColor = UIColor(named: "Gray200")
        
        // Input
        confirmPasswordInput.translatesAutoresizingMaskIntoConstraints = false
        
        // Rule view
        confirmRuleView.translatesAutoresizingMaskIntoConstraints = false
        
        let confirmPasswordTitleLabelWithMargins = wrappedWithMargins(confirmPasswordTitleLabel, top: 0, bottom: 0, left: 8)
        
        let confirmPasswordInputWithMargins = wrappedWithMargins(confirmPasswordInput, top: 8, bottom: 16, left: 0)
        
        // Assemble confirm password stack
        let confirmPassStack = UIStackView(arrangedSubviews: [confirmPasswordTitleLabelWithMargins, confirmPasswordInputWithMargins, confirmRuleView])
        confirmPassStack.axis = .vertical
        confirmPassStack.spacing = 0
        confirmPassStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentStack.addArrangedSubview(confirmPassStack)
    }
    
    private func wrappedWithMargins(_ view: UIView, top: CGFloat, bottom: CGFloat, left: CGFloat) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.layoutMargins = UIEdgeInsets(top: top, left: left, bottom: bottom, right: 0)
        container.addSubview(view)
        
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.layoutMarginsGuide.topAnchor),
            view.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: container.layoutMarginsGuide.bottomAnchor),
        ])
        
        return container
    }
    
    private func setupButtonContainer() {
        buttonContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonContainer)
        
        buttonMaskView.translatesAutoresizingMaskIntoConstraints = false
        buttonMaskView.backgroundColor = .clear
        buttonContainer.addSubview(buttonMaskView)

        // Add gradient layer
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 48)
        
        let bgColor = UIColor(named: "GrayBackground") ?? UIColor.black
        gradient.colors = [
            bgColor.withAlphaComponent(0.0).cgColor,
            bgColor.withAlphaComponent(1.0).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        
        buttonMaskView.layer.addSublayer(gradient)
        
        okButton.setTitle("Ok", for: .normal)
        okButton.isEnabled = false
        okButton.translatesAutoresizingMaskIntoConstraints = false
        buttonContainer.addSubview(okButton)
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
    
    private func setupConstraints() {
        scrollViewBottomConstraint = scrollView.bottomAnchor.constraint(equalTo: okButton.topAnchor, constant: -16)
        scrollViewBottomConstraint?.isActive = true
        
        NSLayoutConstraint.activate([
            // Header
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 44),
            
            backIconView.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 16),
            backIconView.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            backIconView.widthAnchor.constraint(equalToConstant: 40),
            backIconView.heightAnchor.constraint(equalToConstant: 40),
            
            headerLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            headerLabel.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 24),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            // ContentView inside scrollView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Content stack inside contentView
            contentStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 0),
            contentStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: 0),
            
            // Password input fixed height (optional)
            newPasswordInput.heightAnchor.constraint(equalToConstant: 72),
            confirmPasswordInput.heightAnchor.constraint(equalToConstant: 72),
            
            // Button Container
            buttonContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            buttonContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            buttonContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            buttonContainer.heightAnchor.constraint(equalToConstant: 176),
            
            buttonMaskView.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor),
            buttonMaskView.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor),
            buttonMaskView.topAnchor.constraint(equalTo: buttonContainer.topAnchor),
            buttonMaskView.heightAnchor.constraint(equalToConstant: 48),
            
            okButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor, constant: -48),
            okButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor, constant: 16),
            okButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor, constant: -16),
            okButton.heightAnchor.constraint(equalToConstant: 64),
        ])
    }
    
    private func setupActions() {
        newPasswordInput.onTextChanged = { [weak self] text in
            self?.validateNewPassword(text)
        }
        confirmPasswordInput.onTextChanged = { [weak self] text in
            self?.validateConfirmPassword(text)
        }
        okButton.addTarget(self, action: #selector(onOkTapped), for: .touchUpInside)
    }
    
    // MARK: - Validation
    
    private func validateNewPassword(_ text: String) {
        // Rule 1: length 8-12
        ruleView1.state = text.isEmpty ? .off : (text.count >= 8 && text.count <= 12) ? .on : .fail
        // Rule 2: no "[" or "]"
        ruleView2.state = text.isEmpty ? .off : (text.contains("[") || text.contains("]")) ? .fail : .on
        
        newPassword = text
        updateOkButtonState()
    }
    
    private func validateConfirmPassword(_ text: String) {
        confirmRuleView.state = text.isEmpty ? .off : (text == newPassword) ? .on : .fail
        updateOkButtonState()
    }
    
    private func updateOkButtonState() {
        let allRulesPassed = ruleView1.state == .on && ruleView2.state == .on
        let confirmPassed = confirmRuleView.state == .on
        
        okButton.isEnabled = allRulesPassed && confirmPassed
    }
    
    private func updateCurrentDevice() {
        guard var currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid == AppUtility.bluetoothManager?.connectedPeripheral?.identifier.uuidString}) else {
          return
        }
        
        currentDevice.ssid = AppUtility.wifiSSID
        currentDevice.password = newPassword
        DeviceManager.shared.updateDevice(currentDevice)
    }
    @objc private func goToMainPage() {
        performSegue(withIdentifier: "toMain", sender: nil)
    }
    
    // MARK: - Actions
    
    @objc private func onBackTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func onOkTapped() {
        loadingBarView.show()
        // Handle the confirmed password submission
        print("Password successfully changed to: \(newPassword)")
        // Add your logic here (e.g., call API, dismiss, etc)
        deviceCommandManager?.setWifiOnOff(value: false)
    }
    
    // MARK: - Keyboard handling
    
    @objc private func keyboardWillChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else { return }

        let bottomInset = 48.0
        let keyboardHeight = view.frame.height - keyboardFrame.origin.y
        let offset = max(keyboardHeight - bottomInset, 0) + 16

        UIView.animate(withDuration: duration) {
            // Move button container up/down
            self.buttonContainer.transform = CGAffineTransform(translationX: 0, y: -offset)
            
            // Adjust scrollView bottom constraint constant dynamically
            self.scrollViewBottomConstraint?.constant = -offset - 16
            self.view.layoutIfNeeded()
        }
    }

    
    // MARK: - Helpers
    
    private func styledRuleLabelAttributedText() -> NSAttributedString {
        let fullText = "You can use any characters except: [ ,  ]"
        let attributed = NSMutableAttributedString()
        
        for char in fullText {
            if char == "[" || char == "]" {
                let backgroundView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
                backgroundView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
                backgroundView.layer.cornerRadius = 4
                backgroundView.clipsToBounds = true
                
                let label = UILabel(frame: backgroundView.bounds)
                label.text = String(char)
                label.textAlignment = .center
                label.font = AppFonts.dR12
                label.textColor = .white
                backgroundView.addSubview(label)
                
                UIGraphicsBeginImageContextWithOptions(backgroundView.bounds.size, false, 0)
                backgroundView.layer.render(in: UIGraphicsGetCurrentContext()!)
                let image = UIGraphicsGetImageFromCurrentImageContext()
                UIGraphicsEndImageContext()
                
                let attachment = NSTextAttachment()
                attachment.image = image
                attachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 16)
                attributed.append(NSAttributedString(attachment: attachment))
            } else {
                let attr = NSAttributedString(string: String(char), attributes: [
                    .font: AppFonts.dR14,
                    .foregroundColor: UIColor.white
                ])
                attributed.append(attr)
            }
        }
        
        return attributed
    }
    
    func deviceCommandManagerDidReceiveUsername(_ username: String) {}
    
    func deviceCommandManagerDidFailWithError(_ error: any Error) {}
    
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String) {}
    
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool) {}
    
    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool) {
        if !isDoingOnHere {
            loadingBarView.hide()
            return
        }
        
        updateCurrentDevice()
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) { [self] in
            let ssid = AppUtility.wifiSSID
            deviceCommandManager?.setWiFiInfo(ssid: ssid, password: newPassword)
            print("Called setWiFiInfo with SSID: \(ssid), Password: \(newPassword)")
            loadingBarView.hide()
            goToMainPage()
        }
    }
    
    func deviceCommandManagerDidCameraConfigurationChanged() {}
    
    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String) {}
}

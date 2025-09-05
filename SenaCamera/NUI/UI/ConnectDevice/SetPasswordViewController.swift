import UIKit
import CoreBluetooth

enum Step {
    case newPassword
    case confirmPassword
}

class SetPasswordViewController: UIViewController, DeviceCommandManagerDelegate {
    private let titleLabel = UILabel()
    private let passwordInput = PasswordTextField()
    
    private let rulesStackView = UIStackView()
    private let ruleView1 = RuleView(ruleText: "Between 8 and 12 characters")
    private lazy var ruleView2 = RuleView(
        ruleText: "",
        attributedText: styledRuleLabelAttributedText()
    )
    private let confirmRuleView = RuleView(ruleText: "Passwords match")

    private let buttonContainer = UIView()
    private let nextButton = AppButton(type: .default)
    private let backButton = AppButton(type: .gray)
    private let okButton = AppButton(type: .default)
    
    private var isPasswordVisible = false
    private var step: Step = .newPassword
    private var newPassword: String = ""
    
    private var loadingBarView: LoadingBarView!
    
    var deviceCommandManager: DeviceCommandManager?
    var isDoingOnHere = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLoadingBar()
        updateUI()

        passwordInput.onTextChanged = { [weak self] text in
            self?.passwordTextChanged(text)
        }

        deviceCommandManager = DeviceCommandManager(bluetoothManager: AppUtility.bluetoothManager!)
        deviceCommandManager?.delegate = self
        AppUtility.bluetoothManager?.commandManager = deviceCommandManager
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChange(notification:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        isDoingOnHere = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isDoingOnHere = false
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(named: "GrayBackground")

        // Title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFonts.hB28
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        view.addSubview(titleLabel)

        view.addSubview(passwordInput)

        // Rules Stack
        rulesStackView.axis = .vertical
        rulesStackView.spacing = 8
        rulesStackView.translatesAutoresizingMaskIntoConstraints = false
        rulesStackView.addArrangedSubview(ruleView1)
        rulesStackView.addArrangedSubview(ruleView2)
        view.addSubview(rulesStackView)

        // Buttons Container
        buttonContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonContainer)

        nextButton.setTitle("Next", for: .normal)
        nextButton.addTarget(self, action: #selector(onNextTapped), for: .touchUpInside)
        nextButton.isEnabled = false
        buttonContainer.addSubview(nextButton)

        backButton.setTitle("Back", for: .normal)
        backButton.addTarget(self, action: #selector(onBackTapped), for: .touchUpInside)
        backButton.isHidden = true
        buttonContainer.addSubview(backButton)

        okButton.setTitle("Ok", for: .normal)
        okButton.addTarget(self, action: #selector(onOkTapped), for: .touchUpInside)
        okButton.isEnabled = false
        okButton.isHidden = true
        buttonContainer.addSubview(okButton)

        setupConstraints()
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 64),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            passwordInput.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 36),
            passwordInput.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            passwordInput.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            rulesStackView.topAnchor.constraint(equalTo: passwordInput.bottomAnchor, constant: 16),
            rulesStackView.leadingAnchor.constraint(equalTo: passwordInput.leadingAnchor),
            rulesStackView.trailingAnchor.constraint(equalTo: passwordInput.trailingAnchor),

            buttonContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            buttonContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            buttonContainer.heightAnchor.constraint(equalToConstant: 64),
            buttonContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),

            nextButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor),
            nextButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),
            nextButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor),
            nextButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor),

            backButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor),
            backButton.widthAnchor.constraint(equalTo: buttonContainer.widthAnchor, multiplier: 0.48),
            backButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor),
            backButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),

            okButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor),
            okButton.widthAnchor.constraint(equalTo: buttonContainer.widthAnchor, multiplier: 0.48),
            okButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor),
            okButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),
        ])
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
    
    private func updateUI() {
        switch step {
        case .newPassword:
            titleLabel.text = "New Password"
            
            rulesStackView.isHidden = false
            ruleView1.isHidden = false
            ruleView2.isHidden = false
            confirmRuleView.isHidden = true

            nextButton.isHidden = false
            nextButton.isEnabled = false

            backButton.isHidden = true
            okButton.isHidden = true

            passwordInput.textField.text = ""
        case .confirmPassword:
            titleLabel.text = "Confirm Password"

            rulesStackView.isHidden = false
            ruleView1.isHidden = true
            ruleView2.isHidden = true

            if !rulesStackView.arrangedSubviews.contains(confirmRuleView) {
                rulesStackView.addArrangedSubview(confirmRuleView)
            }
            confirmRuleView.isHidden = false
            confirmRuleView.state = .off

            nextButton.isHidden = true
            backButton.isHidden = false
            okButton.isHidden = false
            okButton.isEnabled = false

            passwordInput.textField.text = ""
        }
    }


    func styledRuleLabelAttributedText() -> NSAttributedString {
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

    @objc private func passwordTextChanged(_ text: String) {
        if step == .newPassword {
            // Rule 1
            ruleView1.state = text.isEmpty ? .off :
                (text.count >= 8 && text.count <= 12) ? .on : .fail
            // Rule 2
            ruleView2.state = text.isEmpty ? .off :
                (text.contains("[") || text.contains("]")) ? .fail : .on

            let allRulesPassed = ruleView1.state == .on && ruleView2.state == .on
            nextButton.isEnabled = allRulesPassed
        } else {
            // Confirm rule
            confirmRuleView.state = text.isEmpty ? .off :
                (text == newPassword) ? .on : .fail
            okButton.isEnabled = confirmRuleView.state == .on
        }
    }

    @objc private func onNextTapped() {
        newPassword = passwordInput.textField.text ?? ""
        step = .confirmPassword
        updateUI()
    }

    @objc private func onBackTapped() {
        step = .newPassword
        updateUI()
    }

    @objc private func onOkTapped() {
        // Finalize password setup
 
        loadingBarView.show()
        print("Password confirmed: \(newPassword)")
        deviceCommandManager?.setWifiOnOff(value: false)
    }

    @objc private func keyboardWillChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else { return }

        let bottomInset = view.safeAreaInsets.bottom
        let keyboardHeight = view.frame.height - keyboardFrame.origin.y
        let offset = keyboardHeight - bottomInset + 16

        UIView.animate(withDuration: duration) {
            self.buttonContainer.transform = CGAffineTransform(translationX: 0, y: -offset)
        }
    }
    
    private func goToMainPage() {
        performSegue(withIdentifier: "toMain", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toMain",
           let navController = segue.destination as? UINavigationController,
           let homeVC = navController.viewControllers.first as? HomeViewController {
            homeVC.isDeviceNew = true
        }
    }
    
    func deviceCommandManagerDidReceiveUsername(_ username: String) {
        
    }
    
    func deviceCommandManagerDidFailWithError(_ error: any Error) {
        
    }
    
    func deviceCommandManagerDidReceiveWiFiInfo(ssid: String, password: String) {
        print("setting wifi info \(ssid) \(password) in set paassword")
        
    }
    
    func deviceCommandManagerDidReceiveWiFiStatus(_ isOn: Bool) {
        print("setting success \(isOn)")
    }
    
    func deviceCommandManagerDidReceiveCameraStatus(_ isOn: Bool) {
        
    }
    
    func deviceCommandManagerDidReceiveWifiOnOffStatus(_ isOn: Bool) {
        if !isDoingOnHere {
            loadingBarView.hide()
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) { [self] in
            let ssid = AppUtility.wifiSSID
            deviceCommandManager?.setWiFiInfo(ssid: ssid, password: newPassword)
            print("Called setWiFiInfo with SSID: \(ssid), Password: \(newPassword)")
            loadingBarView.hide()
            goToMainPage()
            
        }
    }
    
    func deviceCommandManagerDidCameraConfigurationChanged() {
        
    }
    
    func deviceCommandManagerDidReceiveFirmwareVersionStatus(_ version: String) {
        
    }
}


enum RuleState {
    case off
    case on
    case fail
}

class RuleView: UIView {
    private let iconImageView = UIImageView()
    private let textLabel = UILabel()

    var state: RuleState = .off {
        didSet { updateAppearance() }
    }

    var ruleText: String {
        get { textLabel.text ?? "" }
        set { textLabel.text = newValue }
    }

    init(ruleText: String, attributedText: NSAttributedString? = nil) {
        super.init(frame: .zero)
        setupUI()
        if let attributed = attributedText {
            textLabel.attributedText = attributed
        } else {
            self.ruleText = ruleText
        }
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.widthAnchor.constraint(equalToConstant: 24).isActive = true
        iconImageView.heightAnchor.constraint(equalToConstant: 24).isActive = true

        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.font = AppFonts.dR14
        textLabel.textColor = UIColor(named: "GrayWhite") ?? .lightGray
        textLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconImageView, textLabel])
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func updateAppearance() {
        switch state {
        case .off:
            iconImageView.image = UIImage(named: "ic_common_pwcheck_off")
            textLabel.textColor = UIColor(named: "GrayWhite")
        case .on:
            iconImageView.image = UIImage(named: "ic_common_pwcheck_on")
            textLabel.textColor = UIColor(named: "GrayWhite")
        case .fail:
            iconImageView.image = UIImage(named: "ic_common_pwcheck_fail")
            textLabel.textColor = UIColor(named: "PointRed") ?? .red
        }
    }
}



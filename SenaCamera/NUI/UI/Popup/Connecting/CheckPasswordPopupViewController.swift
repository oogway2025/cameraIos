class CheckPasswordPopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var onForgotPassword: (() -> Void)?
    var topTitle: String = ""
    var btnString: String = ""
    var password: String = ""

    private let passwordField = PasswordTextField()
    
    private let doneButton = AppButton(type: .white)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        passwordField.onTextChanged = { [weak self] text in
            self?.passwordTextChanged(text)
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChange(notification:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    private func setupUI() {
        view.backgroundColor = UIColor(named: "AlphaBlack70")

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)

        
        // Top bar (72pt)
        let topBar = UIView()
        topBar.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(topBar)

        let backButton = UIButton(type: .system)
        backButton.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
        backButton.tintColor = UIColor(named: "GrayWhite")
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(onCloseTapped), for: .touchUpInside)
        topBar.addSubview(backButton)

        let titleLabel = UILabel()
        titleLabel.text = topTitle
        titleLabel.font = AppFonts.hB20
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(titleLabel)

        // Forgot password label
        let forgotLabel = UILabel()
        forgotLabel.text = "Forgot Password?"
        forgotLabel.textColor = UIColor(named: "Gray200")
        forgotLabel.font = AppFonts.bR16
        // AppUtility.applyLineHeight(label: forgotLabel, text: forgotLabel.text!, lineHeightMultiplier: 1.5)
        forgotLabel.textAlignment = .left
        forgotLabel.translatesAutoresizingMaskIntoConstraints = false
        forgotLabel.isUserInteractionEnabled = true

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onForgotTapped))
        forgotLabel.addGestureRecognizer(tapGesture)
        view.addSubview(forgotLabel)

        // Underline view
        let underlineView = UIView()
        underlineView.backgroundColor = UIColor(named: "Gray300")
        underlineView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(underlineView)
        
        // Retry Button
        doneButton.setTitle(btnString, for: .normal)
        doneButton.addTarget(self, action: #selector(onRetryTapped), for: .touchUpInside)
        doneButton.isEnabled = false
        
        container.addSubview(passwordField)
        container.addSubview(forgotLabel)
        container.addSubview(doneButton)

        // Constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 400),

            // Top bar
            topBar.topAnchor.constraint(equalTo: container.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            topBar.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            topBar.heightAnchor.constraint(equalToConstant: 72),

            // Back button
            backButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor),
            backButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),

            // Title label
            titleLabel.centerXAnchor.constraint(equalTo: topBar.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),

            // Password field
            passwordField.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 32),
            passwordField.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            passwordField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            forgotLabel.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 16),
            forgotLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),

            underlineView.topAnchor.constraint(equalTo: forgotLabel.bottomAnchor, constant: 0),
            underlineView.leadingAnchor.constraint(equalTo: forgotLabel.leadingAnchor),
            underlineView.trailingAnchor.constraint(equalTo: forgotLabel.trailingAnchor),
            underlineView.heightAnchor.constraint(equalToConstant: 1),

            // Done button
            doneButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            doneButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            doneButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 64),
        ])
    }
    
    @objc private func passwordTextChanged(_ text: String) {
        doneButton.isEnabled = !text.isEmpty && password == text
    }
    
    @objc private func onRetryTapped() {
        dismiss(animated: true) {
            self.onContinue?()
        }
    }

    @objc private func onCloseTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func onForgotTapped() {
        dismiss(animated: true) {
            self.onForgotPassword?()
        }
    }
    
    @objc private func keyboardWillChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else { return }

        let bottomInset = view.safeAreaInsets.bottom
        let keyboardHeight = view.frame.height - keyboardFrame.origin.y
        let offset = keyboardHeight - bottomInset + 16

        UIView.animate(withDuration: duration) {
            self.view.transform = CGAffineTransform(translationX: 0, y: -offset)
        }
    }
}

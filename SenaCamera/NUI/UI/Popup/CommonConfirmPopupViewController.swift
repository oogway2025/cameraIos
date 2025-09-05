class CommonConfirmPopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var onCancel: (() -> Void)?
    var topTitle: String = ""
    var contentString: String = ""
    var btnCancelString: String = "Cancel"
    var btnOkString: String = "Ok"

    override func viewDidLoad() {
        super.viewDidLoad()

        // Dimmed background
        view.backgroundColor = UIColor(named: "AlphaBlack70")

        // Container view (bottom sheet style)
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)

        // Title
        let titleLabel = UILabel()
        titleLabel.text = topTitle
        titleLabel.font = AppFonts.bB16
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)

        // Message
        let messageLabel = UILabel()
        messageLabel.text = contentString
        messageLabel.font = AppFonts.bM16
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.textColor = UIColor(named: "GrayWhite")
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: messageLabel, text: contentString, lineHeightMultiplier: 1.5)
        container.addSubview(messageLabel)

        // Buttons
        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle(btnCancelString, for: .normal)
        cancelButton.titleLabel?.font = AppFonts.bB16
        cancelButton.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        cancelButton.backgroundColor = UIColor(named: "Gray700")
        cancelButton.layer.cornerRadius = 12
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.addTarget(self, action: #selector(dismissModal), for: .touchUpInside)

        let continueButton = UIButton(type: .system)
        continueButton.setTitle(btnOkString, for: .normal)
        continueButton.titleLabel?.font = AppFonts.bB16
        continueButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        continueButton.backgroundColor = UIColor(named: "GrayWhite")
        continueButton.layer.cornerRadius = 12
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(onContinueTapped), for: .touchUpInside)

        container.addSubview(cancelButton)
        container.addSubview(continueButton)

        // Layout constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 268),

            // Title
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 40),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            // Message
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 60),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -60),

            // Cancel Button
            cancelButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            cancelButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            cancelButton.heightAnchor.constraint(equalToConstant: 56),

            // Continue Button
            continueButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            continueButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            continueButton.heightAnchor.constraint(equalToConstant: 56),

            // Equal width between buttons
            cancelButton.trailingAnchor.constraint(equalTo: continueButton.leadingAnchor, constant: -8),
            cancelButton.widthAnchor.constraint(equalTo: continueButton.widthAnchor),
        ])
    }

    @objc private func dismissModal() {
        dismiss(animated: true) {
            self.onCancel?()
        }
    }

    @objc private func onContinueTapped() {
        dismiss(animated: true) {
            self.onContinue?()
        }
    }
}

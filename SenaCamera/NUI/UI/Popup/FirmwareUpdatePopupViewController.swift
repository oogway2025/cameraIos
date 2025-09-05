class FirmwareUpdatePopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var onCancel: (() -> Void)?
    var topTitle: String = ""
    var contentString: String = ""
    var btnOkString: String = "Ok"

    private let closeIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "ic_common_close_nor")?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
        imageView.tintColor = UIColor(named: "GrayWhite")
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        let image = UIImage(named: "img_new_firmware")
        imageView.image = image
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        // imageView.backgroundColor = .white.withAlphaComponent(0.1) // Set background color to white as
        imageView.clipsToBounds = true
        return imageView
    }()
    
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
        titleLabel.font = AppFonts.hB20
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)

        container.addSubview(closeIcon)
        
        // Message
        let messageLabel = UILabel()
        messageLabel.text = contentString
        messageLabel.font = AppFonts.bR18
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.textColor = UIColor(named: "Gray200")
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: messageLabel, text: contentString, lineHeightMultiplier: 1.5)
        container.addSubview(messageLabel)

        
        container.addSubview(iconImageView)
        
        let continueButton = AppButton(type: .default)
        continueButton.setTitle(btnOkString, for: .normal)
        continueButton.addTarget(self, action: #selector(onContinueTapped), for: .touchUpInside)

        container.addSubview(continueButton)

        // Layout constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 520),

            // Title
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 64),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            // Close icon
            closeIcon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -4),
            closeIcon.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            closeIcon.heightAnchor.constraint(equalToConstant: 40),
            closeIcon.widthAnchor.constraint(equalToConstant: 40),
            
            // Message
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 32),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -32),

            iconImageView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
            iconImageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            iconImageView.heightAnchor.constraint(equalToConstant: 180),
            
            // Continue Button
            continueButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            continueButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            continueButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            continueButton.heightAnchor.constraint(equalToConstant: 64),

        ])
        
        setupActions()
    }

    private func setupActions() {
        let closeTap = UITapGestureRecognizer(target: self, action: #selector(dismissModal))
        closeIcon.addGestureRecognizer(closeTap)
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

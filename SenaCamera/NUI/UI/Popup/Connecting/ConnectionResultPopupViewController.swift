class ConnectionResultPopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var topTitle: String = ""
    var contentString: String = ""
    var btnString: String = ""
    var isSuccess: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(named: "AlphaBlack70")

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)

        // Close Icon
        let closeIcon = UIImageView()
        closeIcon.translatesAutoresizingMaskIntoConstraints = false
        closeIcon.image = UIImage(named: "ic_common_close_nor")
        closeIcon.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onCloseTapped))
        closeIcon.addGestureRecognizer(tapGesture)
        container.addSubview(closeIcon)

        // Title
        let titleLabel = UILabel()
        titleLabel.text = topTitle
        titleLabel.font = AppFonts.hB24
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: titleLabel, text: topTitle, lineHeightMultiplier: 1.5)
        container.addSubview(titleLabel)

        // Message
        let messageLabel = UILabel()
        messageLabel.text = contentString
        messageLabel.font = AppFonts.bR16
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.textColor = UIColor(named: "Gray100")
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: messageLabel, text: contentString, lineHeightMultiplier: 1.5)
        container.addSubview(messageLabel)

        // Image
        let loadingImageView = UIImageView()
        loadingImageView.translatesAutoresizingMaskIntoConstraints = false
        loadingImageView.image = UIImage(named: isSuccess ? "img_connect_success" : "img_connect_fail") // replace as needed
        loadingImageView.contentMode = .scaleAspectFit
        container.addSubview(loadingImageView)

        // Retry Button
        let retryButton = AppButton(type: .white)
        retryButton.setTitle(btnString, for: .normal)
        retryButton.addTarget(self, action: #selector(onRetryTapped), for: .touchUpInside)
        container.addSubview(retryButton)

        // Constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 502),

            // Close icon
            closeIcon.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            closeIcon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            closeIcon.widthAnchor.constraint(equalToConstant: 40),
            closeIcon.heightAnchor.constraint(equalToConstant: 40),

            // Title
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 64),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            // Message
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 32),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -32),

            // Image
            loadingImageView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
            loadingImageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            loadingImageView.widthAnchor.constraint(equalToConstant: 180),
            loadingImageView.heightAnchor.constraint(equalToConstant: 180),

            // Retry Button
            retryButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            retryButton.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            retryButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            retryButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            retryButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    @objc private func onRetryTapped() {
        dismiss(animated: true) {
            self.onContinue?()
        }
    }

    @objc private func onCloseTapped() {
        dismiss(animated: true, completion: nil)
    }
}

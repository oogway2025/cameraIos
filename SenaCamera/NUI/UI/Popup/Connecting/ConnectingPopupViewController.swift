class ConnectingPopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var topTitle: String = ""
    var contentString: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(named: "AlphaBlack70")

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)

        let titleLabel = UILabel()
        titleLabel.text = topTitle
        titleLabel.font = AppFonts.hB24
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: titleLabel, text: topTitle, lineHeightMultiplier: 1.5)
        container.addSubview(titleLabel)

        let messageLabel = UILabel()
        messageLabel.text = contentString
        messageLabel.font = AppFonts.bR16
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.textColor = UIColor(named: "Gray100")
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        AppUtility.applyLineHeight(label: messageLabel, text: contentString, lineHeightMultiplier: 1.5)
        container.addSubview(messageLabel)

        let loadingImageView = UIImageView()
        loadingImageView.translatesAutoresizingMaskIntoConstraints = false
        loadingImageView.image = UIImage(named: "img_device_prism2") // replace with actual image name
        loadingImageView.contentMode = .scaleAspectFit
        container.addSubview(loadingImageView)

        let loadingContainer = UIView()
        loadingContainer.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(loadingContainer)

        let spinner = EllipseSpinnerView()
        spinner.translatesAutoresizingMaskIntoConstraints = false
        loadingContainer.addSubview(spinner)

        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 452),

            // Title
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 64),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            // Message
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),

            // Loading image
            loadingImageView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 8),
            loadingImageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            loadingImageView.widthAnchor.constraint(equalToConstant: 180),
            loadingImageView.heightAnchor.constraint(equalToConstant: 180),

            // Loading container
            loadingContainer.heightAnchor.constraint(equalToConstant: 64),
            loadingContainer.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            loadingContainer.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            loadingContainer.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),

            // Spinner inside loading container
            spinner.centerXAnchor.constraint(equalTo: loadingContainer.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: loadingContainer.centerYAnchor),
            spinner.widthAnchor.constraint(equalToConstant: 24),
            spinner.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.onContinueTapped()
        }
    }

    @objc private func onContinueTapped() {
        dismiss(animated: true) {
            self.onContinue?()
        }
    }
}

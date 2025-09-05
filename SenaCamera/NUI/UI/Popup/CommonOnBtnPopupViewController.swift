class CommonOnBtnPopupViewController: UIViewController {
    var onContinue: (() -> Void)?
    var topTitle: String = ""
    var contentString: String = ""
    var btnOkString: String = ""
    
    private var containerHeightConstraint: NSLayoutConstraint?
    
    private let closeIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "ic_common_close_nor")?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
        imageView.tintColor = UIColor(named: "GrayWhite")
        imageView.isUserInteractionEnabled = true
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

        let continueButton = UIButton(type: .system)
        continueButton.setTitle(btnOkString, for: .normal)
        continueButton.titleLabel?.font = AppFonts.hB18
        continueButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        continueButton.backgroundColor = UIColor(named: "GrayWhite")
        continueButton.layer.cornerRadius = 16
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(onContinueTapped), for: .touchUpInside)

        container.addSubview(continueButton)

        containerHeightConstraint = container.heightAnchor.constraint(equalToConstant: 313)
        containerHeightConstraint?.isActive = true
        
        // Layout constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // Title
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 72),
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

            // Continue Button
            continueButton.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            continueButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            continueButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -48),
            continueButton.heightAnchor.constraint(equalToConstant: 64),

        ])
        
        setupActions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        adjustContainerHeight(for: contentString)
    }
    
    private func adjustContainerHeight(for text: String) {
        let font = AppFonts.bR18

        let width = view.bounds.width - 64 // 32 left + 32 right
        let height = text.boundingRect(
            with: CGSize(width: width, height: CGFloat.infinity),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font],
            context: nil
        ).height

        let lineHeight = font.lineHeight
        let numberOfLines = Int(ceil(height / lineHeight))

        let baseHeight: CGFloat = 313
        let extraHeight: CGFloat = CGFloat(max(0, numberOfLines - 1)) * 27 // 340 - 313 = 27
        let finalHeight = baseHeight + extraHeight

        print("Final height \(finalHeight)")
        containerHeightConstraint?.constant = finalHeight
    }
    
    private func setupActions() {
        let closeTap = UITapGestureRecognizer(target: self, action: #selector(dismissModal))
        closeIcon.addGestureRecognizer(closeTap)
    }
    
    @objc private func dismissModal() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func onContinueTapped() {
        dismiss(animated: true) {
            self.onContinue?()
        }
    }
}

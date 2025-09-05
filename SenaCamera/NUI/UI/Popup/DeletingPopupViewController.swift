class DeletingPopupViewController: UIViewController {
    var onDelete: (() -> Void)?
    var topTitle: String = ""
    var btnCancelString: String = "Cancel"
    var btnOkString: String = "Delete"
    private var topTitleLabel: UILabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        // Dimmed background
        view.backgroundColor = UIColor(named: "AlphaBlack50")

        // Container view
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)

        // Status label
        let titleLabel = UILabel()
        titleLabel.text = topTitle
        titleLabel.font = AppFonts.bM16
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)
  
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
        continueButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)

        container.addSubview(cancelButton)
        container.addSubview(continueButton)
        // Constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.heightAnchor.constraint(equalToConstant: 204),

            // Status label
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 40),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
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
        dismiss(animated: true, completion: nil)
    }

    @objc private func deleteTapped() {
        self.dismiss(animated: true) {
            self.onDelete?()
        }
    }

}

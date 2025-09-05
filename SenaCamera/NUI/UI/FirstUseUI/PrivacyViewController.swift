import UIKit

class PrivacyViewController: UIViewController {
    private let topImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private var bottomButton: UIButton!
    
    private let checkContainer = UIView()
    private let checkBox = UIButton(type: .custom)
    private let checkLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupBottomButton()
        setupCheckView()
    }

    private func setupUI() {
        view.backgroundColor = UIColor(red: 31/255.0, green: 31/255.0, blue: 31/255.0, alpha: 1.0)
        topImageView.translatesAutoresizingMaskIntoConstraints = false
        topImageView.image = UIImage(named: "ic_startup_privacy") // Replace with your image asset name
        topImageView.contentMode = .scaleAspectFit
        view.addSubview(topImageView)
        
        NSLayoutConstraint.activate([
            topImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            topImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            topImageView.widthAnchor.constraint(equalToConstant: 64),
            topImageView.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        // Title Label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "We respect your privacy" // Replace as needed
        titleLabel.font = AppFonts.hB28
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: titleLabel, text: titleLabel.text!, lineHeightMultiplier: 1.5)
        titleLabel.textAlignment = .left
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topImageView.bottomAnchor, constant: 48),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.widthAnchor.constraint(equalToConstant: 295)
        ])
        
        // Description Label
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = "We respect your privacy and personal information. If you agree with our Terms of Use and Privacy Policy, check the box and tap the \"I Agree\" button below." // Replace as needed
        descriptionLabel.font = AppFonts.bR18
        descriptionLabel.textColor = UIColor(named: "Gray300")
        descriptionLabel.numberOfLines = 0 // unlimited
        AppUtility.applyLineHeight(label: descriptionLabel, text: descriptionLabel.text!, lineHeightMultiplier: 1.5)
        descriptionLabel.textAlignment = .left
        view.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func setupBottomButton() {
        bottomButton = AppButton(type: .default)
        bottomButton.setTitle("I Agree", for: .normal)
        bottomButton.addTarget(self, action: #selector(onBottomButtonTapped), for: .touchUpInside)
        bottomButton.isEnabled = false
        
        view.addSubview(bottomButton)

        NSLayoutConstraint.activate([
            bottomButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottomButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            bottomButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func setupCheckView() {
        checkContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(checkContainer)

        // Checkbox setup
        checkBox.translatesAutoresizingMaskIntoConstraints = false
        checkBox.setImage(UIImage(named: "ic_common_checkbox_off_32"), for: .normal)
        checkBox.setImage(UIImage(named: "ic_common_checkbox_on_32"), for: .selected)
        checkBox.addTarget(self, action: #selector(toggleCheckbox), for: .touchUpInside)
        checkContainer.addSubview(checkBox)

        // Label setup
        checkLabel.translatesAutoresizingMaskIntoConstraints = false
        checkLabel.text = "I agree to the Terms of Use and Privacy Policy"
        checkLabel.font = AppFonts.bR16
        checkLabel.textColor = UIColor(named: "GrayWhite")
        checkLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: checkLabel, text: checkLabel.text!, lineHeightMultiplier: 1.5)
        checkLabel.textAlignment = .left
        checkContainer.addSubview(checkLabel)

        // Constraints
        NSLayoutConstraint.activate([
            checkContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            checkContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            checkContainer.bottomAnchor.constraint(equalTo: bottomButton.topAnchor, constant: -32),

            checkBox.leadingAnchor.constraint(equalTo: checkContainer.leadingAnchor),
            checkBox.topAnchor.constraint(equalTo: checkContainer.topAnchor),
            checkBox.widthAnchor.constraint(equalToConstant: 32),
            checkBox.heightAnchor.constraint(equalToConstant: 32),

            checkLabel.leadingAnchor.constraint(equalTo: checkBox.trailingAnchor, constant: 12),
            checkLabel.trailingAnchor.constraint(equalTo: checkContainer.trailingAnchor, constant: -8),
            checkLabel.topAnchor.constraint(equalTo: checkContainer.topAnchor,constant: 1),
            checkLabel.bottomAnchor.constraint(equalTo: checkContainer.bottomAnchor)
        ])
    }
    
    @objc private func toggleCheckbox() {
        checkBox.isSelected.toggle()
        let isChecked = checkBox.isSelected
        bottomButton.isEnabled = isChecked
    }
    
    @objc private func onBottomButtonTapped() {
        goToPrivacyPage()
    }
    
    private func goToPrivacyPage() {
        AppUtility.hasAcceptedTerms = true
        performSegue(withIdentifier: "toAllowApp", sender: nil)
    }
}

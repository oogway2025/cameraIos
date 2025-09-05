import UIKit

class ForgotPasswordViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    
    private let okButton = AppButton(type: .default)
    
    var ssid: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "GrayBackground")
        setupTopBar()
        setupBottomButton()
        setupScrollView()
        addGuideItems()
        setupButtonMask()
    }
    
    // MARK: - Top Bar
    
    private func setupTopBar() {
        let topBar = UIView()
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)
        
        let backButton = UIButton()
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
        backButton.addTarget(self, action: #selector(onBackTapped), for: .touchUpInside)
        topBar.addSubview(backButton)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Forgot Password"
        titleLabel.textColor = .white
        titleLabel.font = AppFonts.hB20
        titleLabel.textAlignment = .center
        topBar.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 44),
            
            backButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerXAnchor.constraint(equalTo: topBar.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: topBar.centerYAnchor)
        ])
    }
    
    // MARK: - ScrollView & Guide Items
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentStackView.axis = .vertical
        contentStackView.spacing = 72
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44 + 24),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            scrollView.bottomAnchor.constraint(equalTo: okButton.topAnchor, constant: -16),
            
            contentStackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -64),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func addGuideItems() {
        let itemView1 = createGuideItem(
            title: "Password Check",
            firstMessage: "Control Menu -> Settings -> Wi-Fi",
            secondMessage: "Wi-Fi menu to check the password",
            imageName: "img_forgotpw_guide_1"
        )
        contentStackView.addArrangedSubview(itemView1)
        
        let itemView2 = createGuideItem(
            title: "Factory Reset",
            firstMessage: "Control Menu ->  Settings -> Factory Reset",
            secondMessage: "All setttings will be reset to default values",
            imageName: "img_forgotpw_guide_2"
        )
        contentStackView.addArrangedSubview(itemView2)
    }
    
    private func createGuideItem(title: String, firstMessage: String, secondMessage: String, imageName: String) -> UIView {
        // Outer container with horizontal padding
        let outerContainer = UIView()
        outerContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Inner vertical stack to hold all content with padding
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 0
        container.translatesAutoresizingMaskIntoConstraints = false
        outerContainer.addSubview(container)
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: outerContainer.leadingAnchor, constant: 32),
            container.trailingAnchor.constraint(equalTo: outerContainer.trailingAnchor, constant: -32),
            container.topAnchor.constraint(equalTo: outerContainer.topAnchor),
            container.bottomAnchor.constraint(equalTo: outerContainer.bottomAnchor)
        ])
        
        // Title row (indicator + label)
        let titleRow = UIStackView()
        titleRow.axis = .horizontal
        titleRow.spacing = 20
        titleRow.alignment = .center
        
        let indicator = UIView()
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.backgroundColor = UIColor(named: "Gray300")
        indicator.clipsToBounds = true
        indicator.widthAnchor.constraint(equalToConstant: 4).isActive = true
        indicator.heightAnchor.constraint(equalToConstant: 16).isActive = true
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = AppFonts.hB22
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        
        titleRow.addArrangedSubview(indicator)
        titleRow.addArrangedSubview(titleLabel)
        
        container.addArrangedSubview(titleRow)
        
        // Spacer: 24px after titleRow
        let titleToMessageSpacer = UIView()
        titleToMessageSpacer.translatesAutoresizingMaskIntoConstraints = false
        titleToMessageSpacer.heightAnchor.constraint(equalToConstant: 24).isActive = true
        container.addArrangedSubview(titleToMessageSpacer)
        
        // Sub-messages stack
        let messageStack = UIStackView()
        messageStack.axis = .vertical
        messageStack.spacing = 8
        messageStack.translatesAutoresizingMaskIntoConstraints = false
        
        let firstMessageLabel = UILabel()
        firstMessageLabel.text = firstMessage
        firstMessageLabel.font = AppFonts.bR16
        firstMessageLabel.textColor = UIColor(named: "Gray200")
        firstMessageLabel.numberOfLines = 2
        AppUtility.applyLineHeight(label: firstMessageLabel, text: firstMessage, lineHeightMultiplier: 1.5)
        firstMessageLabel.textAlignment = .left
        
        let secondMessageLabel = UILabel()
        secondMessageLabel.text = secondMessage
        secondMessageLabel.font = AppFonts.bR16
        secondMessageLabel.textColor = UIColor(named: "Gray200")
        secondMessageLabel.numberOfLines = 0
        AppUtility.applyLineHeight(label: secondMessageLabel, text: secondMessage, lineHeightMultiplier: 1.5)
        secondMessageLabel.textAlignment = .left
        
        messageStack.addArrangedSubview(firstMessageLabel)
        messageStack.addArrangedSubview(secondMessageLabel)
        
        container.addArrangedSubview(messageStack)
        
        // Spacer: 32px before image
        let messageToImageSpacer = UIView()
        messageToImageSpacer.translatesAutoresizingMaskIntoConstraints = false
        messageToImageSpacer.heightAnchor.constraint(equalToConstant: 32).isActive = true
        container.addArrangedSubview(messageToImageSpacer)
        
        // Bottom image
        let guideImage = UIImageView(image: UIImage(named: imageName))
        guideImage.contentMode = .scaleAspectFit
        guideImage.translatesAutoresizingMaskIntoConstraints = false
        guideImage.heightAnchor.constraint(equalToConstant: 220).isActive = true
        
        container.addArrangedSubview(guideImage)
        
        return outerContainer
    }

    private func setupButtonMask() {
        let maskView = UIView()
        maskView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(maskView)
        
        NSLayoutConstraint.activate([
            maskView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            maskView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            maskView.bottomAnchor.constraint(equalTo: okButton.topAnchor),
            maskView.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        // Apply black to transparent gradient
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 48)
        
        let bgColor = UIColor(named: "GrayBackground") ?? UIColor.black
        gradient.colors = [
            bgColor.withAlphaComponent(0.0).cgColor,
            bgColor.withAlphaComponent(1.0).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
       
       maskView.layer.insertSublayer(gradient, at: 0)
    }
    
    // MARK: - Bottom Button
    
    private func setupBottomButton() {
        okButton.setTitle("Ok", for: .normal)
        okButton.translatesAutoresizingMaskIntoConstraints = false
        okButton.addTarget(self, action: #selector(onOkTapped), for: .touchUpInside)
        view.addSubview(okButton)
        
        NSLayoutConstraint.activate([
            okButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            okButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            okButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            okButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    
    // MARK: - Actions
    
    @objc private func onBackTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func onOkTapped() {
        dismiss(animated: true, completion: nil)
    }
}

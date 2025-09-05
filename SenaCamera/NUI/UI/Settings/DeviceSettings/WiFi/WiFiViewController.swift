import UIKit

class WiFiViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!

    private var selectedFrequencyLabel: UILabel!
    private var ssidLabel: UILabel!
    private var passwordLabel: UILabel!
    var settingsWrapper: SettingsWrapper!
    
    private var selectedFrequency: String = "5GHz" {
        didSet {
            selectedFrequencyLabel?.text = selectedFrequency
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        
        settingsWrapper = SettingsWrapper()
        
        setupWiFiSettingsUI()
        setWifiValues()
    }

    private func setupWiFiSettingsUI() {
        // view.backgroundColor = UIColor(named: "GrayBackground") ?? .black

        // Top Rounded Rect View
        let topCard = UIView()
        topCard.backgroundColor = UIColor(named: "Gray850")
        topCard.layer.cornerRadius = 24
        topCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topCard)

        let wifiTitleLabel = UILabel()
        wifiTitleLabel.text = "Wi-Fi Frequency"
        wifiTitleLabel.font = AppFonts.bR18
        wifiTitleLabel.textColor = .white
        wifiTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        selectedFrequencyLabel = UILabel()
        selectedFrequencyLabel.text = selectedFrequency
        selectedFrequencyLabel.font = AppFonts.bM16
        selectedFrequencyLabel.textColor = UIColor(named: "Gray200")
        selectedFrequencyLabel.translatesAutoresizingMaskIntoConstraints = false

        let arrowImageView = UIImageView(image: UIImage(named: "ic_common_arrow_right_nor"))
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false

        topCard.addSubview(wifiTitleLabel)
        topCard.addSubview(selectedFrequencyLabel)
        topCard.addSubview(arrowImageView)

        NSLayoutConstraint.activate([
            topCard.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            topCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            topCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            topCard.heightAnchor.constraint(equalToConstant: 96),

            wifiTitleLabel.centerYAnchor.constraint(equalTo: topCard.centerYAnchor),
            wifiTitleLabel.leadingAnchor.constraint(equalTo: topCard.leadingAnchor, constant: 24),

            arrowImageView.centerYAnchor.constraint(equalTo: topCard.centerYAnchor),
            arrowImageView.trailingAnchor.constraint(equalTo: topCard.trailingAnchor, constant: -16),
            arrowImageView.widthAnchor.constraint(equalToConstant: 24),
            arrowImageView.heightAnchor.constraint(equalToConstant: 24),

            selectedFrequencyLabel.centerYAnchor.constraint(equalTo: topCard.centerYAnchor),
            selectedFrequencyLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8)
        ])
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(onWiFiFrequencyTapped))
        topCard.isUserInteractionEnabled = true
        topCard.addGestureRecognizer(tap)
        

        // Bottom Card (Two Items)
        let bottomCard = UIView()
        bottomCard.backgroundColor = UIColor(named: "Gray850")
        bottomCard.layer.cornerRadius = 24
        bottomCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomCard)

        let (ssidRow, ssidValueLabel) = makeKeyValueRow(left: "SSID", right: "")
        let divider = UIView()
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = .white.withAlphaComponent(0.05)
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true

        let (passwordRow, passwordValueLabel) = makeKeyValueRow(left: "Password", right: "")

        self.ssidLabel = ssidValueLabel
        self.passwordLabel = passwordValueLabel
        
        let stack = UIStackView(arrangedSubviews: [ssidRow, divider, passwordRow])
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false

        bottomCard.addSubview(stack)
        NSLayoutConstraint.activate([
            bottomCard.topAnchor.constraint(equalTo: topCard.bottomAnchor, constant: 24),
            bottomCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: bottomCard.topAnchor),
            stack.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomCard.bottomAnchor),
            divider.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor, constant: -16)
        ])
    }

    
    private func makeKeyValueRow(left: String, right: String) -> (UIView, UILabel) {
        let container = UIView()
        container.heightAnchor.constraint(equalToConstant: 96).isActive = true

        let leftLabel = UILabel()
        leftLabel.text = left
        leftLabel.font = AppFonts.bR18
        leftLabel.textColor = .white
        leftLabel.translatesAutoresizingMaskIntoConstraints = false

        let rightLabel = UILabel()
        rightLabel.text = right
        rightLabel.font = AppFonts.bM16
        rightLabel.textColor = UIColor(named: "Gray200")
        rightLabel.textAlignment = .right
        rightLabel.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(leftLabel)
        container.addSubview(rightLabel)

        NSLayoutConstraint.activate([
            leftLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            leftLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),

            rightLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            rightLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24)
        ])

        return (container, rightLabel)
    }

    func setWifiValues() {
        let ssid = settingsWrapper.getCurrentSettingValue(byName: "SSID")
        let password = settingsWrapper.getCurrentSettingValue(byName: "Password")
        ssidLabel.text = ssid
        passwordLabel.text = password
    }
    
    @objc private func onWiFiFrequencyTapped() {
        performSegue(withIdentifier: "toWiFiFrequency", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toWiFiFrequency",
           let languageVC = segue.destination as? SelectionViewController {
            languageVC.selectedOption = selectedFrequency
            languageVC.titleText = "Wi-Fi Frequency"
            languageVC.options = ["5GHz", "2.4GHz"]
            languageVC.onOptionSelected = { [weak self] newValue, index in
                self?.selectedFrequency = newValue
            }
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

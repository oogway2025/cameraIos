import UIKit

class DeviceInfoViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!
    
    private var nameValueLabel: UILabel!
    private var cameraVerLabel: UILabel!
    private var sdkVerLabel: UILabel!
    
    var settingsWrapper: SettingsWrapper!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        
        settingsWrapper = SettingsWrapper()
        
        setupDeviceInfoUI()
        setDeviceInfo()
    }

    private func setupDeviceInfoUI() {
        // Bottom Card (Two Items)
        let bottomCard = UIView()
        bottomCard.backgroundColor = UIColor(named: "Gray850")
        bottomCard.layer.cornerRadius = 24
        bottomCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomCard)

        let (row1, nameLabel) = makeKeyValueRow(left: "Name", right: "")
        self.nameValueLabel = nameLabel
        
        let divider = UIView()
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = .white.withAlphaComponent(0.05)
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true

        let (row2, camVerLabel) = makeKeyValueRow(left: "Camera Ver", right: "")
        self.cameraVerLabel = camVerLabel
        
        let divider2 = UIView()
        divider2.translatesAutoresizingMaskIntoConstraints = false
        divider2.backgroundColor = .white.withAlphaComponent(0.05)
        divider2.heightAnchor.constraint(equalToConstant: 1).isActive = true

        let (row3, sdkLabel) = makeKeyValueRow(left: "S/W Ver", right: "")
        self.sdkVerLabel = sdkLabel
        
        let stack = UIStackView(arrangedSubviews: [row1, divider, row2, divider2, row3])
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false

        bottomCard.addSubview(stack)
        NSLayoutConstraint.activate([
            bottomCard.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            bottomCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: bottomCard.topAnchor),
            stack.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomCard.bottomAnchor),
            divider.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor, constant: -16),
            divider2.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor, constant: 16),
            divider2.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor, constant: -16)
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
    
    private func setDeviceInfo() {
        let deviceName = settingsWrapper.getCurrentSettingValue(byName: "Device Name")
        let FWVersion = settingsWrapper.getCurrentSettingValue(byName: "FW Version")
        let SDKVersion = settingsWrapper.getCurrentSettingValue(byName: "SDK Version")
        
        nameValueLabel.text = deviceName
        cameraVerLabel.text = FWVersion
        sdkVerLabel.text = SDKVersion
        
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

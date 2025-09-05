import UIKit

class SDCardViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!

    private let cardInfoView = UIView()
    private let capacityLabel = UILabel()
    private let capacityValueLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let usedLabel = UILabel()
    private let freeLabel = UILabel()
    
    private var infoView: UIView!
    private var loadingBarView: LoadingBarView!
    
    private var clearCacheButton: UIButton!
    var settingsWrapper: SettingsWrapper!
    

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        
        settingsWrapper = SettingsWrapper()
        
        setupCardInfoUI()
        setupInfoView()
        setupUpdateButton()
        setupLoadingBar()
        let value = settingsWrapper.getCurrentSettingValue(byName: "SD Card Info")
        guard let sdcardInfo = value else {return}
        updateSDCardInfoUI(from: sdcardInfo)
    }

    private func setupCardInfoUI() {
        // Card View
        cardInfoView.translatesAutoresizingMaskIntoConstraints = false
        cardInfoView.backgroundColor = UIColor(named: "Gray850")
        cardInfoView.layer.cornerRadius = 24
        view.addSubview(cardInfoView)

        NSLayoutConstraint.activate([
            cardInfoView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            cardInfoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardInfoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            cardInfoView.heightAnchor.constraint(equalToConstant: 161)
        ])

        // Capacity Row
        let capacityRow = UIView()
        capacityRow.translatesAutoresizingMaskIntoConstraints = false
        cardInfoView.addSubview(capacityRow)

        capacityLabel.text = "Capacity"
        capacityLabel.font = AppFonts.bR18
        capacityLabel.textColor = .white
        capacityLabel.translatesAutoresizingMaskIntoConstraints = false

        capacityValueLabel.text = "40GB"
        capacityValueLabel.font = AppFonts.bM18
        capacityValueLabel.textColor = .white
        capacityValueLabel.translatesAutoresizingMaskIntoConstraints = false
        capacityValueLabel.textAlignment = .right

        capacityRow.addSubview(capacityLabel)
        capacityRow.addSubview(capacityValueLabel)

        NSLayoutConstraint.activate([
            capacityRow.topAnchor.constraint(equalTo: cardInfoView.topAnchor, constant: 16),
            capacityRow.leadingAnchor.constraint(equalTo: cardInfoView.leadingAnchor, constant: 24),
            capacityRow.trailingAnchor.constraint(equalTo: cardInfoView.trailingAnchor, constant: -24),
            capacityRow.heightAnchor.constraint(equalToConstant: 48),

            capacityLabel.leadingAnchor.constraint(equalTo: capacityRow.leadingAnchor),
            capacityLabel.centerYAnchor.constraint(equalTo: capacityRow.centerYAnchor),

            capacityValueLabel.trailingAnchor.constraint(equalTo: capacityRow.trailingAnchor),
            capacityValueLabel.centerYAnchor.constraint(equalTo: capacityRow.centerYAnchor)
        ])

        // Progress View
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progress = 0.35 // 14GB used / 40GB
        progressView.trackTintColor = .white.withAlphaComponent(0.05)
        progressView.progressTintColor = UIColor(named: "PrimaryDefault")
        progressView.layer.cornerRadius = 8
        progressView.clipsToBounds = true
        cardInfoView.addSubview(progressView)

        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: capacityRow.bottomAnchor, constant: 16),
            progressView.leadingAnchor.constraint(equalTo: cardInfoView.leadingAnchor, constant: 24),
            progressView.trailingAnchor.constraint(equalTo: cardInfoView.trailingAnchor, constant: -24),
            progressView.heightAnchor.constraint(equalToConstant: 24)
        ])

        // Used/Free Row
        let usageRow = UIView()
        usageRow.translatesAutoresizingMaskIntoConstraints = false
        cardInfoView.addSubview(usageRow)

        usedLabel.text = "14GB"
        usedLabel.font = AppFonts.bR14
        usedLabel.textColor = UIColor(named: "PrimaryDefault")
        usedLabel.translatesAutoresizingMaskIntoConstraints = false

        freeLabel.text = "26GB"
        freeLabel.font = AppFonts.bR14
        freeLabel.textColor = UIColor(named: "Gray200")
        freeLabel.translatesAutoresizingMaskIntoConstraints = false
        freeLabel.textAlignment = .right

        usageRow.addSubview(usedLabel)
        usageRow.addSubview(freeLabel)

        NSLayoutConstraint.activate([
            usageRow.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 12),
            usageRow.leadingAnchor.constraint(equalTo: cardInfoView.leadingAnchor, constant: 24),
            usageRow.trailingAnchor.constraint(equalTo: cardInfoView.trailingAnchor, constant: -24),
            usageRow.bottomAnchor.constraint(equalTo: cardInfoView.bottomAnchor, constant: -24),
            usedLabel.leadingAnchor.constraint(equalTo: usageRow.leadingAnchor),
            usedLabel.centerYAnchor.constraint(equalTo: usageRow.centerYAnchor),
            freeLabel.trailingAnchor.constraint(equalTo: usageRow.trailingAnchor),
            freeLabel.centerYAnchor.constraint(equalTo: usageRow.centerYAnchor)
        ])
    }

    private func setupInfoView() {
        infoView = UIView()
        infoView.translatesAutoresizingMaskIntoConstraints = false
        infoView.backgroundColor = .clear
        view.addSubview(infoView)

        NSLayoutConstraint.activate([
            infoView.topAnchor.constraint(equalTo: cardInfoView.bottomAnchor, constant: 24),
            infoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            infoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.translatesAutoresizingMaskIntoConstraints = false
        infoView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: infoView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: infoView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: infoView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: infoView.trailingAnchor)
        ])

        // First sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_common_info",
            text: "You must allow permissions before you can use the app. Please allow in your phone settings."
        ))
    }
    
    private func makeInfoRow(iconName: String, text: String) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.alignment = .top
        container.spacing = 8
        container.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView()
        iconView.image = UIImage(named: iconName)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24)
        ])

        let label = UILabel()
        label.text = text
        label.textColor = UIColor(named: "Gray300")
        label.font = AppFonts.bR16
        AppUtility.applyLineHeight(label: label, text: text, lineHeightMultiplier: 1.5)
        label.textAlignment = .left
        label.numberOfLines = 0

        container.addArrangedSubview(iconView)
        container.addArrangedSubview(label)

        return container
    }
    
    private func setupUpdateButton() {
        clearCacheButton = UIButton(type: .system)
        clearCacheButton.translatesAutoresizingMaskIntoConstraints = false
        clearCacheButton.setTitle("Format SD Card", for: .normal)
        clearCacheButton.titleLabel?.font = AppFonts.hB18
        clearCacheButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        clearCacheButton.backgroundColor = UIColor(named: "PrimaryDefault")
        clearCacheButton.layer.cornerRadius = 16
        clearCacheButton.addTarget(self, action: #selector(onFormatSDCardTapped), for: .touchUpInside)

        view.addSubview(clearCacheButton)

        NSLayoutConstraint.activate([
            clearCacheButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            clearCacheButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            clearCacheButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -48),
            clearCacheButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func setupLoadingBar() {
        loadingBarView = LoadingBarView()
        loadingBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingBarView)
        NSLayoutConstraint.activate([
            loadingBarView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingBarView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func updateSDCardInfoUI(from value: String) {
        let components = value.components(separatedBy: " ")
        guard components.count == 2,
              let freeMB = Double(components[0].replacingOccurrences(of: "MB", with: "")),
              let capacityMB = Double(components[1].replacingOccurrences(of: "MB", with: "")) else {
            print("Failed to parse SD card info.")
            return
        }

        let usedMB = capacityMB - freeMB
        let usedGB = usedMB / 1024
        let freeGB = freeMB / 1024
        let capacityGB = capacityMB / 1024

        capacityValueLabel.text = String(format: "%.0fGB", capacityGB)
        usedLabel.text = String(format: "%.0fGB", usedGB)
        freeLabel.text = String(format: "%.0fGB", freeGB)

        let progress = Float(usedMB / capacityMB)
        progressView.progress = progress
    }
    
    private func showFormatSDCardModal(onContinue: @escaping () -> Void) {
        let modal = CommonOnBtnPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Format SD Card"
        modal.contentString = "Do you want to format the SD card?"
        modal.btnOkString = "Format"
        present(modal, animated: true, completion: nil)
    }
    
    @objc private func onFormatSDCardTapped() {
        showFormatSDCardModal {
            self.loadingBarView.show()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.settingsWrapper.formatSDCard()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                let updatedValue = self.settingsWrapper.getCurrentSettingValue(byName: "SD Card Info")
                guard let sdcardInfo = updatedValue else {return}
                self.updateSDCardInfoUI(from: sdcardInfo)
                self.loadingBarView.hide()
            }
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

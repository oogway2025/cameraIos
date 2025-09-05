import UIKit

class DeviceSettingsViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    
    private var currentSelectedItemKey: String = ""
    private var currentSelectedItemValue: String = ""
    private var currentSelectedItemOptions: [String] = []
    private var loadingBarView: LoadingBarView!
    
    var settingsWrapper: SettingsWrapper!

    // MARK: - Section Data
    private let sections: [(title: String, items: [DeviceSettingItem])] = [
        (
            "Display & Appearance",
            [
                .rightTextAndIcon(left: "Screen Saver", right: "1Min", iconName: "ic_common_arrow_right_nor"),
                .switchItem(left: "Font Display", isOn: true),
                .switchItem(left: "Main Status LED", isOn: false),
                .switchItem(left: "Battery Status LED", isOn: false),
                .rightTextAndIcon(left: "Color Effect", right: "Normal", iconName: "ic_common_arrow_right_nor"),
                .rightTextAndIcon(left: "White Balance", right: "Auto", iconName: "ic_common_arrow_right_nor")
            ]
        ),
        (
            "Power & Format",
            [
                .rightTextAndIcon(left: "Auto Power Off", right: "5Min", iconName: "ic_common_arrow_right_nor"),
                .rightTextAndIcon(left: "Language", right: "English", iconName: "ic_common_arrow_right_nor")
            ]
        ),
        (
            "Device Management",
            [
                .iconOnly(left: "Wi-Fi", iconName: "ic_common_arrow_right_nor"),
                .iconOnly(left: "SD Card", iconName: "ic_common_arrow_right_nor"),
                .iconOnly(left: "Device Info", iconName: "ic_common_arrow_right_nor"),
                .iconOnly(left: "Factory Reset", iconName: "ic_common_arrow_right_nor")
            ]
        )
    ]

    private var settingValues: [String: String] = [
        "Screen Saver": "1Min",
        "Color Effect": "Normal",
        "White Balance": "Auto",
        "Auto Power Off": "5Min",
        "Language": "English",
        
        "Wi-Fi": "",
        "SD Card": "",
        "Device Info": "",
        "Factory Reset": ""
    ]
    
    private var switchStates: [String: Bool] = [
        "Font Display": false,
        "Main Status LED": true,
        "Battery Status LED": true
    ]
    
    private var defaultSwitchStates: [String: Bool] = [
        "Font Display": false,
        "Main Status LED": true,
        "Battery Status LED": true
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20

        settingsWrapper = SettingsWrapper()
        settingsWrapper.updateAllProperty()
        
        setupScrollView()
        loadTableData()
        layoutSections()
        setupLoadingBar()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
//        loadTableData()
//        layoutSections()
    }

    private func loadTableData() {
        for key in settingValues.keys {
            let value = settingsWrapper.getCurrentSettingValue(byName: key)
            // print("Screen saver \(key) \(value)")
            
            if (value != "") {
                settingValues[key] = value
            }
        }
        
        for key in switchStates.keys {
            let isOn = settingsWrapper.getCurrentSettingSwitchValue(byName: key)
            switchStates[key] = isOn
        }
        // let vvv = settingsWrapper.getCurrentSettingSwitchValue(byName: "Font Display")
        // var resStr = settingsWrapper.getCurrentSettingValue(byName: "Screen Saver")
        
    }
    
    // MARK: - ScrollView + StackView
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        contentStackView.axis = .vertical
        contentStackView.spacing = 0
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStackView)

        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
    }

    // MARK: - Section and Items Layout
    private func layoutSections() {
        for (index, section) in sections.enumerated() {
            if index > 0 {
                let sectionSpacer = UIView()
                sectionSpacer.translatesAutoresizingMaskIntoConstraints = false
                sectionSpacer.heightAnchor.constraint(equalToConstant: 56).isActive = true
                contentStackView.addArrangedSubview(sectionSpacer)
            }

            let titleContainer = UIView()
            titleContainer.translatesAutoresizingMaskIntoConstraints = false

            let sectionTitleLabel = UILabel()
            sectionTitleLabel.text = section.title
            sectionTitleLabel.font = AppFonts.bR16
            sectionTitleLabel.textColor = UIColor(named: "Gray400")
            sectionTitleLabel.translatesAutoresizingMaskIntoConstraints = false

            titleContainer.addSubview(sectionTitleLabel)
            NSLayoutConstraint.activate([
                sectionTitleLabel.leadingAnchor.constraint(equalTo: titleContainer.leadingAnchor, constant: 8),
                sectionTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: titleContainer.trailingAnchor, constant: -8),
                sectionTitleLabel.topAnchor.constraint(equalTo: titleContainer.topAnchor),
                sectionTitleLabel.bottomAnchor.constraint(equalTo: titleContainer.bottomAnchor)
            ])
            contentStackView.addArrangedSubview(titleContainer)

            let spacingBelowTitle = UIView()
            spacingBelowTitle.translatesAutoresizingMaskIntoConstraints = false
            spacingBelowTitle.heightAnchor.constraint(equalToConstant: 16).isActive = true
            contentStackView.addArrangedSubview(spacingBelowTitle)

            let sectionStack = UIStackView()
            sectionStack.axis = .vertical
            sectionStack.spacing = 0
            sectionStack.layer.cornerRadius = 24
            sectionStack.clipsToBounds = true
            sectionStack.backgroundColor = UIColor(named: "Gray850") ?? .darkGray

            for (i, item) in section.items.enumerated() {
                let itemView = makeItemView(for: item)
                sectionStack.addArrangedSubview(itemView)

                if i < section.items.count - 1 {
                    let divider = UIView()
                    divider.backgroundColor = .white.withAlphaComponent(0.05)
                    divider.translatesAutoresizingMaskIntoConstraints = false
                    divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
                    sectionStack.addArrangedSubview(divider)
                    
                    NSLayoutConstraint.activate([
                        divider.leadingAnchor.constraint(equalTo: sectionStack.leadingAnchor, constant: 16),
                        divider.trailingAnchor.constraint(equalTo: sectionStack.trailingAnchor, constant: -16)
                    ])
                }
            }

            contentStackView.addArrangedSubview(sectionStack)
        }
        
        // Add Reset Button at the end
        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        spacer.heightAnchor.constraint(equalToConstant: 32).isActive = true
        contentStackView.addArrangedSubview(spacer)

        addResetButton()

        // Extra bottom space if needed
        let bottomSpacer = UIView()
        bottomSpacer.translatesAutoresizingMaskIntoConstraints = false
        bottomSpacer.heightAnchor.constraint(equalToConstant: 48).isActive = true
        contentStackView.addArrangedSubview(bottomSpacer)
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
    
    // MARK: - Item View Builder
    private func makeItemView(for item: DeviceSettingItem) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear
        container.heightAnchor.constraint(equalToConstant: 96).isActive = true

        let leftLabel = UILabel()
        leftLabel.textColor = .white
        leftLabel.font = AppFonts.bR18
        leftLabel.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(leftLabel)
        NSLayoutConstraint.activate([
            leftLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            leftLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])

        switch item {
        case .iconOnly(let left, let iconName):
            leftLabel.text = left
            let icon = UIImageView(image: UIImage(named: iconName))
            icon.contentMode = .scaleAspectFit
            icon.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(icon)
            NSLayoutConstraint.activate([
                icon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
                icon.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                icon.widthAnchor.constraint(equalToConstant: 24),
                icon.heightAnchor.constraint(equalToConstant: 24)
            ])
            container.isUserInteractionEnabled = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onIconOnlyItemTapped(_:)))
            container.addGestureRecognizer(tapGesture)
            container.tag = tagForSetting(left)
        case .rightTextAndIcon(let left, _, let iconName):
            leftLabel.text = left

            let rightLabel = UILabel()
            rightLabel.text = settingValues[left] ?? ""
            rightLabel.textColor = UIColor(named: "Gray200")
            rightLabel.font = AppFonts.bM16
            rightLabel.translatesAutoresizingMaskIntoConstraints = false

            let icon = UIImageView(image: UIImage(named: iconName))
            icon.translatesAutoresizingMaskIntoConstraints = false

            container.addSubview(rightLabel)
            container.addSubview(icon)

            NSLayoutConstraint.activate([
                icon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
                icon.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                icon.widthAnchor.constraint(equalToConstant: 24),
                icon.heightAnchor.constraint(equalToConstant: 24),

                rightLabel.trailingAnchor.constraint(equalTo: icon.leadingAnchor, constant: -8),
                rightLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
            ])
            
            container.isUserInteractionEnabled = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onItemTapped(_:)))
            container.addGestureRecognizer(tapGesture)
            container.tag = tagForSetting(left)
            
        case .switchItem(let left, _):
            leftLabel.text = left

            let toggle = CustomSwitch()
            toggle.setOn(switchStates[left] ?? false, animated: false)
            toggle.tag = tagForSetting(left) // Identify which switch it is
            toggle.addTarget(self, action: #selector(onCustomSwitchChanged(_:)), for: .valueChanged)
            toggle.translatesAutoresizingMaskIntoConstraints = false

            container.addSubview(toggle)

            NSLayoutConstraint.activate([
                toggle.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
                toggle.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                toggle.widthAnchor.constraint(equalToConstant: 40),
                toggle.heightAnchor.constraint(equalToConstant: 24)
            ])
        }

        return container
    }

    private func addResetButton() {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 56).isActive = true
        container.backgroundColor = .clear

        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(named: "ic_common_reset")?.withRenderingMode(.alwaysTemplate)
        iconImageView.tintColor = UIColor(named: "Gray100")
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.widthAnchor.constraint(equalToConstant: 32).isActive = true
        iconImageView.heightAnchor.constraint(equalToConstant: 32).isActive = true

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Reset to Default"
        label.textColor = UIColor(named: "Gray100")
        label.font = AppFonts.bR18
        AppUtility.applyLineHeight(label: label, text: "Reset to Default", lineHeightMultiplier: 1.5)

        let stack = UIStackView(arrangedSubviews: [iconImageView, label])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            label.heightAnchor.constraint(equalToConstant: 32)
        ])

        // Add tap gesture
        let tap = UITapGestureRecognizer(target: self, action: #selector(onResetTapped))
        container.addGestureRecognizer(tap)

        contentStackView.addArrangedSubview(container)
    }

    private func tagForSetting(_ key: String) -> Int {
        return key.hashValue // Or use a tag generator
    }

    private func settingKeyForTag(_ tag: Int) -> String {
        return settingValues.first(where: { tagForSetting($0.key) == tag })?.key ?? ""
    }

    private func switchKeyForTag(_ tag: Int) -> String {
        return switchStates.first(where: { tagForSetting($0.key) == tag })?.key ?? ""
    }
    
    private func currentValueForSetting(_ key: String) -> String {
        return settingValues[key] ?? ""
    }

    private func updateSetting(key: String, value: String, index: Int) {
        settingsWrapper.doChanges(withNameAndIndex: key, indexValue: index)
        settingValues[key] = value
        // You can also reload the specific section/item
        // Or recreate the view entirely if needed
        contentStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        layoutSections()
    }
    
    private func resetDeviceSettings() {
        loadingBarView.show()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
            for key in settingValues.keys {
                var indexValue = 0
                if key == "Auto Power Off" {
                    indexValue = 1
                }
                settingsWrapper.doChanges(withNameAndIndex: key, indexValue: indexValue)
                print("result \(key)")
            }
            
            for item in defaultSwitchStates {
                settingsWrapper.doChanges(withNameAndBool: item.key, boolValue: item.value)
            }
            
            // DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.loadTableData()
                
                //DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [self] in
                    contentStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
                    layoutSections()
                    loadingBarView.hide()
                //}
            // }
        }
    }
    
    @objc private func onResetTapped() {
        showResetDefaultModal{ [self] in
            resetDeviceSettings()
        }
    }
    
    @objc private func onCustomSwitchChanged(_ sender: CustomSwitch) {
        let key = switchKeyForTag(sender.tag)
        let newValue = sender.isOn
        switchStates[key] = newValue
        print("🔁 Switch '\(key)' changed: \(newValue)")

        // Update the setting value in wrapper
        settingsWrapper.doChanges(withNameAndBool: key, boolValue: newValue)
    }
    
    @objc private func onItemTapped(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }

        currentSelectedItemKey = settingKeyForTag(view.tag) // reverse lookup
        currentSelectedItemValue = currentValueForSetting(currentSelectedItemKey)
        
        if (currentSelectedItemKey == "Screen Saver") {
            currentSelectedItemOptions = ["1Min", "3Min", "5Min", "Off"]
        }
        
        if (currentSelectedItemKey == "Color Effect") {
            currentSelectedItemOptions = ["Normal", "BW", "Natural", "Negative", "Warm", "Brightness Contrast"]
        }
        
        if (currentSelectedItemKey == "White Balance") {
            currentSelectedItemOptions = ["Auto", "Daylight", "Shade", "Tungsten Light", "White Fluorescent"]
        }
        
        if (currentSelectedItemKey == "Auto Power Off") {
            currentSelectedItemOptions = ["Off", "5Min"]
        }
        
        if (currentSelectedItemKey == "Language") {
            currentSelectedItemOptions = ["English", "Deutsch", "Français", "Italiano", "Español", "日本語", "简体中文", "繁體中文", "한국어"]
        }
        
        
        self.performSegue(withIdentifier: "toSelection", sender: nil)
    }
    
    private func showFactoryResetModal(onContinue: @escaping () -> Void) {
        let modal = CommonOnBtnPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Factory Reset"
        modal.contentString = "All settings will be erased and restored to factory defaults. Do you want to continue?"
        modal.btnOkString = "Reset"
        present(modal, animated: true, completion: nil)
    }
    
    private func showResetDefaultModal(onContinue: @escaping () -> Void) {
        let modal = CommonOnBtnPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Reset to Default"
        modal.contentString = "The settings will be reset to factory defaults. Do you want to continue?"
        modal.btnOkString = "Continue"
        present(modal, animated: true, completion: nil)
    }
    
    @objc private func onIconOnlyItemTapped(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }
        let key = settingKeyForTag(view.tag)

        switch key {
        case "Wi-Fi":
            performSegue(withIdentifier: "toWiFi", sender: nil)
        case "SD Card":
            performSegue(withIdentifier: "toSDCard", sender: nil)
        case "Device Info":
            performSegue(withIdentifier: "toDeviceInfo", sender: nil)
        case "Factory Reset":
            showFactoryResetModal { [self] in
                settingsWrapper.factoryReset()
            }
            // performSegue(withIdentifier: "toFactoryReset", sender: nil)
        default:
            break
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toSelection",
           let selectionVC = segue.destination as? SelectionViewController {
            selectionVC.selectedOption = currentSelectedItemValue
            selectionVC.titleText = currentSelectedItemKey
            selectionVC.options = currentSelectedItemOptions
            selectionVC.onOptionSelected = { [weak self] selected, index in
                print("value \(self!.currentSelectedItemKey) \(selected) \(index)")
                self?.updateSetting(key: self!.currentSelectedItemKey, value: selected, index: index)
            }
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - DeviceSettingItem Enum
enum DeviceSettingItem {
    case iconOnly(left: String, iconName: String)
    case rightTextAndIcon(left: String, right: String, iconName: String)
    case switchItem(left: String, isOn: Bool)
}

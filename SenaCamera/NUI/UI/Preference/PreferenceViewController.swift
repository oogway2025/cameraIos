import UIKit

enum PreferenceItemType {
    case rightTextAndIcon(left: String, right: String, iconName: String)
    case switchItem(left: String, isOn: Bool)
}

struct PreferenceSection {
    let title: String
    var items: [PreferenceItemType]
}

class PreferenceViewController: UIViewController {
    @IBOutlet weak var titleLabel: UILabel!

    private let tabContainer = UIView()
    private let videoTabLabel = UILabel()
    private let photoTabLabel = UILabel()
    private var underlineView = UIView()
    private var underlineLeadingConstraint: NSLayoutConstraint?

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()

    private var isVideoSelected = true
    private var selectedVideoModeIndex = 0
    private var selectedPhotoModeIndex = 0

    private let videoModes = ["Video", "Slow-Motion", "Timelapse", "Loop Recording"]
    private let photoModes = ["Single", "Burst", "Timelapse", "Self-Timer"]

    private var videoSections: [PreferenceSection] = []
    private var photoSections: [PreferenceSection] = []
    
    private var currentSelectedItemKey: String = ""
    private var currentSelectedItemValue: String = ""
    private var currentSelectedItemOptions: [String] = []
    
    private var settingValues: [String: String] = [:]
    
    var isFromPreview = false
    var previewIsVideoMode: Bool?
    var previewSelectedSubModeIndex: Int?
    
    var settingsWrapper: SettingsWrapper!

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20

        settingsWrapper = SettingsWrapper()
        
        if isFromPreview, let isVideo = previewIsVideoMode, let subModeIndex = previewSelectedSubModeIndex {
            isVideoSelected = isVideo
            if isVideo {
                selectedVideoModeIndex = min(subModeIndex, videoModes.count - 1)
                settingValues["Mode"] = videoModes[selectedVideoModeIndex]
            } else {
                selectedPhotoModeIndex = min(subModeIndex, photoModes.count - 1)
                settingValues["Mode"] = photoModes[selectedPhotoModeIndex]
            }
        }

        settingsWrapper.changesPreviewMode(isVideoSelected)
        settingsWrapper.updateAllProperty()
        
        setupTabs()
        setupScrollView()
        generateInitialOptions()
        loadTableData()
        layoutSections()
    }

    private func loadTableData() {
        // let value = settingsWrapper.getCurrentSettingValue(byName: "TimeLapse Duration")
        let section = isVideoSelected ? videoSections[selectedVideoModeIndex] : photoSections[selectedPhotoModeIndex]
        
        print("Current mode \(settingValues["Mode"])")
        for item in section.items {
            switch item {
                case .rightTextAndIcon(let left, let right, _):
                    var name =  left
                    if (name == "Resolution") {
                        name = isVideoSelected ? "Video Resolution" : "Image Resolution"
                    }
                    let sdkValue = settingsWrapper.getCurrentSettingValue(byName: name)
                    settingValues[left] = sdkValue
                    print("item key with text: \(left) \(sdkValue)")
                case .switchItem(let left, let isOn):
                    let sdkValue = settingsWrapper.getCurrentSettingSwitchValue(byName: left)
                    settingValues[left] = sdkValue ? "On" : "Off"
                    print("item key with switch: \(settingValues[left])")
            }
        }
        
    }
    
    private func setupTabs() {
        tabContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabContainer)

        tabContainer.isHidden = isFromPreview
        
        NSLayoutConstraint.activate([
            tabContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor),
            tabContainer.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tabContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tabContainer.heightAnchor.constraint(equalToConstant: isFromPreview ? 0 : 64)
        ])

        let labels = [videoTabLabel, photoTabLabel]
        let titles = ["Video", "Photo"]

        for (index, label) in labels.enumerated() {
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = titles[index]
            label.textAlignment = .center
            label.font = AppFonts.hB16
            label.isUserInteractionEnabled = true
            tabContainer.addSubview(label)

            label.textColor = (index == 0 && isVideoSelected) || (index == 1 && !isVideoSelected) ? UIColor(named: "PrimaryDefault") : UIColor(named: "Gray200")

            let tap = UITapGestureRecognizer(target: self, action: index == 0 ? #selector(didTapVideoTab) : #selector(didTapPhotoTab))
            label.addGestureRecognizer(tap)

            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: tabContainer.topAnchor),
                label.bottomAnchor.constraint(equalTo: tabContainer.bottomAnchor, constant: -1),
                label.widthAnchor.constraint(equalTo: tabContainer.widthAnchor, multiplier: 0.5),
                label.leadingAnchor.constraint(equalTo: index == 0 ? tabContainer.leadingAnchor : videoTabLabel.trailingAnchor)
            ])
        }

        underlineView.translatesAutoresizingMaskIntoConstraints = false
        underlineView.backgroundColor = UIColor(named: "PrimaryDefault")
        tabContainer.addSubview(underlineView)

        underlineLeadingConstraint = underlineView.leadingAnchor.constraint(equalTo: videoTabLabel.leadingAnchor)

        NSLayoutConstraint.activate([
            underlineView.heightAnchor.constraint(equalToConstant: 1),
            underlineView.bottomAnchor.constraint(equalTo: tabContainer.bottomAnchor),
            underlineView.widthAnchor.constraint(equalTo: videoTabLabel.widthAnchor),
            underlineLeadingConstraint!
        ])
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: tabContainer.bottomAnchor, constant: 32),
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

    private func generateInitialOptions() {
        func makeItems(_ keys: [String]) -> [PreferenceItemType] {
            return keys.map { key in
                if ["Auto Low Light", "EIS"].contains(key) {
                    settingValues[key] = "On"
                    return .switchItem(left: key, isOn: true)
                } else {
                    var value = "Default"
                    switch key {
                    case "Resolution":
                        value = isVideoSelected ? "4K 30FPS" : "20MP"
                    case "Video Quality":
                        value = "High"
                    case "Image Quality":
                        value = "High"
                    case "ISO":
                        value = "Auto"
                    case "FOV":
                        value = "Wide"
                    case "EV":
                        value = "0"
                    case "Metering":
                        value = "Multi"
                    case "Date Caption":
                        value = "Off"
                    case "Timelapse Interval":
                        value = "3sec"
                    case "Timelapse Duration":
                        value = "Unlimited"
                    case "Loop Recording":
                        value = "1min"
                    case "Photo Burst":
                        value = "3Shots"
                    case "Self-Timer":
                        value = "Dealy 2s"
                    default:
                        value = "Default"
                    }
                    settingValues[key] = value
                    return .rightTextAndIcon(left: key, right: value, iconName: "ic_common_arrow_right_nor")
                }
            }
        }

        settingValues["Mode"] = isVideoSelected ? videoModes[0] : photoModes[0]

        videoSections = videoModes.map { mode in
            var base = ["Resolution", "Video Quality", "FOV", "EV", "Metering", "Auto Low Light", "EIS", "Date Caption"]
            if mode == "Slow-Motion" { base.removeAll { $0 == "EIS" } }
            if mode == "Timelapse" { base.append(contentsOf: ["Timelapse Interval", "Timelapse Duration"]) }
            if mode == "Loop Recording" { base.append("Loop Recording") }
            return PreferenceSection(title: "Options", items: makeItems(base))
        }

        photoSections = photoModes.map { mode in
            var base = ["Resolution", "Image Quality", "ISO", "EV", "Metering", "Date Caption"]
            if mode == "Burst" { base.append("Photo Burst") }
            if mode == "Timelapse" { base.append(contentsOf: ["FOV", "Timelapse Interval", "Timelapse Duration"]) }
            if mode == "Self-Timer" { base.append("Self-Timer") }
            return PreferenceSection(title: "Options", items: makeItems(base))
        }
    }

    private func layoutSections() {
        contentStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Mode Section
        if !isFromPreview {
            let modeTitleContainer = UIView()
            modeTitleContainer.translatesAutoresizingMaskIntoConstraints = false

            let modeTitleLabel = UILabel()
            modeTitleLabel.text = "Mode"
            modeTitleLabel.font = AppFonts.bR16
            modeTitleLabel.textColor = UIColor(named: "Gray400")
            modeTitleLabel.translatesAutoresizingMaskIntoConstraints = false

            modeTitleContainer.addSubview(modeTitleLabel)
            NSLayoutConstraint.activate([
                modeTitleLabel.leadingAnchor.constraint(equalTo: modeTitleContainer.leadingAnchor, constant: 8),
                modeTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: modeTitleContainer.trailingAnchor, constant: -8),
                modeTitleLabel.topAnchor.constraint(equalTo: modeTitleContainer.topAnchor),
                modeTitleLabel.bottomAnchor.constraint(equalTo: modeTitleContainer.bottomAnchor)
            ])
            contentStackView.addArrangedSubview(modeTitleContainer)

            let modeSpacing = UIView()
            modeSpacing.translatesAutoresizingMaskIntoConstraints = false
            modeSpacing.heightAnchor.constraint(equalToConstant: 16).isActive = true
            contentStackView.addArrangedSubview(modeSpacing)

            let modeStack = UIStackView()
            modeStack.axis = .vertical
            modeStack.spacing = 0
            modeStack.layer.cornerRadius = 24
            modeStack.clipsToBounds = true
            modeStack.backgroundColor = UIColor(named: "Gray850") ?? .darkGray

            let modeItem = PreferenceItemType.rightTextAndIcon(
                left: "Mode",
                right: isVideoSelected ? videoModes[selectedVideoModeIndex] : photoModes[selectedPhotoModeIndex],
                iconName: "ic_common_arrow_right_nor"
            )
            let modeView = makeItemView(for: modeItem)
            modeStack.addArrangedSubview(modeView)
            
            let divider1 = UIView()
            divider1.backgroundColor = .white.withAlphaComponent(0.05)
            divider1.translatesAutoresizingMaskIntoConstraints = false
            divider1.heightAnchor.constraint(equalToConstant: 1).isActive = true
            divider1.isHidden = true
            modeStack.addArrangedSubview(divider1)
            
            NSLayoutConstraint.activate([
                divider1.leadingAnchor.constraint(equalTo: modeStack.leadingAnchor, constant: 16),
                divider1.trailingAnchor.constraint(equalTo: modeStack.trailingAnchor, constant: -16)
            ])
            
            contentStackView.addArrangedSubview(modeStack)

            let sectionSpacer = UIView()
            sectionSpacer.translatesAutoresizingMaskIntoConstraints = false
            sectionSpacer.heightAnchor.constraint(equalToConstant: 56).isActive = true
            contentStackView.addArrangedSubview(sectionSpacer)
        } else {
            // Add smaller spacer when Mode section is hidden
            let sectionSpacer = UIView()
            sectionSpacer.translatesAutoresizingMaskIntoConstraints = false
            sectionSpacer.heightAnchor.constraint(equalToConstant: 0).isActive = true
            contentStackView.addArrangedSubview(sectionSpacer)
        }

        // Options Section
        let optionsTitleContainer = UIView()
        optionsTitleContainer.translatesAutoresizingMaskIntoConstraints = false

        let optionsTitleLabel = UILabel()
        optionsTitleLabel.text = "Options"
        optionsTitleLabel.font = AppFonts.bR16
        optionsTitleLabel.textColor = UIColor(named: "Gray400")
        optionsTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        optionsTitleContainer.addSubview(optionsTitleLabel)
        NSLayoutConstraint.activate([
            optionsTitleLabel.leadingAnchor.constraint(equalTo: optionsTitleContainer.leadingAnchor, constant: 8),
            optionsTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: optionsTitleContainer.trailingAnchor, constant: -8),
            optionsTitleLabel.topAnchor.constraint(equalTo: optionsTitleContainer.topAnchor),
            optionsTitleLabel.bottomAnchor.constraint(equalTo: optionsTitleContainer.bottomAnchor)
        ])
        contentStackView.addArrangedSubview(optionsTitleContainer)

        let optionsSpacing = UIView()
        optionsSpacing.translatesAutoresizingMaskIntoConstraints = false
        optionsSpacing.heightAnchor.constraint(equalToConstant: 16).isActive = true
        contentStackView.addArrangedSubview(optionsSpacing)

        let section = isVideoSelected ? videoSections[selectedVideoModeIndex] : photoSections[selectedPhotoModeIndex]
        
        let optionsStack = UIStackView()
        optionsStack.axis = .vertical
        optionsStack.spacing = 0
        optionsStack.layer.cornerRadius = 24
        optionsStack.clipsToBounds = true
        optionsStack.backgroundColor = UIColor(named: "Gray850") ?? .darkGray

        for (i, item) in section.items.enumerated() {
            let itemView = makeItemView(for: item)
            optionsStack.addArrangedSubview(itemView)

            if i < section.items.count - 1 {
                let divider = UIView()
                divider.backgroundColor = .white.withAlphaComponent(0.05)
                divider.translatesAutoresizingMaskIntoConstraints = false
                divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
                optionsStack.addArrangedSubview(divider)
                
                NSLayoutConstraint.activate([
                    divider.leadingAnchor.constraint(equalTo: optionsStack.leadingAnchor, constant: 16),
                    divider.trailingAnchor.constraint(equalTo: optionsStack.trailingAnchor, constant: -16)
                ])
            }
        }

        contentStackView.addArrangedSubview(optionsStack)
        
        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        spacer.heightAnchor.constraint(equalToConstant: 32).isActive = true
        contentStackView.addArrangedSubview(spacer)

        addResetButton()

        let bottomSpacer = UIView()
        // bottomSpacer.translatesAutoresizingMassIntoConstraints = false
        bottomSpacer.heightAnchor.constraint(equalToConstant: 48).isActive = true
        contentStackView.addArrangedSubview(bottomSpacer)
    }

    private func makeItemView(for item: PreferenceItemType) -> UIView {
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
        case .rightTextAndIcon(let left, let right, let iconName):
            leftLabel.text = left
            leftLabel.setContentHuggingPriority(.required, for: .horizontal)
            leftLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

            let rightLabel = UILabel()
            rightLabel.text = settingValues[left] ?? right
            rightLabel.textColor = UIColor(named: "Gray200")
            rightLabel.font = AppFonts.bM16
            rightLabel.translatesAutoresizingMaskIntoConstraints = false
            rightLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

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
                rightLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                rightLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leftLabel.trailingAnchor, constant: 8)
            ])
            
            container.isUserInteractionEnabled = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onItemTapped(_:)))
            container.addGestureRecognizer(tapGesture)
            container.tag = tagForSetting(left)
            
            // Debug: Log frame after layout
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                print("Item: \(left), LeftLabel frame: \(leftLabel.frame.origin.x)")
            }
            
        case .switchItem(let left, _):
            leftLabel.text = left
            leftLabel.setContentHuggingPriority(.required, for: .horizontal)
            leftLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

            let toggle = CustomSwitch()
            let isOnFromSetting = settingValues[left]?.lowercased() == "on"
            toggle.setOn(isOnFromSetting, animated: false)
            toggle.tag = tagForSetting(left)
            toggle.addTarget(self, action: #selector(onSwitchChanged(_:)), for: .valueChanged)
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

        let tap = UITapGestureRecognizer(target: self, action: #selector(onResetTapped))
        container.addGestureRecognizer(tap)

        contentStackView.addArrangedSubview(container)
    }

    private func tagForSetting(_ key: String) -> Int {
        return key.hashValue
    }

    private func settingKeyForTag(_ tag: Int) -> String {
        return settingValues.first(where: { tagForSetting($0.key) == tag })?.key ?? ""
    }

    private func currentValueForSetting(_ key: String) -> String {
        return settingValues[key] ?? ""
    }

    private func updateSetting(key: String, value: String, index: Int) {
        var name =  key
        if (name == "Resolution") {
            name = isVideoSelected ? "Video Resolution" : "Image Resolution"
        }
        settingsWrapper.doChanges(withNameAndIndex: name, indexValue: index)
        settingValues[key] = value
        if key == "Mode" {
            if isVideoSelected {
                if let index = videoModes.firstIndex(of: value) {
                    selectedVideoModeIndex = index
                }
            } else {
                if let index = photoModes.firstIndex(of: value) {
                    selectedPhotoModeIndex = index
                }
            }
        }
        loadTableData()
        layoutSections()
    }

    @objc private func didTapVideoTab() {
        isVideoSelected = true
        settingsWrapper.changesPreviewMode(true)
        selectedVideoModeIndex = 0
        generateInitialOptions()
        settingValues["Mode"] = videoModes[selectedVideoModeIndex]
        loadTableData()
        updateTabUI()
    }

    @objc private func didTapPhotoTab() {
        isVideoSelected = false
        selectedPhotoModeIndex = 0
        settingsWrapper.changesPreviewMode(false)
        generateInitialOptions()
        settingValues["Mode"] = photoModes[selectedPhotoModeIndex]
        loadTableData()
        updateTabUI()
    }

    private func updateTabUI() {
        videoTabLabel.textColor = isVideoSelected ? UIColor(named: "PrimaryDefault") : UIColor(named: "Gray200")
        photoTabLabel.textColor = isVideoSelected ? UIColor(named: "Gray200") : UIColor(named: "PrimaryDefault")

        underlineLeadingConstraint?.isActive = false
        underlineLeadingConstraint = underlineView.leadingAnchor.constraint(equalTo: isVideoSelected ? videoTabLabel.leadingAnchor : photoTabLabel.leadingAnchor)
        underlineLeadingConstraint?.isActive = true

        UIView.animate(withDuration: 0.25) {
            self.tabContainer.layoutIfNeeded()
        }
        
        layoutSections()
    }

    @objc private func onItemTapped(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }
        
        currentSelectedItemKey = settingKeyForTag(view.tag)
        currentSelectedItemValue = currentValueForSetting(currentSelectedItemKey)
        
        if currentSelectedItemKey == "Mode" {
            currentSelectedItemOptions = isVideoSelected ? videoModes : photoModes
        } else {
            switch currentSelectedItemKey {
            case "Resolution":
                currentSelectedItemOptions = isVideoSelected ? ["4K 30FPS", "2.7K 60FPS", "2.7K 30FPS", "1080P 120FPS", "1080P 60FPS", "1080P 30FPS", "720P 120FPS", "720P 60FPS"] : ["2MP", "4MP", "8MP", "10MP", "14MP", "16MP", "20MP"]
            case "Video Quality", "Image Quality":
                currentSelectedItemOptions = ["High", "Middle", "Low"]
            case "ISO":
                currentSelectedItemOptions = ["Auto", "100", "200", "400", "800", "1600", "3200"]
            case "FOV":
                currentSelectedItemOptions = ["Narrow", "Medium", "Wide", "Super Wide"]
            case "EV":
                currentSelectedItemOptions = ["-2", "-1", "0", "1", "2"]
            case "Metering":
                currentSelectedItemOptions = ["Center", "Multi"]
            case "Timelapse Interval":
                currentSelectedItemOptions = ["1sec", "3sec", "5sec", "10sec", "30sec", "1min"]
            case "Timelapse Duration":
                currentSelectedItemOptions = ["Unlimited", "5min", "10min", "15min", "20min", "30min", "60min"]
            case "Loop Recording":
                currentSelectedItemOptions = ["1min", "3min", "5min"]
            case "Photo Burst":
                currentSelectedItemOptions = ["3Shots", "7Shots", "15Shots", "30Shots"]
            case "Self-Timer":
                currentSelectedItemOptions = ["Delay 2s", "Delay 5s", "Delay 10s"]
            case "Date Caption":
                currentSelectedItemOptions = ["Off", "Date", "Date & Time"]
            default:
                currentSelectedItemOptions = ["Default"]
            }
        }
        
        performSegue(withIdentifier: "toSelection", sender: nil)
    }

    @objc private func onSwitchChanged(_ sender: CustomSwitch) {
        let key = settingKeyForTag(sender.tag)
        let newValue = sender.isOn
        print("🔁 Switch '\(key)' changed: \(newValue)")
        settingsWrapper.doChanges(withNameAndBool: key, boolValue: newValue)
        settingValues[key] = newValue ? "On" : "Off"
        // TODO: Update settingValues and communicate with SDK
    }

    @objc private func onResetTapped() {
        showResetDefaultModal {
            self.settingValues = self.videoModes.flatMap { mode in
                var base = ["Resolution", "Video Quality", "ISO", "FOV", "EV", "Metering", "Auto Low Light", "Date Caption"]
                if mode == "Video" { base.append(contentsOf: ["EIS"]) }
                if mode == "Timelapse" { base.append(contentsOf: ["Timelapse Interval", "Timelapse Duration"]) }
                if mode == "Loop Recording" { base.append("Loop Recording") }
                return base.map { ($0, "Default") }
            }.merge(with: self.photoModes.flatMap { mode in
                var base = ["Resolution", "Image Quality", "EV", "Metering", "Date Caption"]
                if mode == "Burst" { base.append("Photo Burst") }
                if mode == "Timelapse" { base.append(contentsOf: ["ISO", "FOV", "Timelapse Interval", "Timelapse Duration"]) }
                if mode == "Self-Timer" { base.append("Self-Timer") }
                return base.map { ($0, "Default") }
            })
            self.settingValues["Mode"] = self.isVideoSelected ? self.videoModes[0] : self.photoModes[0]
            self.selectedVideoModeIndex = 0
            self.selectedPhotoModeIndex = 0
            self.layoutSections()
        }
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

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toSelection",
           let selectionVC = segue.destination as? SelectionViewController {
            selectionVC.selectedOption = currentSelectedItemValue
            selectionVC.titleText = currentSelectedItemKey
            selectionVC.options = currentSelectedItemOptions
            selectionVC.onOptionSelected = { [weak self] selected, index in
                guard let self = self else { return }
                self.updateSetting(key: self.currentSelectedItemKey, value: selected, index: index)
            }
        }
    }

    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

extension Array where Element == (String, String) {
    func merge(with other: [Element]) -> [String: String] {
        var result: [String: String] = [:]
        for (key, value) in self { result[key] = value }
        for (key, value) in other { result[key] = value }
        return result
    }
}

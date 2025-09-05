import UIKit

class HowToConnect2ViewController: UIViewController {
    private let okButton = AppButton(type: .default)
    private let topBar = MainTopBar(title: "Prism2")

    private let topImageView = UIImageView(image: UIImage(named: "img_lottie_manual_wifi_1"))
    private let iconImageView = UIImageView(image: UIImage(named: "ic_indicator2"))
    private let powerLabel: UILabel = {
        let label = UILabel()
        label.text = "Connect via Wi-Fi"
        label.font = AppFonts.hB20
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Open Wi-Fi settings on your phone and select Pism 2 (identified as Prism2-xxxxxx). Enter \"sena0000\" when asked for a password during the initial connection."
        label.font = AppFonts.bR16
        label.textColor = UIColor(named: "Gray200")
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "GrayBackground")
        self.navigationController?.navigationBar.isHidden = true
        
        setupTopBar()
        setupMainContent()
        setupBottomButton()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    // MARK: - Top Bar
    
    private func setupTopBar() {
        view.addSubview(topBar)
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        topBar.onBackTapped = { [weak self] in
            self?.onBackTapped()
        }
    }
    
    // MARK: - Main Content
    
    private func setupMainContent() {
        [topImageView, iconImageView, powerLabel, subtitleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        AppUtility.applyLineHeight(label: subtitleLabel, text: subtitleLabel.text!, lineHeightMultiplier: 1.5)
        NSLayoutConstraint.activate([
            topImageView.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 24),
            topImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            topImageView.widthAnchor.constraint(equalToConstant: 300),
            topImageView.heightAnchor.constraint(equalToConstant: 200),
            
            iconImageView.topAnchor.constraint(equalTo: topImageView.bottomAnchor, constant: 64),
            iconImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            iconImageView.heightAnchor.constraint(equalToConstant: 8),
            iconImageView.widthAnchor.constraint(equalToConstant: 27),
            
            powerLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 40),
            powerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: powerLabel.bottomAnchor, constant: 16),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }
    
    // MARK: - Bottom Button
    
    private func setupBottomButton() {
        okButton.setTitle("Go to Settings", for: .normal)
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
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func onOkTapped() {
        guard let wifiURL = URL(string: "App-Prefs:root=WIFI") else { return }
            
        if UIApplication.shared.canOpenURL(wifiURL) {
            UIApplication.shared.open(wifiURL, options: [:], completionHandler: nil)
        }
    }

    @objc private func appDidEnterForeground() {
        print("Returned from Settings or other background state.")
        self.navigationController?.popToRootViewController(animated: true)
        // You can perform any actions needed here
    }
    
    deinit {
            NotificationCenter.default.removeObserver(
                self,
                name: UIApplication.willEnterForegroundNotification,
                object: nil
            )
        }
}

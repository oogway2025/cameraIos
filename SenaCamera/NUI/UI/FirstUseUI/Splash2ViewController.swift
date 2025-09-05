import UIKit

class Splash2ViewController: UIViewController {
    private let splashImageView = UIImageView()
    private let logoImageView = UIImageView()

    private var connectCameraButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        
        setupConnectButton()
    }

    private func setupUI() {
        // Setup splash image
        splashImageView.image = UIImage(named: "splash_2")
        splashImageView.contentMode = .scaleAspectFill
        splashImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(splashImageView)

        NSLayoutConstraint.activate([
            splashImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            splashImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            splashImageView.topAnchor.constraint(equalTo: view.topAnchor),
            splashImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Setup logo
        logoImageView.image = UIImage(named: "logo") // Replace with your logo image name
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(logoImageView)

        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -180),
            logoImageView.widthAnchor.constraint(equalToConstant: 175),
            logoImageView.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func setupConnectButton() {
        connectCameraButton = AppButton(type: .default)
        connectCameraButton.setTitle("Connect Camera", for: .normal)
        connectCameraButton.addTarget(self, action: #selector(onConnectCameraTapped), for: .touchUpInside)

        view.addSubview(connectCameraButton)

        NSLayoutConstraint.activate([
            connectCameraButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            connectCameraButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            connectCameraButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            connectCameraButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    @objc private func onConnectCameraTapped() {
        goToPrivacyPage()
    }
    
    private func goToPrivacyPage() {
        performSegue(withIdentifier: "toPrivacy", sender: nil)
    }
    
    private func goToMainApp() {
        performSegue(withIdentifier: "toMain", sender: nil)
    }
}

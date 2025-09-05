import UIKit

class SplashViewController: UIViewController {
    private let splashImageView = UIImageView()
    private let logoImageView = UIImageView()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        fetchFirmware()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Start logo slightly lower for slide-up animation
        logoImageView.transform = CGAffineTransform(translationX: 0, y: 20)

        // Fade in + slide up
        UIView.animate(withDuration: 1.0, animations: {
            self.splashImageView.alpha = 1.0
            self.logoImageView.alpha = 1.0
            self.logoImageView.transform = .identity
        }) { _ in
            // Hold for 1 second, then fade out
            UIView.animate(withDuration: 1.0, delay: 1.0, options: [], animations: {
                self.splashImageView.alpha = 0.0
                self.logoImageView.alpha = 0.0
            }) { _ in
                self.goToMainApp()
            }
        }
    }

    private func setupUI() {
        // Setup splash image
        splashImageView.image = UIImage(named: "splash_1")
        splashImageView.contentMode = .scaleAspectFill
        splashImageView.translatesAutoresizingMaskIntoConstraints = false
        splashImageView.alpha = 0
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
        logoImageView.alpha = 0
        view.addSubview(logoImageView)

        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -80),
            logoImageView.widthAnchor.constraint(equalToConstant: 175),
            logoImageView.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func goToMainApp() {
        
        if AppUtility.hasAcceptedTerms {
            performSegue(withIdentifier: "toAllowApp", sender: nil)
        } else {
            performSegue(withIdentifier: "toSplash2", sender: nil)
        }
        
        
    }
    
    private func fetchFirmware() {
        AppUtility.firmwareManager.fetchXMLContent { [weak self] result in
            guard self != nil else { return }
            
            switch result {
            case .success(let packages):
                // Log all firmware packages
                print("Available firmware packages:")
                for package in packages {
                    print("URL: \(package.url), Size: \(package.size) bytes, Language: \(package.language ?? "Unknown")")
                }
                
            case .failure(let error):
                print("Failed to fetch firmware packages: \(error)")
                let alert = UIAlertController(title: "Warning", message: "Failed to access OTA server XML!", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self!.present(alert, animated: true)
            }
        }
    }
    
//    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
//        if segue.identifier == "toMain" {
//            segue.destination.modalPresentationStyle = .fullScreen
//        }
//    }
}

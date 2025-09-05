import UIKit

class PrivacyViewController: UIViewController {
    private var bottomButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        
        setupBottomButton()
    }

    private func setupUI() {
        
    }
    
    private func setupBottomButton() {
        bottomButton = UIButton(type: .system)
        bottomButton.translatesAutoresizingMaskIntoConstraints = false
        bottomButton.setTitle("Agree", for: .normal)
        bottomButton.titleLabel?.font = AppFonts.hB18
        bottomButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        bottomButton.backgroundColor = UIColor(named: "PrimaryDefault")
        bottomButton.layer.cornerRadius = 16
        bottomButton.addTarget(self, action: #selector(onBottomButtonTapped), for: .touchUpInside)

        view.addSubview(bottomButton)

        NSLayoutConstraint.activate([
            bottomButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottomButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -48),
            bottomButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    @objc private func onBottomButtonTapped() {
        
    }
    
    private func goToMainApp() {
        performSegue(withIdentifier: "toMain", sender: nil)
    }
}

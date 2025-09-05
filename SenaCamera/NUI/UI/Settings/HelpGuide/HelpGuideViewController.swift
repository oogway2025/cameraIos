import UIKit

class HelpGuideViewController: UIViewController {
    @IBOutlet weak var titleLabel: UILabel!

    public var firmwareManager: FirmwareManager = AppUtility.firmwareManager
    
    var selectedId = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        setupScrollableContent()
    }

    private func setupScrollableContent() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 24
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        // Add grouped sections
        stackView.addArrangedSubview(createGroup(items: ["User Guide", "Quick Guide", "Video Guide"]))
        stackView.addArrangedSubview(createGroup(items: ["Support", "Forum", "Mailing List"]))
        stackView.addArrangedSubview(createGroup(items: ["Terms of Use", "Privacy Policy"]))
        stackView.addArrangedSubview(createGroup(items: ["App Version"]))
    }

    private func createGroup(items: [String]) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "Gray850")
        container.layer.cornerRadius = 24

        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .fill
        stack.alignment = .fill
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        for (index, item) in items.enumerated() {
            let row = createRow(title: item, showDivider: index < items.count - 1)
            stack.addArrangedSubview(row)
        }

        return container
    }

    private func createRow(title: String, showDivider: Bool) -> UIView {
        let container = UIButton(type: .system)
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 96).isActive = true

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = AppFonts.bM16
        titleLabel.textColor = UIColor(named: "GrayWhite")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            titleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])

        if title == "App Version" {
            let versionLabel = UILabel()
            // versionLabel.text = "v\(AppUtility.appVersionString())" // Replace with your version method
            versionLabel.text = "v1.12.5" // Replace with your version method
            versionLabel.font = AppFonts.bM16
            versionLabel.textColor = UIColor(named: "Gray200")
            versionLabel.translatesAutoresizingMaskIntoConstraints = false

            container.addSubview(versionLabel)

            NSLayoutConstraint.activate([
                versionLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
                versionLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
            ])
        } else {
            let arrow = UIImageView()
            arrow.image = UIImage(named: "ic_common_arrow_right_nor")
            arrow.contentMode = .scaleAspectFit
            arrow.translatesAutoresizingMaskIntoConstraints = false

            container.addSubview(arrow)

            NSLayoutConstraint.activate([
                arrow.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
                arrow.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                arrow.widthAnchor.constraint(equalToConstant: 24),
                arrow.heightAnchor.constraint(equalToConstant: 24)
            ])
            
            container.addTarget(self, action: #selector(onItemTapped(_:)), for: .touchUpInside)
            container.accessibilityLabel = title  // Identify row tapped
        }

        if showDivider {
            let divider = UIView()
            divider.translatesAutoresizingMaskIntoConstraints = false
            divider.backgroundColor = UIColor(named: "Gray700")
            container.addSubview(divider)

            NSLayoutConstraint.activate([
                divider.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
                divider.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
                divider.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                divider.heightAnchor.constraint(equalToConstant: 1)
            ])
        }

        return container
    }


    @objc private func onItemTapped(_ sender: UIButton) {
        guard let label = sender.accessibilityLabel else { return }

        switch label {
        case "User Guide":
            selectedId = "userGuide"
            performSegue(withIdentifier: "toPDF", sender: nil)
            break
        case "Quick Guide":
            selectedId = "quickGuide"
            performSegue(withIdentifier: "toPDF", sender: nil)
            break
        case "Video Guide":
            selectedId = "videoGuide"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        case "Support":
            selectedId = "support"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        case "Forum":
            selectedId = "forum"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        case "Mailing List":
            selectedId = "profile"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        case "Terms of Use":
            selectedId = "termsOfUse"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        case "Privacy Policy":
            selectedId = "privacyPolicy"
            performSegue(withIdentifier: "toWebView", sender: nil)
            break
        default:
            break
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let items = firmwareManager.getHelpAndGuideItems()
        
        if segue.identifier == "toPDF",
           let pdfVC = segue.destination as? PDFViewController {
            
            if let matchedItem = items.first(where: { $0.id == selectedId }) {
                pdfVC.url = matchedItem.url
                pdfVC.titleString = matchedItem.title
            }
        } else if segue.identifier == "toWebView",
           let webVC = segue.destination as? WebViewController {
            if let matchedItem = items.first(where: { $0.id == selectedId }) {
                webVC.url = matchedItem.url
                webVC.titleString = matchedItem.title
            }
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

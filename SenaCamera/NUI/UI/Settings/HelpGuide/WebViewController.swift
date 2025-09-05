
import UIKit
import PDFKit
import WebKit

class WebViewController: UIViewController, WKNavigationDelegate {
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    
    private var loadingBarView: LoadingBarView!
    private var webView: WKWebView!
  
    var url = ""
    var titleString = ""
    
    private let checkNetworkView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear // or clear background if you prefer
        return view
    }()

    private let networkIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "img_not_network") // Replace with your actual asset name
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let networkMessageLabel: UILabel = {
        let label = UILabel()
        label.text = "Please check your network connection."
        label.font = AppFonts.bR18
        label.textColor = UIColor(named: "Gray200")
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        titleLabel.text = titleString
        
        setupWebView()
        setupNetworkErrorView()
        setupLoadingBar()
    }
    

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadingBarView.show()
        loadURL()
//        loadingBarView.show()
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
//            loadURL()
//        }
    }
    private func setupWebView() {
        guard URL(string: url) != nil else {
            print("❌ Invalid web URL")
            checkNetworkView.isHidden = false
            return
        }
        
        // Initialize web view
       webView = WKWebView()
       webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.backgroundColor = .clear
       view.addSubview(webView)

       // Constraints
       NSLayoutConstraint.activate([
           webView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
           webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
           webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
           webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
       ])

       // Load the web page
    }
    
    private func loadURL() {
        guard let url = URL(string: url) else {
            print("❌ Invalid web URL")
            checkNetworkView.isHidden = false
            loadingBarView.hide()
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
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
    
    private func setupNetworkErrorView() {
        view.addSubview(checkNetworkView)
        checkNetworkView.addSubview(networkIconImageView)
        checkNetworkView.addSubview(networkMessageLabel)

        NSLayoutConstraint.activate([
            checkNetworkView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            checkNetworkView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            checkNetworkView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            checkNetworkView.heightAnchor.constraint(equalToConstant: 170),

            networkIconImageView.centerXAnchor.constraint(equalTo: checkNetworkView.centerXAnchor),
            networkIconImageView.topAnchor.constraint(equalTo: checkNetworkView.topAnchor, constant: 0),
            networkIconImageView.heightAnchor.constraint(equalToConstant: 84),
            networkIconImageView.widthAnchor.constraint(equalToConstant: 84),

            networkMessageLabel.topAnchor.constraint(equalTo: networkIconImageView.bottomAnchor, constant: 32),
            networkMessageLabel.leadingAnchor.constraint(equalTo: checkNetworkView.leadingAnchor, constant: 16),
            networkMessageLabel.trailingAnchor.constraint(equalTo: checkNetworkView.trailingAnchor, constant: -16)
        ])

        checkNetworkView.isHidden = true
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        loadingBarView.show()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingBarView.hide()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadingBarView.hide()
        checkNetworkView.isHidden = false
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadingBarView.hide()
        checkNetworkView.isHidden = false
    }
}

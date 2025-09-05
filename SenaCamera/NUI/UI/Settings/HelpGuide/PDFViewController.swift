import UIKit
import PDFKit

class PDFViewController: UIViewController {
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    
    private var isSearchMode = false
    
    private var pdfView: PDFView!
    private var searchResults: [PDFSelection] = []
    private var currentResultIndex: Int = 0
    
    var url = ""
    var titleString = ""
    
    private let searchTextField: UITextField = {
        let tf = NoLeftPaddingTextField()
        tf.placeholder = "Search"
        tf.textAlignment = .left
        tf.textColor = UIColor(named: "GrayWhite")
        tf.backgroundColor = .clear
        tf.tintColor = UIColor(named: "Gray200") // Cursor color
        tf.borderStyle = .none
        tf.font = AppFonts.bR18
        tf.translatesAutoresizingMaskIntoConstraints = false

        return tf
    }()
    
    private let underlineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(named: "Gray200")
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let searchCountView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(named: "GrayBackground")
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let leftArrowImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "ic_common_back_nor"))
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let rightArrowImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "ic_common_next_nor"))
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let searchCountLabel: UILabel = {
        let label = UILabel()
        label.text = "0/0" // initial text
        label.font = AppFonts.bR16
        label.textColor = UIColor(named: "GrayWhite")
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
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
        
        setupNetworkErrorView()
        setupSearchTextField()
        setupPDFView()
        setupSearchCountView()
        
        
        leftArrowImageView.isUserInteractionEnabled = true
        rightArrowImageView.isUserInteractionEnabled = true

        let leftTap = UITapGestureRecognizer(target: self, action: #selector(didTapLeftArrow))
        leftArrowImageView.addGestureRecognizer(leftTap)

        let rightTap = UITapGestureRecognizer(target: self, action: #selector(didTapRightArrow))
        rightArrowImageView.addGestureRecognizer(rightTap)

    }

    private func setupSearchTextField() {
        view.addSubview(searchTextField)
        searchTextField.addSubview(underlineView)
        NSLayoutConstraint.activate([
            searchTextField.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 8),
            searchTextField.trailingAnchor.constraint(equalTo: searchButton.leadingAnchor, constant: -8),
            searchTextField.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            searchTextField.heightAnchor.constraint(equalToConstant: 40),
            underlineView.leadingAnchor.constraint(equalTo: searchTextField.leadingAnchor),
            underlineView.trailingAnchor.constraint(equalTo: searchTextField.trailingAnchor),
            underlineView.bottomAnchor.constraint(equalTo: searchTextField.bottomAnchor),
            underlineView.heightAnchor.constraint(equalToConstant: 1)
        ])
        
        searchTextField.isHidden = true // Hidden by default
    }
    
    private func setupPDFView() {
        guard let url = URL(string: url) else {
            print("❌ Invalid PDF URL")
            checkNetworkView.isHidden = false
            searchButton.isEnabled = false
            return
        }

        pdfView = PDFView()
        pdfView.translatesAutoresizingMaskIntoConstraints = false
        pdfView.autoScales = true
        view.addSubview(pdfView)

        NSLayoutConstraint.activate([
            pdfView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            pdfView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pdfView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pdfView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Load the document
        let task = URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data, let document = PDFDocument(data: data) {
                DispatchQueue.main.async { [self] in
                    pdfView.document = document
                    self.checkNetworkView.isHidden = true
                    self.searchButton.isEnabled = true
                }
            } else {
                print("❌ Failed to load PDF: \(error?.localizedDescription ?? "Unknown error")")
                self.checkNetworkView.isHidden = false
                self.searchButton.isEnabled = false
            }
        }
        task.resume()
    }

    private func setupSearchCountView() {
        view.addSubview(searchCountView)
        searchCountView.addSubview(leftArrowImageView)
        searchCountView.addSubview(searchCountLabel)
        searchCountView.addSubview(rightArrowImageView)

        NSLayoutConstraint.activate([
            // Position searchCountView below pdfView (which is last added subview)
            searchCountView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            searchCountView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            searchCountView.heightAnchor.constraint(equalToConstant: 48),
            searchCountView.widthAnchor.constraint(equalToConstant: 168),

            // Left arrow
            leftArrowImageView.leadingAnchor.constraint(equalTo: searchCountView.leadingAnchor, constant: 12),
            leftArrowImageView.centerYAnchor.constraint(equalTo: searchCountView.centerYAnchor),
            leftArrowImageView.widthAnchor.constraint(equalToConstant: 24),
            leftArrowImageView.heightAnchor.constraint(equalToConstant: 24),

            // Right arrow
            rightArrowImageView.trailingAnchor.constraint(equalTo: searchCountView.trailingAnchor, constant: -12),
            rightArrowImageView.centerYAnchor.constraint(equalTo: searchCountView.centerYAnchor),
            rightArrowImageView.widthAnchor.constraint(equalToConstant: 24),
            rightArrowImageView.heightAnchor.constraint(equalToConstant: 24),

            // Search count label
            searchCountLabel.leadingAnchor.constraint(equalTo: leftArrowImageView.trailingAnchor, constant: 4),
            searchCountLabel.trailingAnchor.constraint(equalTo: rightArrowImageView.leadingAnchor, constant: -4),
            searchCountLabel.centerYAnchor.constraint(equalTo: searchCountView.centerYAnchor)
        ])
        
        // Initially hidden, show only in search mode
        searchCountView.isHidden = true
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
    
    @IBAction func onSearch(_ sender: Any) {
        isSearchMode.toggle()
            
        titleLabel.isHidden = isSearchMode
        searchTextField.isHidden = !isSearchMode
        searchCountView.isHidden = !isSearchMode

        let iconName = isSearchMode ? "ic_common_close_nor" : "ic_common_search_nor"
        let icon = UIImage(named: iconName)
        searchButton.setImage(icon, for: .normal)
        
        if isSearchMode {
            searchTextField.becomeFirstResponder()
            searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        } else {
            searchTextField.resignFirstResponder()
            searchTextField.text = ""
            clearSearchResults()
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func searchTextChanged() {
        guard let searchText = searchTextField.text, !searchText.isEmpty else {
            clearSearchResults()
            return
        }
        performSearch(text: searchText)
    }
    
    private func performSearch(text: String) {
        guard let document = pdfView.document else { return }
        clearSearchResults()

        // Find all matches in the PDF document, case-insensitive
        searchResults = document.findString(text, withOptions: .caseInsensitive)

        if searchResults.isEmpty {
            updateSearchCount(current: 0, total: 0)
            disableNavigationButtons()
            return
        }

        currentResultIndex = 0
        updateSearchCount(current: 1, total: searchResults.count)
        highlightCurrentResult()
        updateNavigationButtons()
    }

    private func clearSearchResults() {
        searchResults.forEach { $0.color = .clear }
        searchResults.removeAll()
        currentResultIndex = 0
        updateSearchCount(current: 0, total: 0)
        disableNavigationButtons()
        pdfView.clearSelection()
    }

    private func highlightCurrentResult() {
        guard searchResults.indices.contains(currentResultIndex) else { return }
        let selection = searchResults[currentResultIndex]
        pdfView.setCurrentSelection(selection, animate: true)
        pdfView.highlightedSelections = [selection]
        pdfView.go(to: selection)
    }

    private func updateSearchCount(current: Int, total: Int) {
        searchCountLabel.text = "\(current)/\(total)"
        if (current == 0 && total == 0) {
            searchCountLabel.textColor = UIColor(named: "Gray400")
        } else {
            searchCountLabel.textColor = .white
        }
    }

    private func disableNavigationButtons() {
        leftArrowImageView.alpha = 0.3
        rightArrowImageView.alpha = 0.3
        leftArrowImageView.isUserInteractionEnabled = false
        rightArrowImageView.isUserInteractionEnabled = false
    }

    private func updateNavigationButtons() {
        // Enable/disable left arrow
        if currentResultIndex > 0 {
            leftArrowImageView.alpha = 1.0
            leftArrowImageView.isUserInteractionEnabled = true
        } else {
            leftArrowImageView.alpha = 0.3
            leftArrowImageView.isUserInteractionEnabled = false
        }

        // Enable/disable right arrow
        if currentResultIndex < searchResults.count - 1 {
            rightArrowImageView.alpha = 1.0
            rightArrowImageView.isUserInteractionEnabled = true
        } else {
            rightArrowImageView.alpha = 0.3
            rightArrowImageView.isUserInteractionEnabled = false
        }
    }

    @objc private func didTapLeftArrow() {
        guard currentResultIndex > 0 else { return }
        currentResultIndex -= 1
        updateSearchCount(current: currentResultIndex + 1, total: searchResults.count)
        highlightCurrentResult()
        updateNavigationButtons()
    }

    @objc private func didTapRightArrow() {
        guard currentResultIndex < searchResults.count - 1 else { return }
        currentResultIndex += 1
        updateSearchCount(current: currentResultIndex + 1, total: searchResults.count)
        highlightCurrentResult()
        updateNavigationButtons()
    }
}

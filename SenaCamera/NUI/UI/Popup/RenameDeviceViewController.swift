import UIKit

class NoLeftPaddingTextField: UITextField {
    // Adjust text area
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return adjustedRect(forBounds: bounds)
    }

    // Adjust editing area
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return adjustedRect(forBounds: bounds)
    }
    
    private func adjustedRect(forBounds bounds: CGRect) -> CGRect {
        let rightViewWidth = rightView?.frame.width ?? 0
        let rightPadding: CGFloat = rightViewWidth + 8  // 8pt margin between text and button
        
        return CGRect(
            x: bounds.origin.x,
            y: bounds.origin.y,
            width: bounds.width - rightPadding,
            height: bounds.height
        )
    }
    
    override func caretRect(for position: UITextPosition) -> CGRect {
        let originalRect = super.caretRect(for: position)
        let caretHeight: CGFloat = 18 // Desired caret height
        let textFieldHeight = self.bounds.height
        let yOffset = (textFieldHeight - caretHeight) / 2

        return CGRect(
            x: originalRect.origin.x,
            y: yOffset,
            width: originalRect.width,
            height: caretHeight
        )
    }
}


protocol RenameDeviceDelegate: AnyObject {
    func didRenameDevice(to newName: String, at indexPath: IndexPath)
}

class RenameDeviceViewController: UIViewController {
    weak var delegate: RenameDeviceDelegate?
    var indexPath: IndexPath!
    var currentName: String!

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Rename"
        label.font = AppFonts.hB20
        label.textColor = UIColor(named: "GrayWhite")
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let inputViewContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let nameTextField: UITextField = {
        let tf = NoLeftPaddingTextField()
        tf.placeholder = "Enter a name"
        tf.textAlignment = .left
        tf.textColor = UIColor(named: "GrayWhite")
        tf.backgroundColor = .clear
        tf.tintColor = UIColor(named: "PointOrange") // Cursor color
        tf.borderStyle = .none
        tf.font = AppFonts.bR18
        tf.translatesAutoresizingMaskIntoConstraints = false

        // Right icon (clear icon)
        let button = UIButton(type: .custom)
        let image = UIImage(named: "ic_common_input_clear_nor")?.withRenderingMode(.alwaysOriginal)
        button.setImage(image, for: .normal)
        button.frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        button.addTarget(self, action: #selector(clearTextField), for: .touchUpInside)

        // Add tap action
        tf.rightView = button
        tf.rightViewMode = .always

        return tf
    }()

    private let redUnderlineView: UIView = {
        let view = UIView()
        view.backgroundColor = .red
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = AppFonts.dR12
        label.textColor = UIColor(named: "Gray300")
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "0/18"
        return label
    }()
    
    private let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Cancel", for: .normal)
        button.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        button.backgroundColor = UIColor(named: "Gray700")
        button.layer.cornerRadius = 12
        button.titleLabel?.font = AppFonts.bB16
        return button
    }()

    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Done", for: .normal)
        button.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        button.backgroundColor = UIColor(named: "GrayWhite")
        button.layer.cornerRadius = 12
        button.titleLabel?.font = AppFonts.bB16
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "AlphaBlack70") ?? UIColor.black.withAlphaComponent(0.7)
        setupLayout()
        nameTextField.text = currentName
        countLabel.text = "\(currentName.count)/18"
        nameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        nameTextField.becomeFirstResponder()
    }
    
    private func setupLayout() {
        let dialogView = UIView()
        dialogView.backgroundColor = UIColor(named: "Gray900") ?? .darkGray
        dialogView.layer.cornerRadius = 20
        dialogView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner] // top left & right
        dialogView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(dialogView)
        dialogView.addSubview(titleLabel)
        dialogView.addSubview(inputViewContainer)
        inputViewContainer.addSubview(nameTextField)
        inputViewContainer.addSubview(redUnderlineView)
        inputViewContainer.addSubview(countLabel)
        dialogView.addSubview(cancelButton)
        dialogView.addSubview(saveButton)

        NSLayoutConstraint.activate([
            // Dialog positioning
            dialogView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            dialogView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dialogView.widthAnchor.constraint(equalTo: view.widthAnchor),
            dialogView.heightAnchor.constraint(equalToConstant: 280),

            // Title (72pt height)
            titleLabel.topAnchor.constraint(equalTo: dialogView.topAnchor),
            titleLabel.heightAnchor.constraint(equalToConstant: 72),
            titleLabel.centerXAnchor.constraint(equalTo: dialogView.centerXAnchor),

            // Input field (64pt height, 16pt below title)
            inputViewContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            inputViewContainer.leadingAnchor.constraint(equalTo: dialogView.leadingAnchor, constant: 32),
            inputViewContainer.trailingAnchor.constraint(equalTo: dialogView.trailingAnchor, constant: -32),
            inputViewContainer.heightAnchor.constraint(equalToConstant: 64),

            nameTextField.leadingAnchor.constraint(equalTo: inputViewContainer.leadingAnchor),
            nameTextField.trailingAnchor.constraint(equalTo: inputViewContainer.trailingAnchor),
            nameTextField.topAnchor.constraint(equalTo: inputViewContainer.topAnchor),
            // Make textfield height less than inputViewContainer to make space for underline
            nameTextField.heightAnchor.constraint(equalToConstant: 40),

            // redUnderlineView constraints
            redUnderlineView.leadingAnchor.constraint(equalTo: inputViewContainer.leadingAnchor),
            redUnderlineView.trailingAnchor.constraint(equalTo: inputViewContainer.trailingAnchor),
            redUnderlineView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 4),
            redUnderlineView.heightAnchor.constraint(equalToConstant: 2),
            
            countLabel.topAnchor.constraint(equalTo: redUnderlineView.bottomAnchor, constant: 4),
            countLabel.trailingAnchor.constraint(equalTo: inputViewContainer.trailingAnchor),
            countLabel.heightAnchor.constraint(equalToConstant: 16),

            // Cancel button (left)
            cancelButton.leadingAnchor.constraint(equalTo: dialogView.leadingAnchor, constant: 16),
            cancelButton.bottomAnchor.constraint(equalTo: dialogView.bottomAnchor, constant: -24),
            cancelButton.heightAnchor.constraint(equalToConstant: 56),

            // Save button (right)
            saveButton.trailingAnchor.constraint(equalTo: dialogView.trailingAnchor, constant: -16),
            saveButton.bottomAnchor.constraint(equalTo: dialogView.bottomAnchor, constant: -24),
            saveButton.heightAnchor.constraint(equalToConstant: 56),

            // Space between buttons
            cancelButton.trailingAnchor.constraint(equalTo: saveButton.leadingAnchor, constant: -8),

            // Equal widths
            cancelButton.widthAnchor.constraint(equalTo: saveButton.widthAnchor)
        ])
    }

    @objc private func cancelTapped() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func doneTapped() {
        guard let newName = nameTextField.text, !newName.isEmpty else { return }
        delegate?.didRenameDevice(to: newName, at: indexPath)
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func clearTextField() {
        nameTextField.text = ""
        textFieldDidChange()
    }
    
    @objc private func textFieldDidChange() {
        let count = nameTextField.text?.count ?? 0
        countLabel.text = "\(count)/18"
    }
}

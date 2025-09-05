import UIKit

class EditDeviceNameViewController: UIViewController {
    private let centerImageView = UIImageView()
    private let doneButton = AppButton(type: .default)
    var currentName: String = ""

    var onNameChanged: ((String) -> Void)?
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateUI()
        
        nameTextField.becomeFirstResponder()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChange(notification:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

    }

    private func setupUI() {
        view.backgroundColor = UIColor(named: "GrayBackground")
        // Static center view
        centerImageView.translatesAutoresizingMaskIntoConstraints = false
        centerImageView.image = UIImage(named: "img_device_prism2")
        centerImageView.contentMode = .scaleAspectFit
        view.addSubview(centerImageView)

        NSLayoutConstraint.activate([
            centerImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            centerImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            centerImageView.widthAnchor.constraint(equalToConstant: 200),
            centerImageView.heightAnchor.constraint(equalToConstant: 200)
        ])
        
        view.addSubview(inputViewContainer)
        inputViewContainer.addSubview(nameTextField)
        inputViewContainer.addSubview(redUnderlineView)
        inputViewContainer.addSubview(countLabel)
        // Retry Button
        doneButton.setTitle("Done", for: .normal)
        doneButton.addTarget(self, action: #selector(onNextTapped), for: .touchUpInside)
        doneButton.isEnabled = false
        view.addSubview(doneButton)

        NSLayoutConstraint.activate([
            // Input field (64pt height, 16pt below title)
            inputViewContainer.topAnchor.constraint(equalTo: centerImageView.bottomAnchor, constant: 0),
            inputViewContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            inputViewContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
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
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            doneButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),
            doneButton.heightAnchor.constraint(equalToConstant: 64)
        ])

    }

    private func updateUI() {
        nameTextField.text = currentName
        countLabel.text = "\(currentName.count)/18"
        nameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }
    
    @objc private func onNextTapped() {
        guard let newName = nameTextField.text else { return }

        dismiss(animated: true) {
            self.onNameChanged?(newName)
        }
    }
    
    @objc private func clearTextField() {
        nameTextField.text = ""
        textFieldDidChange()
    }
    
    @objc private func textFieldDidChange() {
        guard let text = nameTextField.text else {
            doneButton.isEnabled = false
            countLabel.text = "0/18"
            return
        }

        countLabel.text = "\(text.count)/18"

        // Enable button only if text is not empty and different from currentName
        doneButton.isEnabled = !text.trimmingCharacters(in: .whitespaces).isEmpty && text != currentName
    }
    
    @objc private func keyboardWillChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else { return }

        let bottomInset = 48.0
        let keyboardHeight = view.frame.height - keyboardFrame.origin.y
        let offset = max(keyboardHeight - bottomInset, 0) + 16

        UIView.animate(withDuration: duration) {
            // Move button container up/down
            self.doneButton.transform = CGAffineTransform(translationX: 0, y: -offset)
            
            self.view.layoutIfNeeded()
        }
    }
}

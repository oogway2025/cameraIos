import UIKit

class PasswordTextField: UIView {

    let textField = UITextField()
    var onTextChanged: ((String) -> Void)?
    private let toggleButton = UIButton(type: .custom)
    private var isPasswordVisible = false

    init(placeholder: String = "Enter a password") {
        super.init(frame: .zero)
        setupUI(placeholder: placeholder)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI(placeholder: String) {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = UIColor(named: "Gray800")
        layer.cornerRadius = 16
        layer.borderWidth = 1
        layer.borderColor = UIColor(named: "Gray500")?.cgColor
        heightAnchor.constraint(equalToConstant: 72).isActive = true

        // TextField
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.isSecureTextEntry = true
        textField.textColor = .white
        textField.tintColor = UIColor(named: "PointOrange")
        textField.font = AppFonts.bR16
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(named: "Gray400") ?? .lightGray]
        )

        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        // Toggle Button
        toggleButton.translatesAutoresizingMaskIntoConstraints = false
        toggleButton.setImage(UIImage(named: "ic_common_input_hide_nor"), for: .normal)
        toggleButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)

        addSubview(textField)
        addSubview(toggleButton)

        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            textField.centerYAnchor.constraint(equalTo: centerYAnchor),
            textField.trailingAnchor.constraint(equalTo: toggleButton.leadingAnchor),
            textField.heightAnchor.constraint(equalToConstant: 24),

            toggleButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            toggleButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            toggleButton.widthAnchor.constraint(equalToConstant: 40),
            toggleButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }

    @objc private func textFieldDidChange() {
        onTextChanged?(textField.text ?? "")
    }
    
    @objc private func togglePasswordVisibility() {
        isPasswordVisible.toggle()
        textField.isSecureTextEntry = !isPasswordVisible
        let imageName = isPasswordVisible ? "ic_common_input_show_nor" : "ic_common_input_hide_nor"
        toggleButton.setImage(UIImage(named: imageName), for: .normal)
    }
}

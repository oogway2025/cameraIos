import UIKit

class MainTopBar: UIView {
    
    private let backButton = UIButton()
    private let titleLabel = UILabel()
    
    var onBackTapped: (() -> Void)?
    
    init(title: String) {
        super.init(frame: .zero)
        setupView(title: title)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(title: "")
    }
    
    private func setupView(title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        addSubview(backButton)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = AppFonts.hB20
        titleLabel.textAlignment = .center
        addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 44),
            
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    @objc private func backTapped() {
        onBackTapped?()
    }
    
    func setTitle(_ text: String) {
        titleLabel.text = text
    }
}

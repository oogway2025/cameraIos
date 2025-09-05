import UIKit

class SettingsItemCell: UITableViewCell {
    static let identifier = "SettingsItemCell"

    let leftIcon = UIImageView()
    let titleLabel = UILabel()
    let rightIcon = UIImageView()

    private let updateButton = UIButton(type: .system)
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        backgroundColor = .clear

        leftIcon.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        rightIcon.translatesAutoresizingMaskIntoConstraints = false
        updateButton.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = AppFonts.bR18
        titleLabel.textColor = UIColor(named: "GrayWhite")

        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightIcon)
        contentView.addSubview(updateButton)
        // leftIcon.backgroundColor = .red

        NSLayoutConstraint.activate([
            leftIcon.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            leftIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            leftIcon.widthAnchor.constraint(equalToConstant: 40),
            leftIcon.heightAnchor.constraint(equalToConstant: 40),

            titleLabel.leadingAnchor.constraint(equalTo: leftIcon.trailingAnchor, constant: 8),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            rightIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            rightIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            rightIcon.widthAnchor.constraint(equalToConstant: 24),
            rightIcon.heightAnchor.constraint(equalToConstant: 24),

            updateButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            updateButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            updateButton.heightAnchor.constraint(equalToConstant: 32)
        ])

        // Style the update button
        updateButton.setTitleColor(.white, for: .normal)
        updateButton.backgroundColor = UIColor(named: "PointOrange")
        updateButton.titleLabel?.font = AppFonts.bR14
        updateButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        updateButton.layer.cornerRadius = 8

        // Hide button by default
        updateButton.isHidden = true
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        updateButton.isHidden = true
        rightIcon.isHidden = false

        // Reset tint colors and text color to default if needed
        leftIcon.tintColor = UIColor(named: "GrayWhite")
        titleLabel.textColor = UIColor(named: "GrayWhite")
        rightIcon.tintColor = UIColor(named: "GrayWhite")
    }
    
    func setUpdateButton(leftImage: UIImage?, title: String, buttonTitle: String) {
        leftIcon.image = leftImage?.withRenderingMode(.alwaysTemplate)
        titleLabel.text = title
        updateButton.setTitle(buttonTitle, for: .normal)

        rightIcon.isHidden = true
        updateButton.isHidden = false

        if !AppUtility.isConnected() {
            leftIcon.tintColor = UIColor(named: "Gray400")
            rightIcon.tintColor = UIColor(named: "Gray400")
            titleLabel.textColor = UIColor(named: "Gray400")
            updateButton.backgroundColor = UIColor(named: "Gray400")
        } else {
            leftIcon.tintColor = UIColor(named: "GrayWhite") // or your normal state color
            titleLabel.textColor = UIColor(named: "GrayWhite")
            rightIcon.tintColor = UIColor(named: "GrayWhite")
            updateButton.backgroundColor = UIColor(named: "PointOrange")
        }
    }

    func configure(leftImage: UIImage?, title: String, rightImage: UIImage?) {
        leftIcon.image = leftImage?.withRenderingMode(.alwaysTemplate)
        titleLabel.text = title
        rightIcon.image = rightImage?.withRenderingMode(.alwaysTemplate)

        rightIcon.isHidden = false
        updateButton.isHidden = true
        
        if !AppUtility.isConnected() && (title == "Device Settings" || title == "Firmware Update") {
            leftIcon.tintColor = UIColor(named: "Gray400")
            rightIcon.tintColor = UIColor(named: "Gray400")
            titleLabel.textColor = UIColor(named: "Gray400")
        } else {
            leftIcon.tintColor = UIColor(named: "GrayWhite") // or your normal state color
            titleLabel.textColor = UIColor(named: "GrayWhite")
            rightIcon.tintColor = UIColor(named: "GrayWhite")
        }
    }
}

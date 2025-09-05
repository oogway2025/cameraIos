import UIKit

class DefaultDeviceCell: UITableViewCell {
    static let identifier = "DefaultDeviceCell"

    private let deviceImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let deviceNameLabel: UILabel = {
        let label = UILabel()
        label.font = AppFonts.hB18
        label.textColor = UIColor(named: "GrayWhite") ?? .black
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statusIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = AppFonts.bR16
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statusStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
        setupUI()
    }

    private func setupUI() {
        contentView.backgroundColor = UIColor(named: "Gray800")
        contentView.layer.cornerRadius = 0
        contentView.layer.masksToBounds = true

        statusStackView.addArrangedSubview(statusIconView)
        statusStackView.addArrangedSubview(statusLabel)

        let infoStackView = UIStackView(arrangedSubviews: [deviceNameLabel, statusStackView])
        infoStackView.axis = .vertical
        infoStackView.spacing = 4
        infoStackView.alignment = .leading
        infoStackView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(deviceImageView)
        contentView.addSubview(infoStackView)

        NSLayoutConstraint.activate([
            deviceImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            deviceImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            deviceImageView.widthAnchor.constraint(equalToConstant: 76),
            deviceImageView.heightAnchor.constraint(equalToConstant: 76),

            infoStackView.leadingAnchor.constraint(equalTo: deviceImageView.trailingAnchor, constant: 12),
            infoStackView.centerYAnchor.constraint(equalTo: deviceImageView.centerYAnchor),
            infoStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),

            statusIconView.widthAnchor.constraint(equalToConstant: 24),
            statusIconView.heightAnchor.constraint(equalToConstant: 24)
        ])
    }


    func configure(with deviceName: String, isConnected: Bool, imageName: String) {
        deviceNameLabel.text = deviceName
        deviceImageView.image = UIImage(named: imageName)
        if isConnected {
            statusIconView.image = UIImage(named: "ic_home_connected")
            statusLabel.text = "Connected"
            statusLabel.textColor = UIColor(named: "PrimaryDefault")
        } else {
            statusIconView.image = UIImage(named: "ic_home_disconnected")
            statusLabel.text = "Not Connected"
            statusLabel.textColor = UIColor(named: "Gray400")
        }
    }

    func setSelectedState(_ selected: Bool) {
        contentView.backgroundColor = selected ? UIColor(named: "Gray850") : UIColor(named: "Gray800")
    }
    
    func applyRoundedCorners(indexPath: IndexPath, totalRows: Int) {
        var maskedCorners: CACornerMask = []

        if indexPath.row == 0 {
            maskedCorners.insert(.layerMinXMinYCorner)
            maskedCorners.insert(.layerMaxXMinYCorner)
        }
        if indexPath.row == totalRows - 1 {
            maskedCorners.insert(.layerMinXMaxYCorner)
            maskedCorners.insert(.layerMaxXMaxYCorner)
        }

        contentView.layer.cornerRadius = maskedCorners.isEmpty ? 0 : 24
        contentView.layer.maskedCorners = maskedCorners
    }
}

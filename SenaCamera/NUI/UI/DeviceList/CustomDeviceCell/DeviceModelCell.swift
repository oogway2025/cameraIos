import UIKit

class DeviceModelCell: UITableViewCell {
    static let identifier = "DeviceModelCell"

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(named: "Gray800")
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = AppFonts.hB20
        label.textColor = UIColor(named: "GrayWhite")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let subLabel: UILabel = {
        let label = UILabel()
        label.font = AppFonts.bR16
        label.textColor = UIColor(named: "Gray300")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let deviceImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let labelsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public
    func configure(with name: String, subLabel: String, imageName: String) {
        nameLabel.text = name
        self.subLabel.text = subLabel
        deviceImageView.image = UIImage(named: imageName)
    }

    // MARK: - Layout
    private func setupLayout() {
        labelsStackView.addArrangedSubview(nameLabel)
        labelsStackView.addArrangedSubview(subLabel)

        containerView.addSubview(labelsStackView)
        containerView.addSubview(deviceImageView)
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            labelsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 24),
            labelsStackView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),

            deviceImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            deviceImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            deviceImageView.widthAnchor.constraint(equalToConstant: 120),
            deviceImageView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }
}

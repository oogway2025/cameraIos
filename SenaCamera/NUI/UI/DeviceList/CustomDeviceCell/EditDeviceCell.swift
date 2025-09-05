import UIKit

protocol EditDeviceCellDelegate: AnyObject {
    func editItemTapped(on cell: EditDeviceCell)
    func deleteItemTapped(on cell: EditDeviceCell)
}

class EditDeviceCell: UITableViewCell {
    static let identifier = "EditDeviceCell"
    weak var delegate: EditDeviceCellDelegate?

    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()

    private let outerRoundRect: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "PrimaryDefault")
        view.layer.cornerRadius = 24
        view.clipsToBounds = true
        return view
    }()

    private let innerRoundRect: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "Gray800")
        view.layer.cornerRadius = 24
        view.clipsToBounds = true
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = AppFonts.hB18
        label.textColor = UIColor(named: "GrayWhite")
        label.numberOfLines = 0 // ✅ Allow multiple lines
        label.lineBreakMode = .byCharWrapping
        return label
    }()

    private let editIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "ic_common_edit_nor")?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
        imageView.tintColor = UIColor(named: "GrayWhite")
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    private let deleteIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "ic_home_delete_nor")?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
        imageView.tintColor = UIColor.black
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        setupViews()
        setupActions()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupActions() {
        let editTap = UITapGestureRecognizer(target: self, action: #selector(editTapped))
        editIcon.addGestureRecognizer(editTap)

        let deleteTap = UITapGestureRecognizer(target: self, action: #selector(deleteTapped))
        deleteIcon.addGestureRecognizer(deleteTap)
    }

    @objc private func editTapped() {
        delegate?.editItemTapped(on: self)
    }

    @objc private func deleteTapped() {
        delegate?.deleteItemTapped(on: self)
    }

    private func setupViews() {
        contentView.addSubview(iconImageView)
        contentView.addSubview(outerRoundRect)
        outerRoundRect.addSubview(innerRoundRect)
        outerRoundRect.addSubview(deleteIcon)
        innerRoundRect.addSubview(nameLabel)
        innerRoundRect.addSubview(editIcon)

        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 40),
            iconImageView.heightAnchor.constraint(equalToConstant: 40),

            outerRoundRect.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            outerRoundRect.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            outerRoundRect.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            outerRoundRect.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            innerRoundRect.leadingAnchor.constraint(equalTo: outerRoundRect.leadingAnchor, constant: -1),
            innerRoundRect.topAnchor.constraint(equalTo: outerRoundRect.topAnchor, constant: -1),
            innerRoundRect.bottomAnchor.constraint(equalTo: outerRoundRect.bottomAnchor, constant: 1),
            innerRoundRect.widthAnchor.constraint(equalTo: outerRoundRect.widthAnchor, multiplier: 0.85),

            nameLabel.leadingAnchor.constraint(equalTo: innerRoundRect.leadingAnchor, constant: 24),
            nameLabel.trailingAnchor.constraint(equalTo: editIcon.leadingAnchor, constant: -8),
            nameLabel.centerYAnchor.constraint(equalTo: innerRoundRect.centerYAnchor),

            editIcon.trailingAnchor.constraint(equalTo: innerRoundRect.trailingAnchor, constant: -8),
            editIcon.centerYAnchor.constraint(equalTo: innerRoundRect.centerYAnchor),
            editIcon.widthAnchor.constraint(equalToConstant: 40),
            editIcon.heightAnchor.constraint(equalToConstant: 40),

            deleteIcon.trailingAnchor.constraint(equalTo: outerRoundRect.trailingAnchor, constant: -4),
            deleteIcon.centerYAnchor.constraint(equalTo: outerRoundRect.centerYAnchor),
            deleteIcon.widthAnchor.constraint(equalToConstant: 40),
            deleteIcon.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    func configure(device: Device) {
        iconImageView.image = UIImage(named: "ic_home_reorder_nor")
        nameLabel.text = device.name
    }
}

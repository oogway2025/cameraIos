import UIKit

class SelectionCell: UITableViewCell {

    private let titleLabel = UILabel()
    private let checkImageView = UIImageView()
    private let divider = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = UIColor(named: "Gray850")
        selectionStyle = .none

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFonts.bR18
        titleLabel.textColor = .white

        checkImageView.translatesAutoresizingMaskIntoConstraints = false
        checkImageView.image = UIImage(named: "ic_common_checkbox_on_40") // your selected icon
        checkImageView.contentMode = .scaleAspectFit
        checkImageView.isHidden = true

        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor.white.withAlphaComponent(0.05)

        contentView.addSubview(titleLabel)
        contentView.addSubview(checkImageView)
        contentView.addSubview(divider)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            checkImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            checkImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkImageView.widthAnchor.constraint(equalToConstant: 40),
            checkImageView.heightAnchor.constraint(equalToConstant: 40),

            divider.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            divider.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    func configure(language: String, isSelected: Bool) {
        titleLabel.text = language
        checkImageView.isHidden = !isSelected
    }
}

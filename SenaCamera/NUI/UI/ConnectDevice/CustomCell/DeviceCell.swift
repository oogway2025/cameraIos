class DeviceCell: UITableViewCell {

    private let bgView = UIView()
    private let deviceImageView = UIImageView()
    private let nameLabel = UILabel()
    private let uuidLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none

        bgView.translatesAutoresizingMaskIntoConstraints = false
        bgView.backgroundColor = UIColor(named: "Gray800")
        bgView.layer.cornerRadius = 20
        contentView.addSubview(bgView)

        NSLayoutConstraint.activate([
            bgView.topAnchor.constraint(equalTo: contentView.topAnchor),
            bgView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            bgView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        deviceImageView.translatesAutoresizingMaskIntoConstraints = false
        deviceImageView.contentMode = .scaleAspectFit
        deviceImageView.clipsToBounds = true
        bgView.addSubview(deviceImageView)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = AppFonts.bM20
        nameLabel.textColor = .white
        uuidLabel.translatesAutoresizingMaskIntoConstraints = false
        uuidLabel.font = AppFonts.bR16
        uuidLabel.textColor = UIColor(named: "Gray300")

        let rightStack = UIStackView(arrangedSubviews: [nameLabel, uuidLabel])
        rightStack.axis = .vertical
        rightStack.spacing = 6
        rightStack.translatesAutoresizingMaskIntoConstraints = false

        bgView.addSubview(rightStack)

        NSLayoutConstraint.activate([
            deviceImageView.leadingAnchor.constraint(equalTo: bgView.leadingAnchor, constant: 16),
            deviceImageView.centerYAnchor.constraint(equalTo: bgView.centerYAnchor),
            deviceImageView.widthAnchor.constraint(equalToConstant: 90),
            deviceImageView.heightAnchor.constraint(equalToConstant: 90),

            rightStack.leadingAnchor.constraint(equalTo: deviceImageView.trailingAnchor, constant: 16),
            rightStack.trailingAnchor.constraint(equalTo: bgView.trailingAnchor, constant: -24),
            rightStack.centerYAnchor.constraint(equalTo: bgView.centerYAnchor)
        ])
    }

    func configure(with device: SearchDevice) {
        nameLabel.text = device.name
//        let uuid = device.uuid
//        if uuid.count >= 4 {
//            let lastFour = uuid.suffix(4)
//            uuidLabel.text = "B/D: ********\(lastFour)"
//        } else {
//            uuidLabel.text = "B/D: \(uuid)" // Fallback for short UUIDs
//        }
        uuidLabel.text = "B/D: \(device.serial)"
        deviceImageView.image = device.image ?? UIImage(named: "img_device_prism2")
    }
}

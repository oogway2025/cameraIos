class MediaItemCell: UICollectionViewCell {
    private let thumnailImageView = UIImageView()
    private let downloadIconView = UIImageView()
    private let mediaIconView = UIImageView()
    private let durationLabel = UILabel()
    private let selectedIconView = UIImageView()
    private let fadeView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.addSubview(thumnailImageView)
        contentView.addSubview(downloadIconView)
        contentView.addSubview(mediaIconView)
        contentView.addSubview(durationLabel)
        contentView.addSubview(selectedIconView)

        thumnailImageView.translatesAutoresizingMaskIntoConstraints = false
        downloadIconView.translatesAutoresizingMaskIntoConstraints = false
        mediaIconView.translatesAutoresizingMaskIntoConstraints = false
        durationLabel.translatesAutoresizingMaskIntoConstraints = false

        thumnailImageView.contentMode = .scaleAspectFill
        thumnailImageView.clipsToBounds = true
        durationLabel.font = AppFonts.nSB14
        durationLabel.textColor = .white

        downloadIconView.image = UIImage(named: "ic_media_down_complete")
        
        selectedIconView.translatesAutoresizingMaskIntoConstraints = false
        selectedIconView.image = UIImage(named: "ic_media_checkbox_on_24")
        selectedIconView.tintColor = UIColor(named: "PrimaryDefault")
        selectedIconView.isHidden = true // Hidden by default

        NSLayoutConstraint.activate([
            thumnailImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            thumnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            thumnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            thumnailImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            downloadIconView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            downloadIconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            downloadIconView.widthAnchor.constraint(equalToConstant: 16),
            downloadIconView.heightAnchor.constraint(equalToConstant: 16),
            
            mediaIconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            mediaIconView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            mediaIconView.widthAnchor.constraint(equalToConstant: 16),
            mediaIconView.heightAnchor.constraint(equalToConstant: 16),

            durationLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            durationLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            selectedIconView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            selectedIconView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            selectedIconView.widthAnchor.constraint(equalToConstant: 24),
            selectedIconView.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        let fadeHeight: CGFloat = 32
        
        fadeView.frame = CGRect(x: 0, y: contentView.bounds.height - 32, width: contentView.bounds.width, height: fadeHeight)
        let bottomGradient = CAGradientLayer()
        bottomGradient.frame = fadeView.bounds
        bottomGradient.colors = [UIColor.white.withAlphaComponent(0).cgColor,
                                 UIColor.white.withAlphaComponent(0.2).cgColor]
        bottomGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bottomGradient.endPoint = CGPoint(x: 0.5, y: 1)
        fadeView.layer.mask = bottomGradient
        fadeView.isUserInteractionEnabled = false
        fadeView.backgroundColor = UIColor(named: "GrayBackground")
        contentView.addSubview(fadeView) // Add on top of collectionView
    }

    func configure(with item: MediaItem, isEditing: Bool, isDevice: Bool) {
        thumnailImageView.image = item.image
        mediaIconView.image = item.icon
        durationLabel.text = item.duration
        downloadIconView.isHidden = !item.downloaded! || !isDevice
        selectedIconView.isHidden = !isEditing
        selectedIconView.image = UIImage(named: item.isSelected ? "ic_media_checkbox_on_24" : "ic_media_checkbox_off_bk_24")
    }
}

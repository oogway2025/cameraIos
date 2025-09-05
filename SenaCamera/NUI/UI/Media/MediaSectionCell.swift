class MediaSectionCell: UITableViewCell {
    private let headerLabel = UILabel()
    private let mediaCountLabel = UILabel()
    private let selectIcon = UIImageView(image: UIImage(named: "ic_media_checkbox_on_24"))
    private let collectionView: UICollectionView
    private var items: [MediaItem] = []
    private var collectionViewHeightConstraint: NSLayoutConstraint?
    private var headerStack: UIStackView
    private var cellWidth: CGFloat = 414 // Store the target width

    private var onSelectionChanged: (([MediaItem]) -> Void)?
    private var onClickedItem: ((MediaItem) -> Void)?
    private var isConfigured = false
    private var isReloading = false
    private var isEditingItem = false
    private var isDevice = true
    
    private lazy var selectIconTapGesture: UITapGestureRecognizer = { // Store gesture for enabling/disabling
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapSelectIcon))
        return tap
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 6
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        headerStack = UIStackView(arrangedSubviews: [selectIcon, headerLabel, UIView(), mediaCountLabel])

        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        selectionStyle = .none

        headerLabel.font = AppFonts.bR16
        mediaCountLabel.font = AppFonts.bR14
        headerLabel.textColor = UIColor(named: "Gray100")
        mediaCountLabel.textColor = UIColor(named: "Gray100")
        selectIcon.tintColor = UIColor(named: "PrimaryDefault")

        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center
        headerStack.distribution = .fill
        headerStack.backgroundColor = .clear

        selectIcon.isUserInteractionEnabled = true
        selectIcon.addGestureRecognizer(selectIconTapGesture)
        
        contentView.addSubview(headerStack)
        contentView.addSubview(collectionView)
        contentView.backgroundColor = UIColor(named: "GrayBackground")

        headerStack.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(MediaItemCell.self, forCellWithReuseIdentifier: "MediaItemCell")
        collectionView.isScrollEnabled = false
        collectionView.isUserInteractionEnabled = false

        let headerStackHeightConstraint = headerStack.heightAnchor.constraint(equalToConstant: 24)
        headerStackHeightConstraint.priority = .defaultHigh
    
        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 32),
            headerStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            headerStackHeightConstraint,

            collectionView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: 0)
        ])

        collectionViewHeightConstraint = collectionView.heightAnchor.constraint(equalToConstant: 0)
        collectionViewHeightConstraint?.priority = .defaultHigh
        collectionViewHeightConstraint?.isActive = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            print("Using updated MediaSectionCell")
            print("ContentView width in setupUI: \(self.contentView.bounds.width)")
            print("CollectionView width in setupUI: \(self.collectionView.bounds.width)")
        }
    }
    
    @objc private func didTapSelectIcon() {
        let allSelected = items.allSatisfy { $0.isSelected }
        items = items.map {
            var item = $0
            item.isSelected = !allSelected // Toggle all to selected or deselected
            return item
        }
        updateSelectIcon()
        collectionView.reloadData()
        onSelectionChanged?(items)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        items = []
        isConfigured = false
        isReloading = false
        isEditingItem = false
        collectionViewHeightConstraint?.constant = 0
        onSelectionChanged = nil
        onClickedItem = nil // Clear new callback
        collectionView.isUserInteractionEnabled = true
        updateSelectIcon()
        updateCollectionViewHeight(width: cellWidth)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        collectionView.layoutIfNeeded()
        if !items.isEmpty {
            updateCollectionViewHeight(width: cellWidth)
        }
    }

    func configure(with section: MediaSection, isEditing: Bool, isDevice:Bool, onSelectionChanged: (([MediaItem]) -> Void)? = nil, onClickedItem: ((MediaItem) -> Void)? = nil) {
        let sectionDate = section.date
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: Date())
        print("compare date \(sectionDate) \(todayString)")
        headerLabel.text = sectionDate == todayString ? "Today" : sectionDate
        mediaCountLabel.text = "\(section.items.count)"
        self.items = section.items
        self.onSelectionChanged = onSelectionChanged
        self.onClickedItem = onClickedItem
        self.isEditingItem = isEditing
        self.selectIcon.isHidden = !isEditing
        self.isDevice = isDevice
        isConfigured = true
        isReloading = true
        updateSelectIcon()
        collectionView.reloadData()
        
        DispatchQueue.main.async {
            self.collectionView.isUserInteractionEnabled = true
            self.selectIconTapGesture.isEnabled = isEditing
            self.contentView.setNeedsLayout()
            self.updateCollectionViewHeight(width: self.cellWidth)
            self.isReloading = false
            print("Configured cell with \(self.items.count) items")
        }
    }

    private func updateSelectIcon() {
        let allSelected = items.allSatisfy { $0.isSelected }
        // let noneSelected = items.allSatisfy { !$0.isSelected }
        selectIcon.image = UIImage(named: allSelected ? "ic_media_checkbox_on_24" : "ic_media_checkbox_off_wh_24")
    }

    private func updateCollectionViewHeight(width: CGFloat) {
        guard let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }

        collectionView.layoutIfNeeded()

        let itemsCount = items.count
        let itemsPerRow = 3
        let rows = Int(ceil(Double(itemsCount) / Double(itemsPerRow)))

        let totalSpacing = layout.minimumInteritemSpacing * CGFloat(itemsPerRow - 1)
        let totalWidth = width

        let itemWidth = (totalWidth - totalSpacing) / CGFloat(itemsPerRow)
        let itemHeight = itemWidth // Square items

        let totalHeight = CGFloat(rows) * itemHeight + CGFloat(max(0, rows - 1)) * layout.minimumLineSpacing
        collectionViewHeightConstraint?.constant = totalHeight
    }

    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        cellWidth = targetSize.width // Store target width
        updateCollectionViewHeight(width: targetSize.width)
        contentView.setNeedsLayout()
        let totalHeight = 32 + 24 + 12 + (collectionViewHeightConstraint?.constant ?? 0)

        return CGSize(width: targetSize.width, height: totalHeight)
    }
}

extension MediaSectionCell: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("Collection view numberOfItemsInSection: \(items.count)")
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let item = items[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MediaItemCell", for: indexPath) as! MediaItemCell
        cell.configure(with: item, isEditing: isEditingItem, isDevice: isDevice)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard let layout = collectionViewLayout as? UICollectionViewFlowLayout else {
            return CGSize(width: 100, height: 100)
        }

        // collectionView.layoutIfNeeded()
        let itemsPerRow = 3
        let totalSpacing = layout.minimumInteritemSpacing * CGFloat(itemsPerRow - 1)
        let totalWidth = cellWidth // Use stored target width
        let width = (totalWidth - totalSpacing) / CGFloat(itemsPerRow)
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard isConfigured, !isReloading, indexPath.item < items.count else {
            print("Selection ignored: cell not configured or invalid index \(indexPath.item)")
            return
        }
        
        guard collectionView.numberOfItems(inSection: 0) == items.count else {
            print("Selection ignored: collection view data source mismatch, expected \(items.count), got \(collectionView.numberOfItems(inSection: 0))")
            return
        }
        
        var item = items[indexPath.item]
        if isEditingItem {
            item.isSelected.toggle()
            items[indexPath.item] = item
            updateSelectIcon()
            // collectionView.isUserInteractionEnabled = false
            DispatchQueue.main.async {
                collectionView.reloadItems(at: [indexPath])
                // collectionView.isUserInteractionEnabled = self.isEditingItem
                print("Reloaded item at index \(indexPath.item)")
            }
            onSelectionChanged?(items)
            print("Selected item at index \(indexPath.item), isSelected: \(item.isSelected)")
        } else {
            onClickedItem?(item)
            print("Non-editing mode: Clicked item at index \(indexPath.item)")
        }
    }
}

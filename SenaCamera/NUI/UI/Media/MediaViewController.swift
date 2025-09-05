// SettingsViewController.swift
import UIKit
import Photos
import PhotosUI

struct MediaItem {
    let image: UIImage?
    let icon: UIImage?
    let duration: String?
    let url: URL?
    let fileName: String?
    var downloaded: Bool?
    var isSelected: Bool
    let index: Int
}

struct LocalMediaItem {
    let media: Any // UIImage for images, AVURLAsset for videos
    let url: URL?
    let creationDate: Date?
    let isVideo: Bool
    let duration: String?
}

struct MediaSection {
    let date: String
    let items: [MediaItem]
}

class MediaViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var labelTitle: UILabel!
    @IBOutlet weak var btnSelect: UIButton!

    private var isDeviceSelected = true
    private var isEditingMedia = false
    private let tabContainer = UIView()
    private let deviceTabLabel = UILabel()
    private let storageTabLabel = UILabel()
    private var underlineView = UIView()
    private var underlineLeadingConstraint: NSLayoutConstraint?
    private var mediaSections: [MediaSection] = []
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let bottomView = UIView() // New bottom view
    private var tableViewBottomConstraint: NSLayoutConstraint! // Store table view constraint
    private var bottomLeadingAnchorConstraint: NSLayoutConstraint! // Store table view constraint
    private var bottomTrailingAnchorConstraint: NSLayoutConstraint! // Store table view constraint
    
    private var saveStack: UIStackView = UIStackView()
    private var horizontalStack: UIStackView = UIStackView()
    
    private var loadingBarView: LoadingBarView!
    
    var isConnected: Bool = true
    var mediaWrapper: MediaWrapper!
    
    private let noContentLabel = UILabel()
    private let noContentIcon = UIImageView()
    private let allowAccessButton = UIButton(type: .system)
    
    private let imageCache = NSCache<NSString, UIImage>()

    private var totalItems: Int {
        mediaSections.flatMap { $0.items }.count
    }
    private var selectedItems: Int {
        mediaSections.flatMap { $0.items }.filter { $0.isSelected }.count
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        labelTitle.font = AppFonts.hB20
        btnSelect.titleLabel?.font = AppFonts.hB16
        btnSelect.contentHorizontalAlignment = .right
        btnSelect.setTitle("Select", for: .normal)
        btnBack.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
        
        isConnected = AppUtility.isConnected()
        isDeviceSelected = isConnected

        updateTitleLabel()
        
        imageCache.countLimit = 100
        imageCache.totalCostLimit = 50 * 1024 * 1024
        
        setupTabs()
        setupTableView()
        setupBottomView()
        setupNoContentUI()
        setupLoadingBar()
        bottomView.isHidden = true
        updateTabUI()
        // Ensure initial UI state
        tableView.isHidden = false
        noContentLabel.isHidden = true
        allowAccessButton.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if isConnected {
            mediaWrapper = MediaWrapper()
            if (isDeviceSelected) {
                loadDeviceMediaData()
            } else {
                loadStorageMediaData()
            }
        } else {
            loadStorageMediaData()
        }
    }

    private func loadDeviceMediaData() {
        loadingBarView.show()
        
        DispatchQueue.main.async {
            self.mediaWrapper.updateAllGallery(completion: {
                DispatchQueue.main.async { [self] in
                    var sectionsByDate: [String: [MediaItem]] = [:]
                    
                    let totalFileCount = self.mediaWrapper.getTotalFileCount()
                    
                    if totalFileCount == 0 {
                        mediaSections.removeAll()
                        tableView.isHidden = true
                        noContentLabel.isHidden = false
                        noContentLabel.text = "No device media available"
                        allowAccessButton.isHidden = true // No permission button for device
                        tableView.reloadData()
                        loadingBarView.hide()
                        return
                    }
                    
                    tableView.isHidden = false
                    noContentLabel.isHidden = true
                    allowAccessButton.isHidden = true
                    
                    let inputFormatter = DateFormatter()
                    inputFormatter.dateFormat = "yyyyMMdd'T'HHmmss"
                    inputFormatter.locale = Locale(identifier: "en_US_POSIX")
                    
                    let outputFormatter = DateFormatter()
                    outputFormatter.dateFormat = "yyyy-MM-dd"
                    outputFormatter.locale = Locale(identifier: "en_US_POSIX")
                    
                    for index in 0..<totalFileCount {
                        let fileDateString = self.mediaWrapper.getDateBy(index)
                        
                        var formattedDate = fileDateString
                        if let date = inputFormatter.date(from: fileDateString!) {
                            formattedDate = outputFormatter.string(from: date)
                        } else {
                            print("Failed to parse date: \(fileDateString)")
                        }
                        
                        let isVideo = self.mediaWrapper.isFileVideo(by: index)
                        let cacheKey = fileDateString
                        var mImage: UIImage?
                        
                        if let cachedImage = self.imageCache.object(forKey: cacheKey! as NSString) {
                            mImage = cachedImage
                        } else {
                            mImage = self.mediaWrapper.getThumbnailBy(index)
                            if mImage == nil {
                                mImage = UIImage(named: "img_media_sample")
                            }
                            if let image = mImage {
                                let imageSize = image.pngData()?.count ?? 0
                                self.imageCache.setObject(image, forKey: cacheKey! as NSString, cost: imageSize)
                            }
                        }
                        
                        let tIcon = UIImage(named: isVideo ? "ic_media_video" : "ic_media_photo")
                        let durationText = isVideo ? AppUtility.translateSecsToString(mseconds: self.mediaWrapper.getVideoFileDuration(by: index)) : ""
                        let cName = self.mediaWrapper.getCurrentFileName(index)
                        
                        let mediaItem = MediaItem(
                            image: mImage,
                            icon: tIcon,
                            duration: durationText.isEmpty ? nil : durationText,
                            url: nil,
                            fileName: cName,
                            downloaded: false,
                            isSelected: false,
                            index: Int(index)
                        )
                        
                        if sectionsByDate[formattedDate!] == nil {
                            sectionsByDate[formattedDate!] = []
                        }
                        sectionsByDate[formattedDate!]?.append(mediaItem)
                    }
                    
                    self.mediaSections = sectionsByDate.map { date, items in
                        MediaSection(date: date, items: items)
                    }.sorted { $0.date > $1.date }
                    
                    self.checkDownloadedStatus {
                        loadingBarView.hide()
                    }
                }
            })
        }
    }

    private func loadStorageMediaData() {
        mediaSections = []
        loadingBarView.show()
        
        if #available(iOS 14, *) {
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    switch status {
                    case .denied, .restricted, .notDetermined:
                        self.tableView.isHidden = true
                        self.noContentIcon.isHidden = false
                        self.noContentLabel.isHidden = false
                        self.noContentLabel.text = "Sena Camera needs access to your photos and media files. Please enable access in your settings."
                        self.allowAccessButton.isHidden = false
                        self.mediaSections = []
                        self.tableView.reloadData()
                        self.loadingBarView.hide()
                    case .limited:
                        let fetchResult = PHAsset.fetchAssets(with: nil)
                        if fetchResult.count == 0 {
                            self.tableView.isHidden = true
                            self.noContentIcon.isHidden = false
                            self.noContentLabel.isHidden = false
                            self.noContentLabel.text = "No content available"
                            self.allowAccessButton.isHidden = true // Show button to allow selecting photos
                            self.mediaSections = []
                            self.tableView.reloadData()
                            self.loadingBarView.hide()
                        } else {
                            PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: self)
                            LocalMediaWrapper.fetchMedia { [weak self] mediaArray in
                                guard let self = self else { return }
                                self.processMediaArray(mediaArray)
                            }
                        }
                    case .authorized:
                        self.tableView.isHidden = false
                        self.noContentIcon.isHidden = true
                        self.noContentLabel.isHidden = true
                        self.allowAccessButton.isHidden = true
                        LocalMediaWrapper.fetchMedia { [weak self] mediaArray in
                            guard let self = self else { return }
                            self.processMediaArray(mediaArray)
                        }
                    @unknown default:
                        self.tableView.isHidden = true
                        self.noContentIcon.isHidden = false
                        self.noContentLabel.isHidden = false
                        self.noContentLabel.text = "Sena Camera needs access to your photos and media files. Please enable access in your settings."
                        self.allowAccessButton.isHidden = false
                        self.mediaSections = []
                        self.tableView.reloadData()
                        self.loadingBarView.hide()
                    }
                }
            }
        } else {
            PHPhotoLibrary.requestAuthorization { [weak self] status in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    switch status {
                    case .denied, .restricted, .notDetermined:
                        self.tableView.isHidden = true
                        self.noContentIcon.isHidden = false
                        self.noContentLabel.isHidden = false
                        self.noContentLabel.text = "Sena Camera needs access to your photos and media files. Please enable access in your settings."
                        self.allowAccessButton.isHidden = false
                        self.mediaSections = []
                        self.tableView.reloadData()
                        self.loadingBarView.hide()
                    case .authorized:
                        self.tableView.isHidden = false
                        self.noContentIcon.isHidden = true
                        self.noContentLabel.isHidden = true
                        self.allowAccessButton.isHidden = true
                        LocalMediaWrapper.fetchMedia { [weak self] mediaArray in
                            guard let self = self else { return }
                            self.processMediaArray(mediaArray)
                        }
                    @unknown default:
                        self.tableView.isHidden = true
                        self.noContentIcon.isHidden = false
                        self.noContentLabel.isHidden = false
                        self.noContentLabel.text = "Sena Camera needs access to your photos and media files. Please enable access in your settings."
                        self.allowAccessButton.isHidden = false
                        self.mediaSections = []
                        self.tableView.reloadData()
                        self.loadingBarView.hide()
                    }
                }
            }
        }
    }
    
    private func processMediaArray(_ mediaArray: [LocalMediaItem]) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            guard !mediaArray.isEmpty else {
                self.tableView.isHidden = true
                self.noContentLabel.isHidden = false
                self.allowAccessButton.isHidden = false
                self.tableView.reloadData()
                self.loadingBarView.hide()
                return
            }
            
            self.tableView.isHidden = false
            self.noContentLabel.isHidden = true
            self.allowAccessButton.isHidden = true
            
            let group = DispatchGroup()
            var tempMediaItems: [(index: Int, formattedDate: String, mediaItem: MediaItem)] = []
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            for (index, mediaItem) in mediaArray.enumerated() {
                let formattedDate = mediaItem.creationDate != nil ? dateFormatter.string(from: mediaItem.creationDate!) : "Unknown"
                let isVideo = mediaItem.isVideo
                
                if isVideo, let urlAsset = mediaItem.media as? AVURLAsset {
                    group.enter()
                    LocalMediaWrapper.generateThumbnail(from: urlAsset.url) { generatedThumbnail in
                        let thumbnail = generatedThumbnail ?? UIImage(named: "img_media_sample")
                        let duration = mediaItem.duration ?? LocalMediaWrapper.getVideoDurationFormatted(from: urlAsset.url)
                        
                        let media = MediaItem(
                            image: thumbnail,
                            icon: UIImage(named: "ic_media_video"),
                            duration: duration,
                            url: mediaItem.url,
                            fileName: "",
                            downloaded: true,
                            isSelected: false,
                            index: index
                        )
                        
                        tempMediaItems.append((index: index, formattedDate: formattedDate, mediaItem: media))
                        group.leave()
                    }
                } else if let image = mediaItem.media as? UIImage {
                    let media = MediaItem(
                        image: image,
                        icon: UIImage(named: "ic_media_photo"),
                        duration: nil,
                        url: mediaItem.url,
                        fileName: "",
                        downloaded: true,
                        isSelected: false,
                        index: index
                    )
                    
                    tempMediaItems.append((index: index, formattedDate: formattedDate, mediaItem: media))
                }
            }
            
            group.notify(queue: .main) {
                var sectionsByDate: [String: [MediaItem]] = [:]
                for item in tempMediaItems.sorted(by: { $0.index < $1.index }) {
                    if sectionsByDate[item.formattedDate] == nil {
                        sectionsByDate[item.formattedDate] = []
                    }
                    sectionsByDate[item.formattedDate]?.append(item.mediaItem)
                }
                
                self.mediaSections = sectionsByDate.map { date, items in
                    MediaSection(date: date, items: items.sorted { $0.index < $1.index })
                }.sorted { $0.date > $1.date }
                
                self.tableView.reloadData()
                self.updateTitleLabel()
                self.loadingBarView.hide()
            }
        }
    }
    
    private func checkDownloadedStatus(completion: @escaping () -> Void) {
        let group = DispatchGroup()
        var updatedSections = mediaSections
        
        for (sectionIndex, section) in mediaSections.enumerated() {
            var sectionItems = section.items
            for (itemIndex, item) in sectionItems.enumerated() {
                guard let fileName = item.fileName else {
                    var updatedItem = item
                    updatedItem.downloaded = false
                    sectionItems[itemIndex] = updatedItem
                    print("No fileName for item at section \(sectionIndex), index \(itemIndex)")
                    continue
                }
                
                let isVideo = self.mediaWrapper.isFileVideo(by: UInt(item.index))
                // Determine media type based on file extension
                
                group.enter()
                LocalMediaWrapper.checkFileDownloaded(forFileName: fileName, isVideo: isVideo) { isDownloaded in
                    var updatedItem = item
                    updatedItem.downloaded = isDownloaded
                    sectionItems[itemIndex] = updatedItem
                    group.leave()
                }
            }
            group.notify(queue: .main) { [self] in
                updatedSections[sectionIndex] = MediaSection(date: section.date, items: sectionItems)
                
                // Check if this is the last section
                if sectionIndex == mediaSections.count - 1 {
                    self.mediaSections = updatedSections
                    self.tableView.reloadData()
                    completion()
                }
            }
        }
    }
    
    func formatDateToString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX") // Ensures consistent formatting
        return formatter.string(from: date)
    }
    
    private func updateTitleLabel() {
        labelTitle.text = isEditingMedia ? "\(selectedItems)/\(totalItems)" : "Media" // Show count when editing
        
        if (isEditingMedia) {
            if (selectedItems == totalItems) {
                btnSelect.setTitle("Deselect", for: .normal)
                btnSelect.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
            } else {
                btnSelect.setTitle("All", for: .normal)
                btnSelect.setTitleColor(UIColor(named: "PrimaryDefault"), for: .normal)
            }
            
            let isShowingBottomView = selectedItems > 0
            bottomView.isHidden = !isShowingBottomView
            updateTableViewBottomConstraint(isShowing: isShowingBottomView)
        }
        print("Updated title: \(labelTitle.text ?? "")")
    }

    private func setupTabs() {
        tabContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabContainer)

        NSLayoutConstraint.activate([
            tabContainer.topAnchor.constraint(equalTo: labelTitle.bottomAnchor, constant: 8),
            tabContainer.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tabContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tabContainer.heightAnchor.constraint(equalToConstant: 64)
        ])

        let labels = [deviceTabLabel, storageTabLabel]
        let titles = ["Device", "Storage"]

        for (index, label) in labels.enumerated() {
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = titles[index]
            label.textAlignment = .center
            label.font = AppFonts.hB16
            label.isUserInteractionEnabled = index == 0 ? isConnected : true
            tabContainer.addSubview(label)

            if index == 0 {
                label.textColor = isConnected ? (isDeviceSelected ? UIColor(named: "PrimaryDefault") ?? .systemBlue : UIColor(named: "Gray200") ?? .gray) : UIColor(named: "Gray400") ?? .lightGray // Disabled color
            } else {
                label.textColor = isDeviceSelected ? UIColor(named: "Gray200") ?? .gray : UIColor(named: "PrimaryDefault") ?? .systemBlue
            }
            
            let tap = UITapGestureRecognizer(target: self, action: index == 0 ? #selector(didTapDeviceTab) : #selector(didTapStorageTab))
            label.addGestureRecognizer(tap)

            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: tabContainer.topAnchor),
                label.bottomAnchor.constraint(equalTo: tabContainer.bottomAnchor, constant: -1),
                label.widthAnchor.constraint(equalTo: tabContainer.widthAnchor, multiplier: 0.5),
                label.leadingAnchor.constraint(equalTo: index == 0 ? tabContainer.leadingAnchor : deviceTabLabel.trailingAnchor)
            ])
        }

        underlineView.translatesAutoresizingMaskIntoConstraints = false
        underlineView.backgroundColor = UIColor(named: "PrimaryDefault")
        tabContainer.addSubview(underlineView)

        underlineLeadingConstraint = underlineView.leadingAnchor.constraint(equalTo: deviceTabLabel.leadingAnchor)

        NSLayoutConstraint.activate([
            underlineView.heightAnchor.constraint(equalToConstant: 1),
            underlineView.bottomAnchor.constraint(equalTo: tabContainer.bottomAnchor),
            underlineView.widthAnchor.constraint(equalTo: deviceTabLabel.widthAnchor),
            underlineLeadingConstraint!
        ])
    }
    
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(MediaSectionCell.self, forCellReuseIdentifier: "MediaSectionCell")
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.backgroundColor = .clear
        view.addSubview(tableView)

        // Explicitly anchor to view bounds to ensure full width
        tableViewBottomConstraint = tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0)
    
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: tabContainer.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            tableViewBottomConstraint
        ])
    }
    
    private func setupNoContentUI() {
        noContentLabel.translatesAutoresizingMaskIntoConstraints = false
        noContentLabel.text = "No content available"
        noContentLabel.textColor = UIColor(named: "Gray100") ?? .gray
        noContentLabel.font = AppFonts.bR18
        noContentLabel.textAlignment = .center
        noContentLabel.numberOfLines = 0 // Allow multiple lines for longer text
        noContentLabel.isHidden = true
        view.addSubview(noContentLabel)
        
        noContentIcon.translatesAutoresizingMaskIntoConstraints = false
        noContentIcon.image = UIImage(named: "img_media_none") // Replace with your icon name if different
        noContentIcon.contentMode = .scaleAspectFit
        noContentIcon.isHidden = true
        view.addSubview(noContentIcon)

        allowAccessButton.translatesAutoresizingMaskIntoConstraints = false
        allowAccessButton.backgroundColor = UIColor(named: "Gray700") ?? .lightGray
        allowAccessButton.layer.cornerRadius = 30
        allowAccessButton.clipsToBounds = true
        allowAccessButton.isHidden = true
        view.addSubview(allowAccessButton)

        // Create button content: left icon, right label
        let buttonIcon = UIImageView(image: UIImage(named: "ic_media_settings_nor")) // Replace with your icon name if different
        buttonIcon.contentMode = .scaleAspectFit
        buttonIcon.tintColor = UIColor(named: "Gray100") ?? .systemBlue
        buttonIcon.translatesAutoresizingMaskIntoConstraints = false

        let buttonLabel = UILabel()
        buttonLabel.text = "Allow Access"
        buttonLabel.font = AppFonts.hB16
        buttonLabel.textColor = UIColor(named: "Gray100") ?? .systemBlue
        buttonLabel.translatesAutoresizingMaskIntoConstraints = false

        let buttonStack = UIStackView(arrangedSubviews: [buttonIcon, buttonLabel])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 4
        buttonStack.alignment = .center
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        allowAccessButton.addSubview(buttonStack)

        allowAccessButton.addTarget(self, action: #selector(didTapAllowAccess), for: .touchUpInside)

        NSLayoutConstraint.activate([
            noContentLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            noContentIcon.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            noContentLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            noContentLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            noContentIcon.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            noContentIcon.bottomAnchor.constraint(equalTo: noContentLabel.topAnchor, constant: -32),
            noContentIcon.widthAnchor.constraint(equalToConstant: 84),
            noContentIcon.heightAnchor.constraint(equalToConstant: 84),
            
            allowAccessButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            allowAccessButton.topAnchor.constraint(equalTo: noContentLabel.bottomAnchor, constant: 32),
            allowAccessButton.widthAnchor.constraint(equalToConstant: 170), // Adjust width as needed
            allowAccessButton.heightAnchor.constraint(equalToConstant: 56),

            buttonStack.centerXAnchor.constraint(equalTo: allowAccessButton.centerXAnchor),
            buttonStack.centerYAnchor.constraint(equalTo: allowAccessButton.centerYAnchor),
            buttonIcon.widthAnchor.constraint(equalToConstant: 32),
            buttonIcon.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupLoadingBar() {
        loadingBarView = LoadingBarView()
        loadingBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingBarView)
        NSLayoutConstraint.activate([
            loadingBarView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingBarView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupBottomView() {
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        bottomView.backgroundColor = UIColor(named: "GrayBackground")
        view.addSubview(bottomView)

        // Create icon-label stacks
        saveStack = createIconLabelStackView(iconName: "ic_media_save_nor", labelText: "Save")
        let shareStack = createIconLabelStackView(iconName: "ic_media_share_nor", labelText: "Share")
        let deleteStack = createIconLabelStackView(iconName: "ic_media_delete_nor", labelText: "Delete")

        // Horizontal stack for centering
        horizontalStack = UIStackView(arrangedSubviews: [saveStack, shareStack, deleteStack])
        horizontalStack.translatesAutoresizingMaskIntoConstraints = false
        horizontalStack.axis = .horizontal
         // Adjust spacing for balance
        //horizontalStack.distribution = .equalSpacing
        horizontalStack.alignment = .center
        bottomView.addSubview(horizontalStack)

        let totalWidth = view.bounds.width
        saveStack.isHidden = !isDeviceSelected
    
        let stackWidth: CGFloat = 56 // Icon width (labels assumed narrower)
        let numberOfStacks: CGFloat = isDeviceSelected ? 3 : 2
        let numberOfSpaces: CGFloat = isDeviceSelected ? 4 : 3 // Left, between stacks, right
        let equalSpacing = (totalWidth - (numberOfStacks * stackWidth)) / numberOfSpaces

        horizontalStack.spacing = equalSpacing
        // bottomLeadingAnchorConstraint = horizontalStack.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor)
        // bottomTrailingAnchorConstraint = horizontalStack.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor)
        
        // Constraints
        NSLayoutConstraint.activate([
            bottomView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomView.heightAnchor.constraint(equalToConstant: 156),

            // bottomLeadingAnchorConstraint,
            // bottomTrailingAnchorConstraint,
            horizontalStack.centerXAnchor.constraint(equalTo: bottomView.centerXAnchor),
            horizontalStack.centerYAnchor.constraint(equalTo: bottomView.centerYAnchor),
        ])

        // Add tap gestures for interactivity
        addTapGesture(to: saveStack, action: #selector(didTapSave))
        addTapGesture(to: shareStack, action: #selector(didTapShare))
        addTapGesture(to: deleteStack, action: #selector(didTapDelete))
    }

    private func updateBottomUI() {
        saveStack.isHidden = !isDeviceSelected
        let totalWidth = view.bounds.width
    
        let stackWidth: CGFloat = 56 // Icon width (labels assumed narrower)
        let numberOfStacks: CGFloat = isDeviceSelected ? 3 : 2
        let numberOfSpaces: CGFloat = isDeviceSelected ? 4 : 3 // Left, between stacks, right
        let equalSpacing = (totalWidth - (numberOfStacks * stackWidth)) / numberOfSpaces

        // bottomLeadingAnchorConstraint = horizontalStack.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor)
        // bottomTrailingAnchorConstraint = horizontalStack.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor)
        horizontalStack.spacing = equalSpacing
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func createIconLabelStackView(iconName: String, labelText: String) -> UIStackView {
        let iconView = UIImageView(image: UIImage(named: iconName))
        iconView.contentMode = .scaleAspectFit
        iconView.tintColor = UIColor(named: "PrimaryDefault")
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 56),
            iconView.heightAnchor.constraint(equalToConstant: 56)
        ])

        let label = UILabel()
        label.text = labelText
        label.font = AppFonts.bR16
        label.textColor = UIColor(named: "Gray100")
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        let stackView = UIStackView(arrangedSubviews: [iconView, label])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }

    private func addTapGesture(to stackView: UIStackView, action: Selector) {
        stackView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: action)
        stackView.addGestureRecognizer(tapGesture)
    }

    @objc private func didTapSave() {
        let selectedMediaItems = mediaSections.flatMap { $0.items }.filter { $0.isSelected }
        guard !selectedMediaItems.isEmpty else {
            print("No items selected to save")
            return
        }

        showSavingModal { updatedItems in
            self.deselectAllItems()
            self.updateTitleLabel()
            self.checkDownloadedStatus {
                //self.showHideLoadingBar(isShow: false)
                print("Saving completed")
            }
//            var updatedSections = self.mediaSections
//            var matchedCount = 0
//            for (sectionIndex, section) in self.mediaSections.enumerated() {
//                var sectionItems = section.items
//                for (itemIndex, item) in section.items.enumerated() {
//                    if let updatedItem = updatedItems.first(where: { $0.index == item.index }) {
//                        sectionItems[itemIndex] = updatedItem
//                        matchedCount += 1
//                    }
//                }
//                updatedSections[sectionIndex] = MediaSection(date: section.date, items: sectionItems)
//            }
//            self.mediaSections = updatedSections
//            self.deselectAllItems()
//            self.updateTitleLabel()
//            self.tableView.reloadData()
//            print("Saving completed, updated \(matchedCount) items")
        }
        // Implement save action
        print("Save tapped, selected items: \(selectedItems)")
    }

    private func showSavingModal(onFinish: @escaping ([MediaItem]) -> Void) {
        let selectedMediaItems = mediaSections.flatMap { $0.items }.filter { $0.isSelected }
        guard !selectedMediaItems.isEmpty else {
            print("No items selected to save")
            return
        }

        let modal = SavingPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.selectedItems = selectedMediaItems
        modal.setMediaWrapper(mediaWrapper!)
        present(modal, animated: true, completion: nil)
        modal.onFinished = { updatedItems in
            onFinish(updatedItems)
        }
    }

    @objc private func didTapShare() {
        print("Share tapped, selected items: \(selectedItems)")
        // Implement share action
    }

    @objc private func didTapDelete() {
        print("Delete tapped, selected items: \(selectedItems)")
        let selectedMediaItems = mediaSections.flatMap { $0.items }.filter { $0.isSelected }
        guard !selectedMediaItems.isEmpty else {
            print("No items selected to delete")
            return
        }
        // Implement delete action
        showDeleteModal {
            self.loadingBarView.show()
            DispatchQueue.main.async {
                // Get indices of selected items, sorted in descending order
                let sortedItems = selectedMediaItems.sorted { $0.index > $1.index }
                
                let group = DispatchGroup()
                var updatedSections = self.mediaSections
                
                // Track indices that were successfully deleted
                var deletedIndices: [Int] = []
                
                for item in sortedItems {
                    group.enter()
                    if (self.isDeviceSelected) {
                        self.mediaWrapper.deleteFile(by: UInt(item.index)) { result in
                            if result {
                                deletedIndices.append(item.index)
                                print("Device mode: Deleted index \(item.index): \(result)")
                            } else {
                                print("Device mode: Failed to delete index \(item.index)")
                            }
                            group.leave()
                        }
                    } else {
                        let isVideo = item.duration != nil
                        
                        LocalMediaWrapper.deleteMediaFromLibrary1(by: item.url!, isVideo: isVideo) { success in
                            if success {
                                deletedIndices.append(item.index)
                            }
                            group.leave()
                        }
                    }
                }
                
                group.notify(queue: .main) { [weak self] in
                    guard let self = self else { return }
                    
                    // Update mediaSections by removing items with deleted indices
                    for (sectionIndex, section) in self.mediaSections.enumerated() {
                        let updatedItems = section.items.filter { !deletedIndices.contains($0.index) }
                        updatedSections[sectionIndex] = MediaSection(date: section.date, items: updatedItems)
                    }
                    
                    // Remove empty sections
                    updatedSections = updatedSections.filter { !$0.items.isEmpty }
                    self.mediaSections = updatedSections
                    
                    // Update UI
                    self.deselectAllItems()
                    self.updateTitleLabel()
                    self.tableView.reloadData()
                    self.loadingBarView.hide()
                    print("Deleted \(deletedIndices.count) items, remaining sections: \(self.mediaSections.count)")
                    
                    if (isDeviceSelected) {
                        for index in deletedIndices {
                            let cacheKey = "\(self.mediaWrapper.getDateBy(UInt(index)) ?? "Unknown")_\(index)" as NSString
                            self.imageCache.removeObject(forKey: cacheKey)
                        }
                    }
                }
            }
        }
    }

    private func showDeleteModal(onContinue: @escaping () -> Void) {
        let modal = DeletingPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onDelete = onContinue
        modal.topTitle = "Do you wish to delete this file?"
        modal.btnOkString = "Delete"
        present(modal, animated: true, completion: nil)
    }
    
    @objc private func didTapDeviceTab() {
        guard !isEditingMedia, isConnected, !isDeviceSelected else { return }
        isDeviceSelected = true
        updateTabUI()
        updateBottomUI()
        // Reset UI state
        tableView.isHidden = false
        noContentIcon.isHidden = true
        noContentLabel.isHidden = true
        allowAccessButton.isHidden = true
        loadDeviceMediaData()
    }

    @objc private func didTapStorageTab() {
        guard !isEditingMedia, isDeviceSelected else { return }
        isDeviceSelected = false
        updateTabUI()
        updateBottomUI()
        loadStorageMediaData()
    }

    private func updateTabUI() {
        let activeColor = UIColor(named: "PrimaryDefault") ?? .systemBlue
        let inactiveColor = UIColor(named: "Gray200") ?? .gray

        deviceTabLabel.font = AppFonts.hB18
        storageTabLabel.font = AppFonts.hB18
        
        UIView.transition(with: deviceTabLabel, duration: 0.25, options: .transitionCrossDissolve, animations: {
            self.deviceTabLabel.textColor = self.isDeviceSelected ? activeColor : inactiveColor
        })

        UIView.transition(with: storageTabLabel, duration: 0.25, options: .transitionCrossDissolve, animations: {
            self.storageTabLabel.textColor = self.isDeviceSelected ? inactiveColor : activeColor
        })

        underlineLeadingConstraint?.isActive = false
        underlineLeadingConstraint = underlineView.leadingAnchor.constraint(equalTo: isDeviceSelected ? deviceTabLabel.leadingAnchor : storageTabLabel.leadingAnchor)
        underlineLeadingConstraint?.isActive = true

        UIView.animate(withDuration: 0.25) {
            self.tabContainer.layoutIfNeeded()
        }
    }

    private func loadDummyData() {
//        let sampleImage = UIImage(named: "img_media_sample")
//        let icon = UIImage(named: "ic_media_video")
//
//        mediaSections = [
//            MediaSection(date: "Today", items: [
//                MediaItem(image: sampleImage, icon: icon, duration: "00:20", url: nil, downloaded: true, isSelected: false),
//                MediaItem(image: sampleImage, icon: icon, duration: "00:30", url: nil, downloaded: false, isSelected: false)
//            ]),
//            MediaSection(date: "2024-05-21", items: [
//                MediaItem(image: sampleImage, icon: icon, duration: "00:40", url: nil, downloaded: true, isSelected: false),
//                MediaItem(image: sampleImage, icon: icon, duration: "00:50", url: nil, downloaded: true, isSelected: false),
//                MediaItem(image: sampleImage, icon: icon, duration: "01:00", url: nil, downloaded: false, isSelected: false),
//                MediaItem(image: sampleImage, icon: icon, duration: "01:10", url: nil, downloaded: false, isSelected: false),
//            ])
//        ]
//
//        tableView.reloadData()
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return mediaSections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MediaSectionCell", for: indexPath) as! MediaSectionCell
        cell.configure(
            with: mediaSections[indexPath.section],
            isEditing: isEditingMedia,
            isDevice: isDeviceSelected,
            onSelectionChanged: { [weak self] updatedItems in
                guard let self = self else { return }
                // Update the section's items
                self.mediaSections[indexPath.section] = MediaSection(date: self.mediaSections[indexPath.section].date, items: updatedItems)
                self.updateTitleLabel()
                print("Selected items updated: \(self.selectedItems) in section \(indexPath.section)")
            },
            onClickedItem: { [weak self] clickedItem in
                guard let self = self else { return }
                // Handle non-editing click (e.g., show preview or log)
                print("Clicked item: index=\(clickedItem.index), fileName=\(clickedItem.fileName ?? "nil"), isVideo=\(clickedItem.duration != nil)")
                
                let allImages = self.mediaSections.flatMap { $0.items }
                                .filter { $0.duration == nil }
                                .sorted { $0.index < $1.index }
                let allVideos = self.mediaSections.flatMap { $0.items }
                                .filter { $0.duration != nil }
                                .sorted { $0.index < $1.index }
                // print("All itmes", allImages)
                            // Calculate total image count
                let totalImageCount = allImages.count
                let totalVideoCount = allVideos.count
                let totalCount = totalImageCount + totalVideoCount
                
                let imageIndex = allImages.firstIndex { $0.index == clickedItem.index } ?? 0
                let videoIndex = allVideos.firstIndex { $0.index == clickedItem.index } ?? 0
                // Example: Show an alert (replace with preview view controller if needed)
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                
                let svImage: UIImage?
                var isDeviceVideo:Bool = false
                
                if (self.isDeviceSelected) {
                    let selectedItem = clickedItem.duration == nil ? self.mediaWrapper.getImageBy(UInt(clickedItem.index)) : clickedItem.image
                    svImage = selectedItem
                    
                    if (clickedItem.duration != nil) {
                        isDeviceVideo = true
                        self.mediaWrapper.setCurrentFileBy(UInt(clickedItem.index))
                    }
                } else {
                    svImage = clickedItem.image
                }
                
                if let playVC = storyboard.instantiateViewController(withIdentifier: "PlayViewController") as? PlayViewController {
                    //mediaVC.hidesBottomBarWhenPushed = true // Hide tab bar
                    playVC.modalPresentationStyle = .fullScreen
                    playVC.mediaItem = clickedItem
                    playVC.showingImage = svImage
                    playVC.imageIndex = imageIndex
                    playVC.videoIndex = videoIndex
                    playVC.totalVideoCount = totalVideoCount
                    playVC.totalCount = totalCount
                    playVC.isDeviceVideo = isDeviceVideo
                    playVC.isDeviceSelected = isDeviceSelected
                    if (isConnected) {
                        playVC.setMediaWrapper(mediaWrapper)
                    }
                    
                    playVC.totalImageCount = totalImageCount
                    playVC.onFinished = { updatedItems in
                        if (self.isDeviceSelected) {
                            print("On Finish", updatedItems)
                            let updatedItem = updatedItems[0];
                            let cacheKey = "\(self.mediaWrapper.getDateBy(UInt(updatedItem.index)) ?? "Unknown")_\(updatedItem.index)" as NSString
                            self.imageCache.removeObject(forKey: cacheKey)
                        }
                        // onFinish(updatedItems)
                    }
                    present(playVC, animated: true)
                }
            }
        )
        // Force layout update
        DispatchQueue.main.async {
            tableView.beginUpdates()
            tableView.endUpdates()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }

    // Remove section footer height
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0
    }

    // Optional: Provide views for header/footer to ensure no spacing
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return nil
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return nil
    }

    @IBAction func onBack(_ sender: Any) {
        if isEditingMedia {
            isEditingMedia = false
            btnSelect.setTitle("Select", for: .normal)
            btnSelect.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
            btnBack.setImage(UIImage(named: "ic_common_back_nor"), for: .normal)
            updateTitleLabel()
            deselectAllItems()
            bottomView.isHidden = true
            updateTableViewBottomConstraint(isShowing: false)
            tableView.reloadData() // Refresh to reflect selection changes
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func onSelect(_ sender: Any) {
        if !isEditingMedia {
            isEditingMedia = true
            btnSelect.setTitle("All", for: .normal)
            btnSelect.setTitleColor(UIColor(named: "PrimaryDefault"), for: .normal)
            btnBack.setImage(UIImage(named: "ic_common_close_nor"), for: .normal)
        } else if btnSelect.title(for: .normal) == "All" {
            selectAllItems()
            btnSelect.setTitle("Deselect", for: .normal)
            btnSelect.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        } else {
            deselectAllItems()
            btnSelect.setTitle("All", for: .normal)
            btnSelect.setTitleColor(UIColor(named: "PrimaryDefault"), for: .normal)
        }
        updateTitleLabel()
        tableView.reloadData() // Refresh to reflect selection changes
        print("btnSelect tapped: isEditing=\(isEditingMedia), btnText=\(btnSelect.title(for: .normal) ?? "")")
    }
    
    private func updateTableViewBottomConstraint(isShowing: Bool) {
        tableViewBottomConstraint.constant = isShowing ? -156 : 0
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    // MARK: - Added didTapAllowAccess
    @objc private func didTapAllowAccess() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
        }
    }
    
    private func selectAllItems() {
        mediaSections = mediaSections.map { section in
            MediaSection(date: section.date, items: section.items.map {
                var item = $0
                item.isSelected = true
                return item
            })
        }
        print("Selected all items: \(selectedItems)/\(totalItems)")
    }

    private func deselectAllItems() {
        mediaSections = mediaSections.map { section in
            MediaSection(date: section.date, items: section.items.map {
                var item = $0
                item.isSelected = false
                return item
            })
        }
        print("Deselected all items: \(selectedItems)/\(totalItems)")
    }
}

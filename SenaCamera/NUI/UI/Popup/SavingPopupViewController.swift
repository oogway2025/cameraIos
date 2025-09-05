class SavingPopupViewController: UIViewController {
    var onFinished: (([MediaItem]) -> Void)?
    var selectedItems: [MediaItem] = []
    var statusString: String = ""
    private var statusLabel: UILabel = UILabel()
    private var progressView: RoundedProgressView!
    private var currentItemIndex: Int = 0
    private var timer: Timer? // For polling progress
    private var currentProgress: Float = 0.0
    private var mediaWrapper: MediaWrapper? // Reference to mediaWrapper
    
    private let closeIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "ic_common_close_nor")?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
        imageView.tintColor = UIColor(named: "GrayWhite")
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    // Inject mediaWrapper (set by MediaViewController before presenting)
    func setMediaWrapper(_ wrapper: MediaWrapper) {
        self.mediaWrapper = wrapper
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        startSavingProcess()
    }
    
    private func setupUI() {
        // Dimmed background
        view.backgroundColor = UIColor(named: "AlphaBlack50")
        
        // Container view
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(named: "GrayBackground")
        container.layer.cornerRadius = 16
        container.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.addSubview(container)
        
        // Status label
        statusLabel.font = AppFonts.bM16
        statusLabel.textAlignment = .left
        statusLabel.textColor = UIColor(named: "GrayWhite")
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(statusLabel)
        
        // Progress view
        progressView = RoundedProgressView(progressViewStyle: .default)
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progressTintColor = UIColor(named: "PrimaryDefault")
        if let primaryDefault = UIColor(named: "PrimaryDefault") {
            progressView.trackTintColor = primaryDefault.withAlphaComponent(0.2)
        }
        progressView.progress = 0.0
        container.addSubview(progressView)
        
        // Close icon
        container.addSubview(closeIcon)
        
        // Underline
        let underlineView = UIView()
        underlineView.translatesAutoresizingMaskIntoConstraints = false
        underlineView.backgroundColor = UIColor(named: "Gray700")
        container.addSubview(underlineView)
        
        // Constraints
        NSLayoutConstraint.activate([
            // Container
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -156),
            container.heightAnchor.constraint(equalToConstant: 108),
            
            // Status label
            statusLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            statusLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            statusLabel.heightAnchor.constraint(equalToConstant: 40),
            
            // Progress view
            progressView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            progressView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            progressView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 16),
            progressView.heightAnchor.constraint(equalToConstant: 12),
            
            // Close icon
            closeIcon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            closeIcon.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            closeIcon.heightAnchor.constraint(equalToConstant: 40),
            closeIcon.widthAnchor.constraint(equalToConstant: 40),
            
            // Underline
            underlineView.heightAnchor.constraint(equalToConstant: 1),
            underlineView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            underlineView.widthAnchor.constraint(equalTo: container.widthAnchor),
            underlineView.leadingAnchor.constraint(equalTo: container.leadingAnchor)
        ])
        
        setupActions()
    }
    
    private func setupActions() {
        let closeTap = UITapGestureRecognizer(target: self, action: #selector(closeTapped))
        closeIcon.addGestureRecognizer(closeTap)
    }
    
    private func startSavingProcess() {
        guard !selectedItems.isEmpty, let mediaWrapper = mediaWrapper else {
            statusLabel.text = "No items to save or media wrapper unavailable"
            progressView.progress = 0.0
            return
        }
        
        currentItemIndex = 0
        currentProgress = 0.0
        updateStatusLabel()
        downloadNextItem()
    }
    
    private func updateStatusLabel() {
        let percentage = Int(currentProgress * 100)
        if selectedItems.count == 1 {
            statusLabel.text = "Saving...(\(percentage)%)"
        } else {
            statusLabel.text = "\(currentItemIndex + 1)/\(selectedItems.count) Saving...(\(percentage)%)"
        }
        print("Status updated: \(statusLabel.text ?? "")")
    }
    
    private func downloadNextItem() {
        guard currentItemIndex < selectedItems.count, let mediaWrapper = mediaWrapper else {
            // All items processed
            dismiss(animated: true) {
                self.onFinished?(self.selectedItems)
            }
            return
        }
        
        let item = selectedItems[currentItemIndex]
        let index = UInt(item.index)
        currentProgress = 0.0
        progressView.progress = 0.0
        updateStatusLabel()
        
        // Start polling progress
        startProgressPolling(for: index)
        
        // Initiate download
        mediaWrapper.downloadFile(by: index) { [weak self] result in
            guard let self = self else { return }
            
            // Stop polling
            self.timer?.invalidate()
            
            if result {
                // Update item as downloaded
                var updatedItem = self.selectedItems[self.currentItemIndex]
                updatedItem.downloaded = true
                self.selectedItems[self.currentItemIndex] = updatedItem
                
                if let fileName = item.fileName {
                    // Fetch the latest asset to get its localIdentifier
                    LocalMediaWrapper.fetchLatestAsset { asset in
                        if let asset = asset {
                            let key = "MobileCamApp_\(asset.localIdentifier)"
                            UserDefaults.standard.set(fileName, forKey: key)
                            print("Saved fileName \(fileName) for asset \(asset.localIdentifier)")
                        }
                    }
                }
                print("Downloaded item at index \(index)")
            } else {
                print("Failed to download item at index \(index)")
                // Optionally show alert for failure
                DispatchQueue.main.async {
                    let alert = UIAlertController(
                        title: "Download Failed",
                        message: "Failed to download item \(self.currentItemIndex + 1).",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
            
            // Move to next item
            self.currentItemIndex += 1
            self.downloadNextItem()
        }
    }
    
    private func startProgressPolling(for index: UInt) {
        timer?.invalidate()
        guard let mediaWrapper = mediaWrapper else {
            currentProgress = 0.0
            progressView.progress = 0.0
            updateStatusLabel()
            return
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            // Get progress from SDK
            let percent = mediaWrapper.getDownloadingPercentage(by: index)
            self.currentProgress = Float(percent) / 100.0
            self.progressView.progress = self.currentProgress
            self.updateStatusLabel()
            
            print("Progress for item \(self.currentItemIndex + 1): \(Int(self.currentProgress * 100))%")
            
            // Stop polling if download is complete (handled in downloadFile completion)
            if self.currentProgress >= 1.0 {
                timer.invalidate()
            }
        }
    }
    
    private func resumeProgressForCurrentItem() {
        // Resume polling for the current item
        guard currentItemIndex < selectedItems.count else { return }
        let index = UInt(selectedItems[currentItemIndex].index)
        startProgressPolling(for: index)
        print("Resumed progress at \(Int(currentProgress * 100))% for item \(currentItemIndex + 1)")
    }
    
    @objc private func closeTapped() {
        timer?.invalidate() // Pause polling
        showUnsavedChangesModal(
            onContinue: {
                // User confirmed "Stop"
                self.timer?.invalidate()
                self.mediaWrapper?.cancelDownload()
                // Cancel any ongoing downloads (if supported by mediaWrapper)
                self.dismiss(animated: true) {
                    self.onFinished?(self.selectedItems)
                }
                print("Saving stopped")
            },
            onCancel: {
                // User closed/canceled modal
                self.resumeProgressForCurrentItem()
            }
        )
    }
    
    private func showUnsavedChangesModal(onContinue: @escaping () -> Void, onCancel: @escaping () -> Void) {
        let modal = CommonConfirmPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.onCancel = onCancel
        modal.topTitle = "Stop Download"
        modal.contentString = "Canceling the download cannot be undone. Do you still want to proceed?"
        modal.btnOkString = "Stop"
        present(modal, animated: true, completion: nil)
    }
    
    @objc private func dismissModal() {
        dismiss(animated: true, completion: nil)
    }
    
    deinit {
        timer?.invalidate()
    }
}

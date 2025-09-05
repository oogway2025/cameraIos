import UIKit
import AVFoundation

private let MIN_SIZE_PER_FRAME = 5000 // Minimum data length per frame

class PlayViewController: UIViewController {
    @IBOutlet weak var mediaView: UIView!
    @IBOutlet weak var labelHeader: UILabel!
    @IBOutlet weak var btnBack: UIButton!
    
    var onFinished: (([MediaItem]) -> Void)?
    var mediaItem: MediaItem? // Selected item
    var imageIndex: Int = 0
    var totalImageCount: Int = 0 // Total number of images
    var videoIndex: Int = 0 // 0-based index among videos
    var totalVideoCount: Int = 0 // Total number of videos
    var totalCount: Int = 0 // Total number of media
    var showingImage: UIImage?
    var isDeviceSelected: Bool = false
    var isDeviceVideo: Bool = false
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private let playPauseButton = UIButton(type: .custom)
    
    private let progressView = UIView()
    private let smallPlayPauseButton = UIButton(type: .custom)
    private let progressSlider = UISlider()
    private let fullscreenButton = UIButton(type: .custom)
    private let currentTimeLabel = UILabel()
    private let durationLabel = UILabel()
    private var timeObserverToken: Any?
    
    private var isAudioSessionActive: Bool = false
    
    var isFullScreen = false
    
    private var audioBuffer: NSMutableData?
    private var pcmPl: PCMDataPlayer?
    
    private let imageView = UIImageView()
    
    private let bottomView = UIView() // New bottom view
    private var saveStack: UIStackView = UIStackView()
    private var shareStack: UIStackView = UIStackView()
    private var horizontalStack: UIStackView = UIStackView()
    
    private var controlStack: UIStackView = UIStackView()
    
    private var mediaWrapper: MediaWrapper? // Reference to mediaWrapper
    private var controlWrapper: ControlWrapper!
    
    private var progressPortraitBottomConstraint: NSLayoutConstraint?
    private var progressPortraitLeadingConstraint: NSLayoutConstraint?
    private var progressPortraitTrailingConstraint: NSLayoutConstraint?
    private var progressPortraitHeightConstraint: NSLayoutConstraint?
    
    private var progressLandscapeBottomConstraint: NSLayoutConstraint?
    private var progressLandscapeTopConstraint: NSLayoutConstraint?
    private var progressLandscapeLeadingConstraint: NSLayoutConstraint?
    private var progressLandscapeTrailingConstraint: NSLayoutConstraint?
    private var progressLandscapeHeightConstraint: NSLayoutConstraint?
    private var progressLandscapeWidthConstraint: NSLayoutConstraint?
    private var progressLandscapeCenterYConstraint: NSLayoutConstraint?
    
    var PVRun: Bool = false
    
    var isPause: Bool = false
    
    var isVideoPlaying: Bool = true
    
    var totalSecs: Double = 0;
    
    var previewGroup: DispatchGroup = DispatchGroup()
    var audioQueue: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview.Audio", qos: .default)
    var videoQueue: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview.Video", qos: .default)
    var previewQ: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview", qos: .default)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        
        setupUI()
        setupBottomView()
        setupProgressView()
        configureContent()
        updateUI()
        
        if (isDeviceVideo) {
            let audioSession = AVAudioSession.sharedInstance()
            do {
                try audioSession.setCategory(.playback, mode: .default, options: [])
                try audioSession.setPreferredSampleRate(44100.0)
                try audioSession.setActive(true)
                isAudioSessionActive = true
                print("Audio session activated in viewDidLoad")
            } catch {
                print("Failed to set up audio session: \(error)")
                isAudioSessionActive = false
            }
            
            controlWrapper = ControlWrapper()
            isVideoPlaying = true
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if (isDeviceVideo) {
            PVRun = false
            if PVRun || controlWrapper.audioPlaybackStreamEnabled() {
                print("Stopping playback in viewWillDisappear")
                controlWrapper.stopPlaybackPreview()
                deactivateAudioSession()
            } else {
                print("Playback not active, skipping stop")
            }
        } else {
            player?.pause() // Pause video when leaving
            
            if let token = timeObserverToken {
                player?.removeTimeObserver(token)
                timeObserverToken = nil
            }

            NotificationCenter.default.removeObserver(self)
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if (isDeviceVideo) {
            SDKBridgeWrapper.initializePanCamSDK(false)
            
            if (self.PVRun) {
                return
            }
            
            self.PVRun = true
            
            self.runPreview()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = mediaView.bounds // Ensure video fills mediaView
    }
    
    func setMediaWrapper(_ wrapper: MediaWrapper) {
        self.mediaWrapper = wrapper
    }
    
    private func setupUI() {
        // Configure imageView
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        mediaView.addSubview(imageView)
        
        // Auto Layout constraints
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: mediaView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: mediaView.trailingAnchor),
            imageView.centerYAnchor.constraint(equalTo: mediaView.centerYAnchor),
            imageView.heightAnchor.constraint(lessThanOrEqualTo: mediaView.heightAnchor)
        ])
        
        playPauseButton.translatesAutoresizingMaskIntoConstraints = false
        playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
        playPauseButton.tintColor = .white
        playPauseButton.addTarget(self, action: #selector(togglePlayPause), for: .touchUpInside)
        mediaView.addSubview(playPauseButton)
        
        // Auto Layout for play/pause button
        NSLayoutConstraint.activate([
            playPauseButton.centerXAnchor.constraint(equalTo: mediaView.centerXAnchor),
            playPauseButton.centerYAnchor.constraint(equalTo: mediaView.centerYAnchor),
            playPauseButton.widthAnchor.constraint(equalToConstant: 64),
            playPauseButton.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        mediaView.bringSubviewToFront(playPauseButton)
        
        // Optional: Style labelHeader
        labelHeader.font = AppFonts.hB20
        labelHeader.textColor = .white
        labelHeader.textAlignment = .center
        
        mediaView.isUserInteractionEnabled = true
    }

    private func setupProgressView() {
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.backgroundColor = .alphaBlack25 // Match bottomView
        view.addSubview(progressView)
        
        smallPlayPauseButton.translatesAutoresizingMaskIntoConstraints = false
        smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
        smallPlayPauseButton.tintColor = .white
        smallPlayPauseButton.addTarget(self, action: #selector(togglePlayPause), for: .touchUpInside)
        
        // Configure progress slider
        progressSlider.translatesAutoresizingMaskIntoConstraints = false
        progressSlider.minimumValue = 0
        progressSlider.minimumTrackTintColor = .white
        progressSlider.maximumTrackTintColor = .white.withAlphaComponent(0.25)
        let thumbSize = CGSize(width: 16, height: 16)
        let renderer = UIGraphicsImageRenderer(size: thumbSize)
        let thumbImage = renderer.image { context in
            context.cgContext.setFillColor(UIColor.white.cgColor)
            context.cgContext.addEllipse(in: CGRect(origin: .zero, size: thumbSize))
            context.cgContext.fillPath()
        }
        progressSlider.setThumbImage(thumbImage, for: .normal)
        progressSlider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: [.valueChanged, .touchUpInside])
        
        // Configure fullscreen button
        fullscreenButton.translatesAutoresizingMaskIntoConstraints = false
        fullscreenButton.setImage(UIImage(named: "ic_media_expand_horizontal_nor"), for: .normal)
        fullscreenButton.tintColor = .white
        fullscreenButton.addTarget(self, action: #selector(didTapFullscreen), for: .touchUpInside)
        
        // Horizontal stack for controls
        controlStack = UIStackView(arrangedSubviews: [smallPlayPauseButton, progressSlider, fullscreenButton])
        controlStack.translatesAutoresizingMaskIntoConstraints = false
        controlStack.axis = .horizontal
        controlStack.spacing = 12
        controlStack.alignment = .center
        progressView.addSubview(controlStack)
        
        // Configure time labels
        currentTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        currentTimeLabel.text = "00:00"
        currentTimeLabel.font = AppFonts.dR14
        currentTimeLabel.textColor = .white
        currentTimeLabel.textAlignment = .left
        
        durationLabel.translatesAutoresizingMaskIntoConstraints = false
        durationLabel.text = "00:00"
        durationLabel.font = AppFonts.dR14
        durationLabel.alpha = 0.5
        durationLabel.textColor = .white
        durationLabel.textAlignment = .right
        
        progressView.addSubview(currentTimeLabel)
        progressView.addSubview(durationLabel)
        
        progressPortraitLeadingConstraint = progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor)
        progressPortraitTrailingConstraint = progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        progressPortraitBottomConstraint = progressView.bottomAnchor.constraint(equalTo: bottomView.topAnchor, constant: -24)
        progressPortraitHeightConstraint = progressView.heightAnchor.constraint(equalToConstant: 49)
        
        progressLandscapeLeadingConstraint = progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -view.bounds.width + 88)
        progressLandscapeTrailingConstraint = progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        progressLandscapeBottomConstraint = progressView.bottomAnchor.constraint(equalTo: bottomView.topAnchor, constant: -24)
        progressLandscapeTopConstraint = progressView.bottomAnchor.constraint(equalTo: view.topAnchor, constant: view.bounds.height / 2 + 25)
        progressLandscapeHeightConstraint = progressView.heightAnchor.constraint(equalToConstant: 84)
        progressLandscapeWidthConstraint = progressView.widthAnchor.constraint(equalToConstant: (view.bounds.height - 160))
        progressLandscapeCenterYConstraint = progressView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        
        // Constraints
        NSLayoutConstraint.activate([
            progressPortraitLeadingConstraint!,
            progressPortraitTrailingConstraint!,
            progressPortraitBottomConstraint!,
            progressPortraitHeightConstraint!,
            
            controlStack.leadingAnchor.constraint(equalTo: progressView.leadingAnchor, constant: 16),
            controlStack.trailingAnchor.constraint(equalTo: progressView.trailingAnchor, constant: -16),
            controlStack.centerYAnchor.constraint(equalTo: progressView.centerYAnchor, constant: -6),
            
            smallPlayPauseButton.widthAnchor.constraint(equalToConstant: 32),
            smallPlayPauseButton.heightAnchor.constraint(equalToConstant: 32),
            
            fullscreenButton.widthAnchor.constraint(equalToConstant: 32),
            fullscreenButton.heightAnchor.constraint(equalToConstant: 32),
            
            currentTimeLabel.leadingAnchor.constraint(equalTo: progressSlider.leadingAnchor),
            currentTimeLabel.topAnchor.constraint(equalTo: controlStack.bottomAnchor),
            
            durationLabel.trailingAnchor.constraint(equalTo: progressSlider.trailingAnchor),
            durationLabel.topAnchor.constraint(equalTo: controlStack.bottomAnchor)
        ])
    }

    private func setupBottomView() {
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        bottomView.backgroundColor = UIColor(named: "GrayBackground")
        view.addSubview(bottomView)

        // Create icon-label stacks
        saveStack = createIconLabelStackView(iconName: "ic_media_save_nor", labelText: "Save")
        shareStack = createIconLabelStackView(iconName: "ic_media_share_nor", labelText: "Share")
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
        guard showingImage != nil || mediaItem?.duration != nil else {
            print("No items selected to save")
            return
        }
        showSavingModal { updatedItems in
            print("Saving completed")
        }
    }
    
    private func showSavingModal(onFinish: @escaping ([MediaItem]) -> Void) {
        let selectedMediaItems = [mediaItem!]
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
        guard let mediaItem = mediaItem else {
            print("Share failed: No media item selected")
            return
        }
        
        var activityItems: [Any] = []
        
        if mediaItem.duration == nil {
            // Image
            guard let image = showingImage else {
                print("Share failed: No image available")
                return
            }
            // Derive image name
            let imageName = ((mediaItem.fileName?.isEmpty) != nil) ? mediaItem.url?.lastPathComponent ?? "Image" : mediaItem.fileName
            let provider = ImageActivityItemProvider(image: image, imageName: imageName!)
            activityItems.append(provider)
            print("Sharing image for item index \(mediaItem.index), name: \(imageName)")
        } else {
            // Video (local or device)
            guard let url = mediaItem.url, FileManager.default.fileExists(atPath: url.path) else {
                print("Share failed: No valid video URL or file not found")
                return
            }
            activityItems.append(url)
            print("Sharing video for item index \(mediaItem.index), URL: \(url)")
        }
        
        let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        
        // For iPad: Anchor to the share stack
        if let popover = activityController.popoverPresentationController {
            if let shareStackIndex = horizontalStack.arrangedSubviews.firstIndex(where: { $0 == saveStack }) {
                popover.sourceView = horizontalStack.arrangedSubviews[shareStackIndex]
                popover.sourceRect = popover.sourceView?.bounds ?? .zero
                popover.permittedArrowDirections = [.up, .down]
            }
        }
        
        // Present the share sheet
        present(activityController, animated: true) {
            print("Presented share sheet for item index \(mediaItem.index)")
        }
        
        // Handle completion
        activityController.completionWithItemsHandler = { activityType, completed, _, error in
            if completed {
                print("Share completed with activity: \(activityType?.rawValue ?? "none")")
            } else if let error = error {
                print("Share failed: \(error.localizedDescription)")
            } else {
                print("Share cancelled")
            }
        }
    }

    @objc private func didTapDelete() {
        let selectedMediaItems = [mediaItem!]
        guard !selectedMediaItems.isEmpty else {
            print("No items selected to save")
            return
        }

        showDeleteModal {
            DispatchQueue.main.async { [self] in
                let group = DispatchGroup()
                group.enter()
                if (self.isDeviceSelected) {
                    self.mediaWrapper!.deleteFile(by: UInt(mediaItem!.index)) { result in
                        if result {
                            print("Device mode: Deleted \(result)")
                        } else {
                            print("Device mode: Failed to delete")
                        }
                        group.leave()
                    }
                } else {
                    let isVideo = mediaItem!.duration != nil
                    
                    LocalMediaWrapper.deleteMediaFromLibrary1(by: mediaItem!.url!, isVideo: isVideo) { success in
                        print("Storage mode: Deleted : \(success)")
                        group.leave()
                    }
                }
                
                group.notify(queue: .main) { [weak self] in
                    guard let self = self else { return }
                    print("Completed deletion")
                    self.dismiss(animated: true) {
                        self.onFinished?([self.mediaItem!])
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
    
    private func configureContent() {
        guard let mediaItem = mediaItem else {
            print("No mediaItem provided")
            labelHeader.text = "0/0"
            playPauseButton.isHidden = true
            progressView.isHidden = true
            return
        }
        
        labelHeader.text = "\(mediaItem.index + 1)/\(totalCount)"
//        if mediaItem.duration == nil {
//            labelHeader.text = "\(imageIndex + 1)/\(totalImageCount)"
//            print("Image item at index \(mediaItem.index), position \(imageIndex + 1)/\(totalImageCount)")
//        } else {
//            labelHeader.text = "\(videoIndex + 1)/\(totalVideoCount)"
//            print("Video item at index \(mediaItem.index), position \(videoIndex + 1)/\(totalVideoCount)")
//        }
        
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
    
        if mediaItem.duration == nil {
            // Image
            playerLayer?.removeFromSuperlayer()
            player = nil
            imageView.isHidden = false
            playPauseButton.isHidden = true
            progressView.isHidden = true
            imageView.image = showingImage ?? UIImage(named: "img_preview_sample")
            print("Displaying image for item index \(mediaItem.index)")
        } else if (mediaItem.url != nil) || isDeviceVideo {
            playerLayer?.removeFromSuperlayer()
            playPauseButton.isHidden = false
            playPauseButton.setImage(UIImage(named: "ic_media_detail_pause_nor"), for: .normal)
            smallPlayPauseButton.setImage(UIImage(named: "ic_media_pause_nor"), for: .normal)
            progressView.isHidden = false
            mediaView.bringSubviewToFront(playPauseButton)
            
            if (isDeviceVideo) {
                imageView.image = showingImage ?? UIImage(named: "img_preview_sample")
            } else {
                let url = mediaItem.url
                // Video
                imageView.isHidden = true
                let playerItem = AVPlayerItem(url: url!)
                player = AVPlayer(playerItem: playerItem)
                playerLayer = AVPlayerLayer(player: player)
                playerLayer?.frame = mediaView.bounds
                playerLayer?.videoGravity = .resizeAspect
                mediaView.layer.insertSublayer(playerLayer!, below: playPauseButton.layer)
                
                // Auto-play
                player?.play()
                playerItem.addObserver(self, forKeyPath: #keyPath(AVPlayerItem.status), options: [.new], context: nil)
            }
        } else {
            // Fallback
            imageView.isHidden = false
            playPauseButton.isHidden = true
            progressView.isHidden = true
            imageView.image = UIImage(named: "img_preview_sample")
            print("No valid URL for video item at index \(mediaItem.index)")
        }
    }
    
    func updateUI() {
        labelHeader.isHidden = isFullScreen
        btnBack.isHidden = isFullScreen
        bottomView.isHidden = isFullScreen
    }
    
    func runPreview() {
        self.totalSecs = self.mediaWrapper!.startPlayBack()
        if (self.totalSecs > 0) {
            print("Success to startPreview")
            let timeString = formatTime(seconds: Double(self.totalSecs))
            progressSlider.maximumValue = Float(self.totalSecs)
            DispatchQueue.main.async {
                self.durationLabel.text = timeString
            }
            
            controlWrapper.addPlaybackObserver()
            
            let audioStreamEnabled = controlWrapper.audioPlaybackStreamEnabled()
            
            if audioStreamEnabled {
                audioQueue.async(group: previewGroup) {
                    Task {
                        do {
                            try await self.playAudio()
                        } catch {
                            print("Audio playback failed: \(error)")
                        }
                    }
                 }
            } else {
                print("Playback doesn't contain audio.")
            }
            
            let videoStreamEnabled = controlWrapper.videoPlaybackStreamEnabled()
            
            if videoStreamEnabled {
                videoQueue.async(group: previewGroup) {
                    self.playbackVideo()
                }
            } else {
                print("Playback doesn't contain video.")
            }
            
            previewGroup.notify(queue: previewQ) {
                self.controlWrapper.stopPlaybackPreview()
                 self.pcmPl?.stop()
                 self.deactivateAudioSession()
                print("All tasks in preview group are complete.")
            }
        } else {
            print("Failed to start playback")
        }
    }
    
    func playAudio() async throws {
        print("Playing audio...")
        do {
            _ = try await self.getAndInitAudio()
        } catch {
            throw NSError(domain: "AudioError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to initialize audio: \(error)"])
        }
        
        while PVRun {
            if isPause { continue }
            
            autoreleasepool {
                self.runAudio()
            }
            try? await Task.sleep(nanoseconds: 5_000_000) // 10ms
        }
        print("Finished... Audio PVRun is \(PVRun)")
    }
    
    func playbackVideo() {
        print("Playing video...")
        controlWrapper.getAndInitCode(false)
        
        while PVRun {
            if isPause { continue }
            
            let result = controlWrapper.getPlaybackImage()
            let receivedImage = result!["image"] as? UIImage
            let timeValue = (result!["timeValue"] as? NSNumber)?.doubleValue ?? -1
            print("Playing time \(timeValue)")
    
            DispatchQueue.main.async {
                if ((receivedImage) != nil) {
                    self.imageView.image = receivedImage
                    print("receivedImage: \(String(describing: receivedImage))")
                }
            }
            
            DispatchQueue.main.async { [self] in
                if (timeValue != -1) {
                    let timeString = formatTime(seconds: Double(timeValue))
                    self.currentTimeLabel.text = timeString
                    self.progressSlider.value = Float(timeValue)
                    if (self.progressSlider.value == self.progressSlider.maximumValue) {
                        self.mediaWrapper?.stopPlayBack()
                        self.isVideoPlaying = false
                        self.progressSlider.value = 0
                        self.currentTimeLabel.text = "00:00"
                        playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
                        smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
                    }
                }
            }
            // Thread.sleep(forTimeInterval: 0.01)
        }
        print("Finished... Video PVRun is \(PVRun)")
    }
    
    private func deactivateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        if isAudioSessionActive {
            do {
                pcmPl?.stop() // Stop PCMDataPlayer before deactivating session
                try session.setActive(false, options: .notifyOthersOnDeactivation)
                isAudioSessionActive = false
                print("Audio session deactivated successfully")
            } catch let error as NSError {
                if error.domain == NSOSStatusErrorDomain && error.code == 560030580 {
                    print("Audio session already inactive, no action needed")
                } else {
                    print("Error deactivating audio session: \(error)")
                }
                isAudioSessionActive = false
            }
        } else {
            print("Audio session not active, skipping deactivation")
        }
    }
    
    func getAndInitAudio() async throws -> PCMDataPlayer {
    // 1) Configure AVAudioSession
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setPreferredSampleRate(44100.0)
            try session.setActive(true, options: [])
            print("AVAudioSession activated: category=\(session.category), sampleRate=\(session.sampleRate)")
        } catch {
            print("Failed to configure AVAudioSession: \(error)")
            throw AudioError.noAudioFormat
        }
        
        // 2) Prepare the buffer
        audioBuffer = NSMutableData()
        
        guard let result = self.controlWrapper.getAudioFormats() else {
            print("Warning: EMPTY AUDIO FORMAT")
            throw AudioError.playerInitializationFailed // Nothing to play
        }
        // 3) Query SDK for format
        guard let freq = result["freq"] as? Float64,
              let channels = result["channels"] as? UInt32,
              let bits = result["bits"] as? UInt32,
              freq > 0, channels > 0, bits > 0 else {
            print("Invalid audio format: freq=\(result["freq"] ?? 0), channels=\(result["channels"] ?? 0), bits=\(result["bits"] ?? 0)")
            throw AudioError.invalidFormat(freq: result["freq"] as? Float64 ?? 0, channels: result["channels"] as? UInt32 ?? 0, bits: result["bits"] as? UInt32 ?? 0)
        }
        
        print("Audio format: freq=\(freq), channels=\(channels), bits=\(bits)")
        
        // 4) Init PCMDataPlayer with exactly that format
        guard let player = PCMDataPlayer(freq: freq, channel: channels, sampleBit: bits) else {
            print("Failed to initialize PCMDataPlayer")
            throw AudioError.playerInitializationFailed
        }
        
        pcmPl = player
        return player
    }
    
    func runAudio() {
        Task.detached(priority: .userInitiated) {
            await autoreleasepool {
                // 1) Refill buffer from SDK
                self.audioBuffer?.length = 0
                for i in 0..<4 {
                    guard let result = self.controlWrapper.getAudioBuffers() else {
                        print("Warning: empty audio buffer \(i)")
                        return // Nothing to play
                    }
                    
                    guard let bufferData = result["buffer"] as? Data,
                          let frameSize = result["frameSize"] as? Int, frameSize > 0 else {
                        print("Warning: invalid audio buffer \(i)")
                        return // Nothing to play
                    }
                    
                    self.audioBuffer?.append(bufferData)
                    if (self.audioBuffer?.length ?? 0) >= MIN_SIZE_PER_FRAME {
                        break
                    }
                }
                
                // 2) Send to engine-player
                if let buffer = self.audioBuffer, buffer.length > 0 {
                    let pcmData = buffer.copy() as! Data
                    pcmData.withUnsafeBytes { rawBufferPointer in
                        if let baseAddress = rawBufferPointer.baseAddress {
                            self.pcmPl?.play(pcmData: baseAddress, length: pcmData.count)
                            print("ControlWrapper: played \(pcmData.count) bytes of audio")
                        }
                    }
                } else {
                    print("ControlWrapper: no audio data to play")
                }
            }
        }
    }
    
    // Custom error type for better error handling
    enum AudioError: Error {
        case noAudioFormat
        case invalidFormat(freq: Float64, channels: UInt32, bits: UInt32)
        case playerInitializationFailed
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == #keyPath(AVPlayerItem.status), let item = object as? AVPlayerItem {
            switch item.status {
            case .readyToPlay:
                let duration = item.duration
                if duration.isValid, !duration.isIndefinite {
                    let durationSeconds = CMTimeGetSeconds(duration)
                    progressSlider.maximumValue = Float(durationSeconds)
                    durationLabel.text = formatTime(seconds: durationSeconds)
                    print("Player ready, duration: \(durationSeconds) seconds")
                    
                    // Add periodic time observer
                    let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
                    timeObserverToken = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
                        guard let self = self, !self.progressSlider.isTracking else { return }
                        let seconds = CMTimeGetSeconds(time)
                        if seconds.isFinite && seconds >= 0 {
                            self.progressSlider.value = Float(seconds)
                            self.currentTimeLabel.text = self.formatTime(seconds: seconds)
                            // print("Progress updated: \(seconds) seconds") // Uncomment for debug
                        }
                    }
                    
                    // Add end observer
                    NotificationCenter.default.addObserver(
                        self,
                        selector: #selector(playerItemDidPlayToEndTime),
                        name: .AVPlayerItemDidPlayToEndTime,
                        object: item
                    )
                } else {
                    progressSlider.maximumValue = 0
                    durationLabel.text = "00:00"
                    print("Invalid or indefinite duration")
                }
            case .failed:
                print("Player item failed: \(item.error?.localizedDescription ?? "Unknown error")")
                progressSlider.maximumValue = 0
                durationLabel.text = "00:00"
            case .unknown:
                print("Player item status unknown")
            @unknown default:
                print("Unknown player item status")
            }
        } else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    @objc private func playerItemDidPlayToEndTime() {
        player?.seek(to: .zero)
        player?.pause()
        playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
        smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
        progressSlider.value = 0
        currentTimeLabel.text = "00:00"
        print("Video ended, reset to start and paused")
    }
    
    @objc private func sliderValueChanged(_ slider: UISlider) {
        guard let player = player, let duration = player.currentItem?.duration else { return }
        let maxSeconds = CMTimeGetSeconds(duration)
        let targetSeconds = Double(slider.value)
        
        if targetSeconds.isFinite && targetSeconds >= 0 && targetSeconds <= maxSeconds {
            let wasPlaying = player.rate != 0
            player.pause() // Pause during seek
            playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
            smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
            let seekTime = CMTime(seconds: targetSeconds, preferredTimescale: 600)
            player.seek(to: seekTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] completed in
                guard let self = self else { return }
                if completed {
                    self.currentTimeLabel.text = self.formatTime(seconds: targetSeconds)
                    print("Seeked to \(targetSeconds) seconds")
                    if wasPlaying {
                        player.play()
                        playPauseButton.setImage(UIImage(named: "ic_media_detail_pause_nor"), for: .normal)
                        smallPlayPauseButton.setImage(UIImage(named: "ic_media_pause_nor"), for: .normal)
                    }
                } else {
                    print("Seek failed at \(targetSeconds) seconds")
                }
            }
        } else {
            print("Invalid seek time: \(targetSeconds)")
        }
    }
    
    @objc private func togglePlayPause() {
        if (isDeviceVideo) {
            if isVideoPlaying {
                playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
                smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
                let isPaused = self.mediaWrapper!.pausePlayBack()
                pcmPl?.stop()
                print("pause result \(isPaused)")
            } else {
                playPauseButton.setImage(UIImage(named: "ic_media_detail_pause_nor"), for: .normal)
                smallPlayPauseButton.setImage(UIImage(named: "ic_media_pause_nor"), for: .normal)
                if (self.progressSlider.value == 0) {
                    self.mediaWrapper?.startPlayBack()
                } else {
                    self.mediaWrapper?.resumePlayBack()
                }
            }
            isVideoPlaying.toggle() // Update the playing state
        } else {
            guard let player = player else { return }
            if player.rate == 0 {
                player.play()
                playPauseButton.setImage(UIImage(named: "ic_media_detail_pause_nor"), for: .normal)
                smallPlayPauseButton.setImage(UIImage(named: "ic_media_pause_nor"), for: .normal)
                print("Video played")
            } else {
                player.pause()
                playPauseButton.setImage(UIImage(named: "ic_media_detail_play_nor"), for: .normal)
                smallPlayPauseButton.setImage(UIImage(named: "ic_media_play_nor"), for: .normal)
                print("Video paused")
            }
        }
    }
    
    func toggleFullScreen() {
        isFullScreen.toggle()
        updateUI()
        UIView.animate(withDuration: 0.3) { [self] in
            if self.isFullScreen {
                // Hide status bar
                self.setNeedsStatusBarAppearanceUpdate()

                // Rotate mediaView
                let screenBounds = UIScreen.main.bounds
                self.mediaView.transform = CGAffineTransform(rotationAngle: .pi / 2)
                self.progressView.transform = CGAffineTransform(rotationAngle: .pi / 2)
                // self.view.bounds = CGRect(x: 0, y: 0, width: screenBounds.height, height: screenBounds.width)

                // Move mediaView to fill screen
                self.mediaView.frame = CGRect(x: 0, y: 0, width: screenBounds.width, height: screenBounds.height)

                // self.progressView.frame = CGRect(x: 0, y: 0, width: screenBounds.height, height: 84)
                // Reposition and rotate progress bar and controls
                // self.sliderProgress.transform = CGAffineTransform(rotationAngle: -.pi / 2)
                // self.sliderProgress.frame = CGRect(x: 20, y: screenBounds.height - 60,
            } else {
                // Restore normal state
                self.mediaView.transform = .identity
                self.progressView.transform = .identity
                // self.mediaView.bounds = UIScreen.main.bounds

                // Restore mediaView frame if needed
                self.mediaView.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height) // adjust to your layout

                // Restore slider
                // self.sliderProgress.transform = .identity
                // self.sliderProgress.frame = CGRect(x: 20, y: self.view.bounds.height - 80, width: self.view.bounds.width - 40, height: 30)
            }
            
            progressView.backgroundColor = isFullScreen ? .alphaBlack25 : .clear // Match bottomView
            progressPortraitBottomConstraint?.isActive = !isFullScreen
            progressPortraitLeadingConstraint?.isActive = !isFullScreen
            progressPortraitTrailingConstraint?.isActive = !isFullScreen
            progressPortraitHeightConstraint?.isActive = !isFullScreen
            
            progressLandscapeLeadingConstraint?.isActive = isFullScreen
            //progressLandscapeTopConstraint?.isActive = isFullScreen
            progressLandscapeCenterYConstraint?.isActive = isFullScreen
//            progressLandscapeTrailingConstraint?.isActive = isFullScreen
            progressLandscapeWidthConstraint?.isActive = isFullScreen
            progressLandscapeHeightConstraint?.isActive = isFullScreen
            progressView.superview?.layoutIfNeeded()
        }
    }
    
    @objc private func didTapFullscreen() {
        print("Fullscreen tapped")
        toggleFullScreen()
    }
    
    private func formatTime(seconds: Double) -> String {
        let totalSeconds = Int(seconds)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    @IBAction func onBack(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
}

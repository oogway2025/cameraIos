import UIKit
import AudioToolbox

class PreviewViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    @IBOutlet weak var btnClose: UIButton!
    @IBOutlet weak var btnSettings: UIButton!
    @IBOutlet weak var btnMode: UIButton!
    @IBOutlet weak var videoView: UIView!
    
    private var batteryImageView: UIImageView = UIImageView()
    private var batteryLabel: UILabel = UILabel()
    private var sdImageView: UIImageView = UIImageView()
    private var restTimeLabel: UILabel = UILabel()
    private var eisIcon: UIImageView = UIImageView()
    private var subStatusView: UIView = UIView()
    private var resolutionLabel: UILabel = UILabel()
    private var resolutionImageView: UIImageView = UIImageView()
    
    private var isVideoMode = false
    private var isRecording = false
    private var zoomExpandedView: UIView!
    private var zoomValue: CGFloat = 1.0
    private var isZoomExpanded = false
    private var zoomOptions: [CGFloat] = [1.0, 1.5, 2.0, 2.5, 3.0]
    private var zoomIconButtons: [UIButton] = []
    private var selectedZoomButton: UIButton?
    
    private var statusView: UIView!
    private var zoomCenterXConstraints: [NSLayoutConstraint] = []
    private var zoomLeadingConstraints: [NSLayoutConstraint] = []
    private var zoomPortraitBottomConstraint: NSLayoutConstraint?
    private var zoomPortraitLeadingConstraint: NSLayoutConstraint?
    private var zoomPortraitTrailingConstraint: NSLayoutConstraint?
    private var zoomLandscapeLeadingConstraint: NSLayoutConstraint?
    private var zoomLandscapeCenterYConstraint: NSLayoutConstraint?
    private var zoomLandscapeWidthConstraint: NSLayoutConstraint?
    private var statusPortraitLeadingConstraint: NSLayoutConstraint?
    private var statusPortraitTrailingConstraint: NSLayoutConstraint?
    private var statusPortraitTopConstraint: NSLayoutConstraint?
    private var statusLandscapeTrailingConstraint: NSLayoutConstraint?
    private var statusLandscapeCenterYConstraint: NSLayoutConstraint?
    private var statusLandscapeWidthConstraint: NSLayoutConstraint?
    
    private var recordingPortraitTopConstraint: NSLayoutConstraint?
    private var recordingPortraitCenterXConstraint: NSLayoutConstraint?
    private var recordingPortraitWidthConstraint: NSLayoutConstraint?
    private var recordingPortraitHeightConstraint: NSLayoutConstraint?
    private var recordingLandscapeTopConstraint: NSLayoutConstraint?
    private var recordingLandscapeTrailingConstraint: NSLayoutConstraint?
    private var recordingLandscapeWidthConstraint: NSLayoutConstraint?
    private var recordingLandscapeHeightConstraint: NSLayoutConstraint?

    let bottomView = UIView()
    private var subModes: [String] = []
    var selectedSubModeIndex = 0
    private var hasCenteredInitialItem = false

    private var collectionView: UICollectionView!
    private let leftFadeView = UIView()
    private let rightFadeView = UIView()
    
    private var shootView: UIView!
    private var mediaButton: UIButton!
    private var shootButton: UIButton!
    private var preferenceButton: UIButton!
    
    private let recordingLabelView = UIView()
    private let recordingLabel = UILabel()
    
    public var bluetoothManager = BluetoothManager()
    public var deviceCommandManager: DeviceCommandManager?
    
    var controlWrapper: ControlWrapper!
    var settingsWrapper: SettingsWrapper!
    
    var previewGroup: DispatchGroup = DispatchGroup()
    var audioQueue: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview.Audio", qos: .default)
    var videoQueue: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview.Video", qos: .default)
    var previewQ: DispatchQueue = DispatchQueue(label: "WifiCam.GCD.Queue.Preview", qos: .default)

    var avLayer: AVSampleBufferDisplayLayer!

    var PVRun: Bool = false
    
    var isPause: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true

        AppUtility.lockOrientation(.portrait, andRotateTo: .portrait)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDeviceOrientationChange),
            name: UIDevice.orientationDidChangeNotification,
            object: nil
        )
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()

        controlWrapper = ControlWrapper()
        settingsWrapper = SettingsWrapper()

        controlWrapper.addObserver(self, forKeyPath: "movieRecordElapsedTimeInSeconds", options: [.new, .old], context: nil)
        controlWrapper.addObserver(self, forKeyPath: "finishedAction", options: [.new, .old], context: nil)

        setupStreamView()
        setupStatusView()
        setupBottomView()
        updateModeImage()
        setupCollectionView()
        updateSubModes()
        setVisibleUIWhenRecording()

        setPhotoAndVideoMode(originIndex: 0, valueIndex: selectedSubModeIndex)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // showHideLoadingBar(isShow: true)
        SDKBridgeWrapper.initializePanCamSDK(true)
        updateDeviceStatus();
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // SDKBridgeWrapper.destoryPanCamSDK()
        PVRun = false
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        if !hasCenteredInitialItem {
            collectionView.layoutIfNeeded() // Force layout update
            updateCollectionViewInsets()
            centerItem(at: IndexPath(item: selectedSubModeIndex, section: 0), animated: false)
            hasCenteredInitialItem = true
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Fallback: Ensure centering with animation if offset is incorrect
        if collectionView.contentOffset.x != (-collectionView.contentInset.left) {
            centerItem(at: IndexPath(item: selectedSubModeIndex, section: 0), animated: true)
        }
        
        if !SDKBridgeWrapper.isSDKInitialized() {
            print("SDK doesn't work!!!")
            SDKBridgeWrapper.destoryPanCamSDK()
            navigationController?.popViewController(animated: true)
            return
        }
        
        controlWrapper.setupWifiCam()
        
        if (self.PVRun) {
            return;
        }
        
        self.PVRun = true;
    
        self.runPreview(isTimelapse: selectedSubModeIndex == 2);
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        setupFadeViews()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
        AppUtility.lockOrientation(.all)
    }
    
    func setupStreamView() {
        avLayer = AVSampleBufferDisplayLayer()
        avLayer.frame = videoView.bounds
        avLayer.videoGravity = .resizeAspect
        videoView.layer.addSublayer(avLayer)
    }
    
    func runPreview(isTimelapse: Bool) {
        let isSuccessStartPreview = controlWrapper.startPreview(isVideoMode, isTimelapse: isTimelapse)
        
        if isSuccessStartPreview {
            print("Success to startPreview")
            controlWrapper.addObserver()
            
            let videoStreamEnabled = controlWrapper.videoStreamEnabled()
            
            if videoStreamEnabled {
//                let decodingQueue = DispatchQueue.global(qos: .userInitiated)
//                decodingQueue.async {
//                    self.playbackVideo()
//                }
               videoQueue.async(group: previewGroup) {
                    self.playbackVideo()
                }
                
                previewGroup.notify(queue: previewQ) { [self] in
                   self.controlWrapper.stopPreview()
                   if (!isPause) {
                       print("Destory pancamSDK")
                       SDKBridgeWrapper.destoryPanCamSDK()
                   }
                   //
                   print("All tasks in preview group are complete.")
                   
                }
            } else {
                print("Streaming doesn't contains video.");
            }
        } else {
            print("Failed to startPreview")
        }
    }
    
    func playbackVideo() {
        print("Playing video...")
        controlWrapper.getAndInitCode(true)
        
        var firstFrameProcessed = false
        while PVRun {
            if isPause { continue }
            
            let unmanagedBuffer = firstFrameProcessed ? controlWrapper.getBufferStreamOther() : controlWrapper.getBufferStreamFirst()
            if let buffer = unmanagedBuffer?.takeRetainedValue() {
                DispatchQueue.main.async {
                    if self.avLayer.isReadyForMoreMediaData {
                        self.avLayer.enqueue(buffer)
                    } else {
                        print("Layer not ready: status=\(self.avLayer.status.rawValue), error=\(String(describing: self.avLayer.error))")
                    }
                }
                firstFrameProcessed = true
            } else {
                print("Empty stream buffer")
            }
            Thread.sleep(forTimeInterval: 0.01) // Prevent tight loop
        }
    }
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    @IBAction func onModeToggle(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }
        let location = sender.location(in: view)
        let bounds = view.bounds

        let newModeIsVideo: Bool
        newModeIsVideo = location.x > bounds.width * 0.5
        let originIndex = selectedSubModeIndex

        if newModeIsVideo != isVideoMode {
            isVideoMode = newModeIsVideo
            updateModeImage()
            updateSubModes()
            updateDeviceStatus()
            setPhotoAndVideoMode(originIndex: originIndex, valueIndex: 0)
            
            PVRun = false;
            isPause = true;

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
                PVRun = true;
                isPause = false;
                self.runPreview(isTimelapse: false)
            }
            print("Switched to \(isVideoMode ? "Video" : "Photo") mode")
        }
    }

    private func changeToTimelapseMode(isTimeLapse: Bool) {
        PVRun = false;
        isPause = true;

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
            PVRun = true;
            isPause = false;
            self.runPreview(isTimelapse: isTimeLapse)
        }
    }

    private func updateModeImage() {
        let isDeviceLandscape = isDeviceInLandscape()
        print("Device rotated to: \(isDeviceLandscape ? "Landscape" : "Portrait")")

        if isDeviceLandscape {
            leftFadeView.isHidden = isDeviceLandscape
            rightFadeView.isHidden = isDeviceLandscape
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
                leftFadeView.isHidden = isDeviceLandscape
                rightFadeView.isHidden = isDeviceLandscape
            }
        }
        
        let image: UIImage
        if isVideoMode {
            image = UIImage(named: isDeviceLandscape ? "ic_preview_mode_toggle_video_horizontal" : "ic_preview_mode_toggle_video_default")!
        } else {
            image = UIImage(named: isDeviceLandscape ? "ic_preview_mode_toggle_photo_horizontal" : "ic_preview_mode_toggle_photo_default")!
        }

        let shootImage: UIImage
        if isVideoMode {
            shootImage = UIImage(named: isRecording ? "ic_preview_shutter_video_active" : "ic_preview_shutter_video_default")!
        } else {
            shootImage = UIImage(named: "ic_preview_shutter_photo_default")!
        }

        UIView.transition(with: btnMode,
                          duration: 0.5,
                          options: .transitionCrossDissolve,
                          animations: { [self] in
                                self.btnMode.setImage(image, for: .normal)
                                self.shootButton.setImage(shootImage, for: .normal)
                                if self.isVideoMode {
                                    self.shootButton.setImage(nil, for: .highlighted) // remove highlight image
                                } else {
                                    let highlightImage = UIImage(named: "ic_preview_shutter_photo_press")!
                                    self.shootButton.setImage(highlightImage, for: .highlighted)
                                }
            
                                let originalParametersImage = UIImage(named: "ic_preview_parameters_nor")
                                let rotatedParametersImage = originalParametersImage?.rotated90DegreesClockwise()
            
                                let originalMediaImage = UIImage(named: "ic_preview_media_nor")
                                let rotatedMediaImage = originalMediaImage?.rotated90DegreesClockwise()
                                
                                preferenceButton.setImage(isDeviceLandscape ? rotatedParametersImage : originalParametersImage, for: .normal)
                                mediaButton.setImage(isDeviceLandscape ? rotatedMediaImage : originalMediaImage, for: .normal)
                          },
                          completion: nil)
    }
    
    private func setVisibleUIWhenRecording() {
        btnClose.isHidden = isRecording
        btnMode.isHidden = isRecording
        btnSettings.isHidden = isRecording
        
        statusView.isHidden = isRecording
        zoomExpandedView.isHidden = isRecording
        collectionView.isHidden = isRecording
        
        mediaButton.isHidden = isRecording
        preferenceButton.isHidden = isRecording
        
        recordingLabelView.isHidden = !isRecording
    }
    
    func updateSubModes() {
        subModes = isVideoMode ? ["Video", "Slow-Motion", "Timelapse", "LoopRecording"] : ["Single", "Burst", "Timelapse", "Self-Timer"]
        selectedSubModeIndex = 0
        updateCollectionViewInsets()
        centerItem(at: IndexPath(item: 0, section: 0), animated: false)
        collectionView.reloadData()
    }
    
    private func isDeviceInLandscape() -> Bool {
        let orientation = UIDevice.current.orientation
        if orientation.isLandscape {
            return true
        } else if orientation.isPortrait || !orientation.isValidInterfaceOrientation {
            return false
        }
        if let interfaceOrientation = view.window?.windowScene?.interfaceOrientation {
            return interfaceOrientation.isLandscape
        }
        print("Warning: Unable to determine orientation, defaulting to portrait")
        return false
    }
    
    private func setupStatusView() {
        statusView = UIView()
        statusView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusView)

        let heightConstraint = statusView.heightAnchor.constraint(equalToConstant: 32)
        
        statusPortraitLeadingConstraint = statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16)
        statusPortraitTrailingConstraint = statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        statusPortraitTopConstraint = statusView.topAnchor.constraint(equalTo: view.topAnchor, constant: 270)
        
        statusLandscapeTrailingConstraint = statusView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: view.bounds.width / 2 - 32 - 16)
        statusLandscapeCenterYConstraint = statusView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        statusLandscapeWidthConstraint = statusView.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, constant: -32)
        
        NSLayoutConstraint.activate([
            heightConstraint,
            statusPortraitLeadingConstraint!,
            statusPortraitTrailingConstraint!,
            statusPortraitTopConstraint!
        ])
        
        batteryImageView = UIImageView()
        batteryImageView.translatesAutoresizingMaskIntoConstraints = false
        batteryImageView.contentMode = .scaleAspectFit
        batteryImageView.image = UIImage(named: "ic_preview_battery100")
        statusView.addSubview(batteryImageView)

        NSLayoutConstraint.activate([
            batteryImageView.leadingAnchor.constraint(equalTo: statusView.leadingAnchor),
            batteryImageView.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            batteryImageView.widthAnchor.constraint(equalToConstant: 32),
            batteryImageView.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        batteryLabel = UILabel()
        batteryLabel.translatesAutoresizingMaskIntoConstraints = false
        batteryLabel.text = "100%"
        batteryLabel.textColor = .white
        batteryLabel.font = AppFonts.nSB12
        statusView.addSubview(batteryLabel)

        NSLayoutConstraint.activate([
            batteryLabel.leadingAnchor.constraint(equalTo: batteryImageView.trailingAnchor, constant: 4),
            batteryLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor)
        ])
        
        sdImageView = UIImageView()
        sdImageView.translatesAutoresizingMaskIntoConstraints = false
        sdImageView.contentMode = .scaleAspectFit
        sdImageView.image = UIImage(named: "ic_common_sdcard")
        statusView.addSubview(sdImageView)

        NSLayoutConstraint.activate([
            sdImageView.leadingAnchor.constraint(equalTo: batteryLabel.trailingAnchor, constant: 8),
            sdImageView.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            sdImageView.widthAnchor.constraint(equalToConstant: 32),
            sdImageView.heightAnchor.constraint(equalToConstant: 32)
        ])

        restTimeLabel = UILabel()
        restTimeLabel.translatesAutoresizingMaskIntoConstraints = false
        restTimeLabel.text = "12h 25m"
        restTimeLabel.textColor = .white
        restTimeLabel.font = AppFonts.nSB12
        statusView.addSubview(restTimeLabel)

        NSLayoutConstraint.activate([
            restTimeLabel.leadingAnchor.constraint(equalTo: sdImageView.trailingAnchor),
            restTimeLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            restTimeLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusView.trailingAnchor)
        ])
        
        resolutionLabel = UILabel()
        resolutionLabel.translatesAutoresizingMaskIntoConstraints = false
        resolutionLabel.text = "30fps"
        resolutionLabel.textColor = .white
        resolutionLabel.font = AppFonts.nSB12
        statusView.addSubview(resolutionLabel)

        resolutionImageView = UIImageView()
        resolutionImageView.translatesAutoresizingMaskIntoConstraints = false
        resolutionImageView.contentMode = .scaleAspectFit
        resolutionImageView.image = UIImage(named: "ic_preview_osd_4K")
        statusView.addSubview(resolutionImageView)

        subStatusView = UIView()
        subStatusView.translatesAutoresizingMaskIntoConstraints = false
        statusView.addSubview(subStatusView)

        NSLayoutConstraint.activate([
            resolutionLabel.trailingAnchor.constraint(equalTo: statusView.trailingAnchor),
            resolutionLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            resolutionImageView.trailingAnchor.constraint(equalTo: resolutionLabel.leadingAnchor, constant: -4),
            resolutionImageView.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            resolutionImageView.heightAnchor.constraint(equalToConstant: 16),
            subStatusView.trailingAnchor.constraint(equalTo: resolutionImageView.leadingAnchor, constant: -12),
            subStatusView.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            subStatusView.widthAnchor.constraint(equalToConstant: 88),
            subStatusView.heightAnchor.constraint(equalToConstant: 18)
        ])
        
        eisIcon = UIImageView()
        eisIcon.translatesAutoresizingMaskIntoConstraints = false
        eisIcon.image = UIImage(named: "ic_preview_eis")
        eisIcon.contentMode = .scaleAspectFit

        let leftChannelIcon = UIImageView()
        leftChannelIcon.translatesAutoresizingMaskIntoConstraints = false
        leftChannelIcon.image = UIImage(named: "ic_preview_l_channel")
        leftChannelIcon.contentMode = .scaleAspectFit

        let mikeIcon = UIImageView()
        mikeIcon.translatesAutoresizingMaskIntoConstraints = false
        mikeIcon.image = UIImage(named: "ic_preview_mic")
        mikeIcon.contentMode = .scaleAspectFit

        let rightChannelIcon = UIImageView()
        rightChannelIcon.translatesAutoresizingMaskIntoConstraints = false
        rightChannelIcon.image = UIImage(named: "ic_preview_r_channel")
        rightChannelIcon.contentMode = .scaleAspectFit

        let bleIcon = UIImageView()
        bleIcon.translatesAutoresizingMaskIntoConstraints = false
        bleIcon.image = UIImage(named: "ic_preview_ble")
        bleIcon.contentMode = .scaleAspectFit

        [eisIcon, leftChannelIcon, mikeIcon, rightChannelIcon, bleIcon].forEach {
            subStatusView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            eisIcon.leadingAnchor.constraint(equalTo: subStatusView.leadingAnchor),
            eisIcon.centerYAnchor.constraint(equalTo: subStatusView.centerYAnchor),
            eisIcon.widthAnchor.constraint(equalToConstant: 18),
            eisIcon.heightAnchor.constraint(equalToConstant: 18),
            leftChannelIcon.leadingAnchor.constraint(equalTo: eisIcon.trailingAnchor, constant: 6),
            leftChannelIcon.centerYAnchor.constraint(equalTo: subStatusView.centerYAnchor),
            leftChannelIcon.widthAnchor.constraint(equalToConstant: 16),
            leftChannelIcon.heightAnchor.constraint(equalToConstant: 16),
            mikeIcon.leadingAnchor.constraint(equalTo: leftChannelIcon.trailingAnchor),
            mikeIcon.centerYAnchor.constraint(equalTo: subStatusView.centerYAnchor),
            mikeIcon.widthAnchor.constraint(equalToConstant: 16),
            mikeIcon.heightAnchor.constraint(equalToConstant: 16),
            rightChannelIcon.leadingAnchor.constraint(equalTo: mikeIcon.trailingAnchor),
            rightChannelIcon.centerYAnchor.constraint(equalTo: subStatusView.centerYAnchor),
            rightChannelIcon.widthAnchor.constraint(equalToConstant: 16),
            rightChannelIcon.heightAnchor.constraint(equalToConstant: 16),
            bleIcon.leadingAnchor.constraint(equalTo: rightChannelIcon.trailingAnchor),
            bleIcon.centerYAnchor.constraint(equalTo: subStatusView.centerYAnchor),
            bleIcon.widthAnchor.constraint(equalToConstant: 16),
            bleIcon.heightAnchor.constraint(equalToConstant: 16),
            bleIcon.trailingAnchor.constraint(equalTo: subStatusView.trailingAnchor)
        ])
    }

    private func setupCollectionView() {
        let layout = CenterSnapFlowLayout()
        // layout.itemSize = CGSize(width: 100, height: 40)
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 0

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.decelerationRate = .fast
        collectionView.alwaysBounceHorizontal = true
        collectionView.isScrollEnabled = true
        collectionView.clipsToBounds = true

        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.register(SubModeCell.self, forCellWithReuseIdentifier: "SubModeCell")
        
        bottomView.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.heightAnchor.constraint(equalToConstant: 60),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: bottomView.topAnchor, constant: 0)
        ])
    }

    func updateDeviceStatus() {
        let isSDExist = SDKBridgeWrapper.checkSDCardExist()
        let isEIS = controlWrapper.retrieveCurrentImageStabilization()

        DispatchQueue.main.async { [self] in
            self.sdImageView.isHidden = !isSDExist
            self.restTimeLabel.isHidden = !isSDExist
            self.eisIcon.isHidden = !isEIS
            self.subStatusView.isHidden = !isVideoMode
            self.resolutionImageView.isHidden = !isVideoMode
        }
    
        var restString = ""
        var resolutionString = ""
        if (isVideoMode) {
            // settingsWrapper.getCurrentSettingValue(byName: "Video Resolution")
            let videoRestTime = controlWrapper.retrieveFreeSpaceOfVideo()
            restString = translateSecsToString(seconds: UInt(videoRestTime), noSecond: true)
            
            resolutionString = controlWrapper.getVideoResolution(true) + "fps"
            
            let resString = controlWrapper.getVideoResolution(false)
            var imgString = ""
            
            if (resString != nil) {
                if (resString!.contains("3840")) {
                    imgString = "ic_preview_osd_4K"
                } else if (resString!.contains("2560")) {
                    imgString = "ic_preview_osd_2.7K"
                } else if (resString!.contains("1080")) {
                    imgString = "ic_preview_osd_1080P"
                } else if (resString!.contains("720")) {
                    imgString = "ic_preview_osd_720P"
                }
            }
            
            resolutionImageView.image = UIImage(named: imgString)
            
        } else {
            let imageRestSpace = controlWrapper.retrieveFreeSpaceOfImage()
            restString = String(format: imageRestSpace > 999 ? "999+" : "%d", imageRestSpace)
            
            resolutionString = settingsWrapper.getCurrentSettingValue(byName: "Image Resolution");
        }
        
        DispatchQueue.main.async { [self] in
            self.restTimeLabel.text = restString
            self.resolutionLabel.text = resolutionString
        }

        let batteryLevel = SDKBridgeWrapper.getBatteryLevel()
        
        updateBatteryStatus(UInt(batteryLevel))
    }
    
    func setPhotoAndVideoMode(originIndex:Int, valueIndex: Int) {
        if (isVideoMode) {
            settingsWrapper.doChanges(withNameAndIndex: "Video Mode", indexValue: valueIndex)
        } else {
            settingsWrapper.doChanges(withNameAndIndex: "Photo Mode", indexValue: valueIndex)
        }
        
        print("origin index: \(originIndex), newIndex: \(valueIndex)")
        if (valueIndex == 2) {
            if (originIndex != 2) {
                changeToTimelapseMode(isTimeLapse: true)
            }
        } else {
            if (originIndex == 2) {
                changeToTimelapseMode(isTimeLapse: false)
            }
        }
    }

    func updateBatteryStatus(_ level: UInt) {
        let imageName: String

        switch level {
        case 0...10:
            imageName = "ic_preview_battery10"
        case 11...20:
            imageName = "ic_preview_battery20"
        case 21...40:
            imageName = "ic_preview_battery40"
        case 41...60:
            imageName = "ic_preview_battery60"
        case 61...80:
            imageName = "ic_preview_battery80"
        case 81...100:
            imageName = "ic_preview_battery100"
        default:
            imageName = "ic_preview_battery100" // fallback
        }

        DispatchQueue.main.async {
            self.batteryImageView.image = UIImage(named: imageName)
            self.batteryLabel.text = "\(level)%"
        }
    }
    
    private func updateCollectionViewInsets() {
        guard collectionView.bounds.width > 0 else {
            print("Warning: Collection view bounds width is zero, deferring inset update")
            return
        }
        let itemWidth: CGFloat = 100
        let inset = (collectionView.bounds.width - itemWidth) / 2
        collectionView.contentInset = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: inset)
        collectionView.scrollIndicatorInsets = collectionView.contentInset
        collectionView.collectionViewLayout.invalidateLayout()
    }

    private func setupBottomView() {
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        // bottomView.backgroundColor = UIColor.darkGray
        view.addSubview(bottomView)

        NSLayoutConstraint.activate([
            bottomView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomView.heightAnchor.constraint(equalToConstant: 208)
        ])

        zoomExpandedView = UIView()
        zoomExpandedView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(zoomExpandedView)

        let heightConstraint = zoomExpandedView.heightAnchor.constraint(equalToConstant: 36)
        
        zoomPortraitLeadingConstraint = zoomExpandedView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor)
        zoomPortraitTrailingConstraint = zoomExpandedView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        zoomPortraitBottomConstraint = zoomExpandedView.bottomAnchor.constraint(equalTo: bottomView.topAnchor, constant: -16)
        
        zoomLandscapeLeadingConstraint = zoomExpandedView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: -view.bounds.width / 2 + 18 + 16)
        zoomLandscapeCenterYConstraint = zoomExpandedView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        zoomLandscapeWidthConstraint = zoomExpandedView.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor)
        
        NSLayoutConstraint.activate([
            heightConstraint,
            zoomPortraitLeadingConstraint!,
            zoomPortraitTrailingConstraint!,
            zoomPortraitBottomConstraint!
        ])
        
        setupZoomIcons()
        
        recordingLabelView.translatesAutoresizingMaskIntoConstraints = false
        // recordingLabelView.backgroundColor = .gray
        recordingLabelView.layer.cornerRadius = 20
        view.addSubview(recordingLabelView)
        
        recordingPortraitTopConstraint = recordingLabelView.topAnchor.constraint(equalTo: bottomView.topAnchor)
        recordingPortraitCenterXConstraint = recordingLabelView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        recordingPortraitWidthConstraint = recordingLabelView.widthAnchor.constraint(equalToConstant: 120)
        recordingPortraitHeightConstraint = recordingLabelView.heightAnchor.constraint(equalToConstant: 56)
        
        recordingLandscapeTopConstraint = recordingLabelView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 84)
        recordingLandscapeTrailingConstraint = recordingLabelView.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: view.bounds.width / 2 - 20 - 24)
        recordingLandscapeWidthConstraint = recordingLabelView.widthAnchor.constraint(equalToConstant: 120)
        recordingLandscapeHeightConstraint = recordingLabelView.heightAnchor.constraint(equalToConstant: 40)
        
        NSLayoutConstraint.activate([
            recordingPortraitWidthConstraint!,
            recordingPortraitHeightConstraint!,
            recordingPortraitTopConstraint!,
            recordingPortraitCenterXConstraint!
        ])
        
        let redDotImg = UIImageView()
        redDotImg.translatesAutoresizingMaskIntoConstraints = false
        redDotImg.contentMode = .scaleAspectFit
        redDotImg.image = UIImage(named: "ic_preview_rec")
        recordingLabelView.addSubview(redDotImg)

        NSLayoutConstraint.activate([
            redDotImg.leadingAnchor.constraint(equalTo: recordingLabelView.leadingAnchor, constant: 12),
            redDotImg.centerYAnchor.constraint(equalTo: recordingLabelView.centerYAnchor),
            redDotImg.widthAnchor.constraint(equalToConstant: 24),
            redDotImg.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        recordingLabel.translatesAutoresizingMaskIntoConstraints = false
        recordingLabel.text = "00:00:00"
        recordingLabel.textColor = .white
        recordingLabel.font = AppFonts.bM16
        recordingLabelView.addSubview(recordingLabel)

        NSLayoutConstraint.activate([
            recordingLabel.trailingAnchor.constraint(equalTo: recordingLabelView.trailingAnchor, constant: -16),
            recordingLabel.centerYAnchor.constraint(equalTo: recordingLabelView.centerYAnchor)
        ])

        shootView = UIView()
        shootView.translatesAutoresizingMaskIntoConstraints = false
        bottomView.addSubview(shootView)

        NSLayoutConstraint.activate([
            shootView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 36),
            shootView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -36),
            shootView.heightAnchor.constraint(equalToConstant: 72),
            shootView.topAnchor.constraint(equalTo: bottomView.topAnchor, constant: 80)
        ])

        // Setup media button
        mediaButton = UIButton(type: .custom)
        mediaButton.translatesAutoresizingMaskIntoConstraints = false
        mediaButton.setImage(UIImage(named: "ic_preview_media_nor"), for: .normal)
        mediaButton.addTarget(self, action: #selector(onMediaButtonTapped), for: .touchUpInside)
        shootView.addSubview(mediaButton)

        NSLayoutConstraint.activate([
            mediaButton.leadingAnchor.constraint(equalTo: shootView.leadingAnchor),
            mediaButton.centerYAnchor.constraint(equalTo: shootView.centerYAnchor),
            mediaButton.widthAnchor.constraint(equalToConstant: 48),
            mediaButton.heightAnchor.constraint(equalToConstant: 48)
        ])

        // Setup shoot button
        shootButton = UIButton(type: .custom)
        shootButton.translatesAutoresizingMaskIntoConstraints = false
        shootButton.setImage(UIImage(named: "ic_preview_shutter_photo_default"), for: .normal)
        // shootButton.setImage(UIImage(named: "ic_preview_shutter_photo_pressed"), for: .highlighted)
        shootButton.addTarget(self, action: #selector(onShootButtonTapped), for: .touchUpInside)
        shootView.addSubview(shootButton)

        NSLayoutConstraint.activate([
            shootButton.centerXAnchor.constraint(equalTo: shootView.centerXAnchor),
            shootButton.centerYAnchor.constraint(equalTo: shootView.centerYAnchor),
            shootButton.widthAnchor.constraint(equalToConstant: 72),
            shootButton.heightAnchor.constraint(equalToConstant: 72)
        ])

        // Setup preference button
        preferenceButton = UIButton(type: .custom)
        preferenceButton.translatesAutoresizingMaskIntoConstraints = false
        preferenceButton.setImage(UIImage(named: "ic_preview_parameters_nor"), for: .normal)
        preferenceButton.addTarget(self, action: #selector(onPreferenceButtonTapped), for: .touchUpInside)
        shootView.addSubview(preferenceButton)

        NSLayoutConstraint.activate([
            preferenceButton.trailingAnchor.constraint(equalTo: shootView.trailingAnchor),
            preferenceButton.centerYAnchor.constraint(equalTo: shootView.centerYAnchor),
            preferenceButton.widthAnchor.constraint(equalToConstant: 48),
            preferenceButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    private func setupZoomIcons() {
        zoomIconButtons.forEach { $0.removeFromSuperview() }
        zoomIconButtons.removeAll()
        zoomCenterXConstraints.removeAll()
        zoomLeadingConstraints.removeAll()
        
        for (index, zoom) in zoomOptions.enumerated() {
            let button = UIButton(type: .custom)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.tag = index
            button.addTarget(self, action: #selector(onZoomIconTapped(_:)), for: .touchUpInside)

            let iconName = zoom == zoomValue ? "ic_preview_zom_\(zoom)x_sel" : "ic_preview_zom_\(zoom)x_nor"
            button.setImage(UIImage(named: iconName), for: .normal)
            button.isHidden = true

            zoomExpandedView.addSubview(button)
            zoomIconButtons.append(button)
            
            let widthConstraint = button.widthAnchor.constraint(equalToConstant: 56)
            let heightConstraint = button.heightAnchor.constraint(equalToConstant: 36)
            let centerYConstraint = button.centerYAnchor.constraint(equalTo: zoomExpandedView.centerYAnchor)
            
            let centerXConstraint = button.centerXAnchor.constraint(equalTo: zoomExpandedView.centerXAnchor)
            zoomCenterXConstraints.append(centerXConstraint)
            
            let leadingConstraint = button.leadingAnchor.constraint(equalTo: zoomExpandedView.leadingAnchor, constant: 0)
            zoomLeadingConstraints.append(leadingConstraint)
            
            NSLayoutConstraint.activate([widthConstraint, heightConstraint, centerYConstraint])
        }

        updateZoomIcons()
    }
    
    private func updateZoomIcons() {
        guard zoomOptions.firstIndex(of: zoomValue) != nil else {
            print("Error: zoomValue \(zoomValue) not found in zoomOptions")
            return
        }
        
        for (i, button) in zoomIconButtons.enumerated() {
            let zoom = zoomOptions[i]
            let isSelected = zoom == zoomValue
            let imageName = isZoomExpanded && isSelected ? "ic_preview_zom_\(zoom)x_sel" : "ic_preview_zom_\(zoom)x_nor"
            button.setImage(UIImage(named: imageName), for: .normal)
        }
        layoutZoomIcons()
    }

    private func layoutZoomIcons() {
        _ = isDeviceInLandscape()
        
        if isZoomExpanded {
            let totalWidth: CGFloat = 56 * CGFloat(zoomOptions.count) + 12 * CGFloat(zoomOptions.count - 1)
            let availableWidth = zoomExpandedView.bounds.width
            let startX = (availableWidth - totalWidth) / 2
            
            NSLayoutConstraint.deactivate(zoomCenterXConstraints)
            
            for (index, button) in zoomIconButtons.enumerated() {
                button.isHidden = false
                zoomLeadingConstraints[index].constant = startX + CGFloat(index) * (56 + 12)
            }
            NSLayoutConstraint.activate(zoomLeadingConstraints)
        } else {
            guard let selectedIndex = zoomOptions.firstIndex(of: zoomValue) else {
                print("Error: zoomValue \(zoomValue) not found in zoomOptions")
                return
            }
            
            NSLayoutConstraint.deactivate(zoomLeadingConstraints)
            
            for (index, button) in zoomIconButtons.enumerated() {
                let isSelected = index == selectedIndex
                button.isHidden = !isSelected
                if isSelected {
                    let imageName = "ic_preview_zom_\(zoomValue)x_nor"
                    button.setImage(UIImage(named: imageName), for: .normal)
                    print("Selected button (zoom: \(zoomValue)): Set image to \(imageName)")
                    NSLayoutConstraint.activate([zoomCenterXConstraints[index]])
                }
            }
        }

        UIView.animate(withDuration: 0.3) {
            self.zoomExpandedView.layoutIfNeeded()
        }
    }

    private func zoomWithValue() {
        DispatchQueue.global(qos: .default).async { [self] in
            var curZoomRatio = CGFloat(controlWrapper.retrieveCurrentZoomRatio())
            let curValue = zoomValue * 10.0
            print("Current zoom ratio \(curZoomRatio)")
            
            if (curValue > curZoomRatio) {
                while (curValue > curZoomRatio) {
                    controlWrapper.zoomIn()
                    
                    curZoomRatio = CGFloat(controlWrapper.retrieveCurrentZoomRatio())
                    print("Current updated zoom in ratio \(curZoomRatio)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {}
                }
                
                print("Finished zoomin \(curZoomRatio)")
            } else {
                while (curValue < curZoomRatio) {
                    controlWrapper.zoomOut()
                    
                    curZoomRatio = CGFloat(controlWrapper.retrieveCurrentZoomRatio())
                    print("Current updated zoom out ratio \(curZoomRatio)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {}
                }
                
                print("Finished zoom out \(curZoomRatio)")
            }
            
            let upZoomRatio = controlWrapper.retrieveCurrentZoomRatio()
            print("Updated zoom ratio \(upZoomRatio)")
            // Do something with curZoomRatio
        }
    }

    @objc private func onZoomIconTapped(_ sender: UIButton) {
        let selectedZoom = zoomOptions[sender.tag]
        print("Tapped zoom button with tag \(sender.tag), zoom: \(selectedZoom)")
        
        if isZoomExpanded {
            if zoomValue == selectedZoom {
                isZoomExpanded = false
            } else {
                zoomValue = selectedZoom
                zoomWithValue()
            }
        } else {
            isZoomExpanded = true
        }
        
        print("zoomValue: \(zoomValue), isZoomExpanded: \(isZoomExpanded)")
        updateZoomIcons()
    }
    
    @objc private func handleDeviceOrientationChange() {
        layoutVideoView(animated: true)
        layoutZoomExpandedView(animated: true)
        layoutStatusView(animated: true)
        layoutRecordingLabelView(animated: true)
        updateModeImage()
        updateCollectionViewInsets()
        centerItem(at: IndexPath(item: selectedSubModeIndex, section: 0), animated: false)
    }

    private func layoutVideoView(animated: Bool) {
        let isDeviceLandscape = isDeviceInLandscape()
    
        let imageAspectRatio: CGFloat = 720 / 1280

        let transform: CGAffineTransform = isDeviceLandscape ? CGAffineTransform(rotationAngle: .pi / 2) : .identity
        let targetFrame: CGRect
        if !isDeviceLandscape {
            let width = view.bounds.width
            let height = width * imageAspectRatio
            let y = (view.bounds.height - height) / 2
            targetFrame = CGRect(x: 0, y: y, width: width, height: height)
        } else {
            let height = view.bounds.height
            let width = height / imageAspectRatio
            let x = (view.bounds.width - width) / 2
            targetFrame = CGRect(x: x, y: 0, width: width, height: height)
        }

        let animationBlock = {
            self.videoView.transform = transform
            self.videoView.frame = targetFrame
            
            let caTransform = isDeviceLandscape ? CATransform3DMakeRotation(0, 0, 0, 1) : CATransform3DIdentity
            self.avLayer.transform = caTransform
            self.avLayer.frame = self.videoView.bounds
        }

        if animated {
            UIView.animate(withDuration: 0.3, animations: animationBlock)
        } else {
            animationBlock()
        }
    }
    
    private func layoutZoomExpandedView(animated: Bool) {
        let isDeviceLandscape = isDeviceInLandscape()
        let transform: CGAffineTransform = isDeviceLandscape ? CGAffineTransform(rotationAngle: .pi / 2) : .identity

        if !isDeviceLandscape {
            zoomLandscapeLeadingConstraint?.isActive = false
            zoomLandscapeCenterYConstraint?.isActive = false
            zoomLandscapeWidthConstraint?.isActive = false
            zoomPortraitLeadingConstraint?.isActive = true
            zoomPortraitTrailingConstraint?.isActive = true
            zoomPortraitBottomConstraint?.isActive = true
        } else {
            zoomPortraitLeadingConstraint?.isActive = false
            zoomPortraitTrailingConstraint?.isActive = false
            zoomPortraitBottomConstraint?.isActive = false
            zoomLandscapeLeadingConstraint?.isActive = true
            zoomLandscapeCenterYConstraint?.isActive = true
            zoomLandscapeWidthConstraint?.isActive = true
        }

        let animationBlock = {
            self.zoomExpandedView.transform = transform
            self.zoomExpandedView.superview?.layoutIfNeeded()
        }

        if animated {
            UIView.animate(withDuration: 0.3, animations: animationBlock)
        } else {
            animationBlock()
        }

        layoutZoomIcons()
    }
    
    private func layoutStatusView(animated: Bool) {
        let isDeviceLandscape = isDeviceInLandscape()
        let transform: CGAffineTransform = isDeviceLandscape ? CGAffineTransform(rotationAngle: .pi / 2) : .identity

        if !isDeviceLandscape {
            statusLandscapeTrailingConstraint?.isActive = false
            statusLandscapeCenterYConstraint?.isActive = false
            statusLandscapeWidthConstraint?.isActive = false
            statusPortraitLeadingConstraint?.isActive = true
            statusPortraitTrailingConstraint?.isActive = true
            statusPortraitTopConstraint?.isActive = true
        } else {
            statusPortraitLeadingConstraint?.isActive = false
            statusPortraitTrailingConstraint?.isActive = false
            statusPortraitTopConstraint?.isActive = false
            statusLandscapeTrailingConstraint?.isActive = true
            statusLandscapeCenterYConstraint?.isActive = true
            statusLandscapeWidthConstraint?.isActive = true
        }

        let animationBlock = {
            self.statusView.transform = transform
            self.statusView.superview?.layoutIfNeeded()
        }

        if animated {
            UIView.animate(withDuration: 0.3, animations: animationBlock)
        } else {
            animationBlock()
        }
    }
    
    private func layoutRecordingLabelView(animated: Bool) {
        let isDeviceLandscape = isDeviceInLandscape()
        let transform: CGAffineTransform = isDeviceLandscape ? CGAffineTransform(rotationAngle: .pi / 2) : .identity

        recordingLandscapeTopConstraint?.isActive = isDeviceLandscape
        recordingLandscapeTrailingConstraint?.isActive = isDeviceLandscape
        recordingLandscapeWidthConstraint?.isActive = isDeviceLandscape
        recordingLandscapeHeightConstraint?.isActive = isDeviceLandscape
    
        recordingPortraitTopConstraint?.isActive = !isDeviceLandscape
        recordingPortraitCenterXConstraint?.isActive = !isDeviceLandscape
        recordingPortraitWidthConstraint?.isActive = !isDeviceLandscape
        recordingPortraitHeightConstraint?.isActive = !isDeviceLandscape

        recordingLabelView.backgroundColor = isDeviceLandscape ? UIColor(named: "AlphaBlack25") : .clear
        let animationBlock = {
            self.recordingLabelView.transform = transform
            self.recordingLabelView.superview?.layoutIfNeeded()
        }

        if animated {
            UIView.animate(withDuration: 0.3, animations: animationBlock)
        } else {
            animationBlock()
        }
    }

    private func setupFadeViews() {
        let fadeWidth: CGFloat = 48

        // Setup left fade view
        leftFadeView.frame = CGRect(x: 0, y: 0, width: fadeWidth, height: collectionView.bounds.height)
        let leftGradient = CAGradientLayer()
        leftGradient.frame = leftFadeView.bounds
        leftGradient.colors = [UIColor.white.withAlphaComponent(1).cgColor,
                               UIColor.white.withAlphaComponent(0).cgColor]
        leftGradient.startPoint = CGPoint(x: 0, y: 0.5)
        leftGradient.endPoint = CGPoint(x: 1, y: 0.5)
        leftFadeView.layer.mask = leftGradient
        leftFadeView.isUserInteractionEnabled = false
        leftFadeView.backgroundColor = UIColor(named: "GrayBackground")
        bottomView.addSubview(leftFadeView) // Add on top of collectionView

        // Setup right fade view
        rightFadeView.frame = CGRect(x: bottomView.bounds.maxX - fadeWidth, y: 0, width: fadeWidth, height: collectionView.bounds.height)
        let rightGradient = CAGradientLayer()
        rightGradient.frame = rightFadeView.bounds
        rightGradient.colors = [UIColor.white.withAlphaComponent(0).cgColor,
                                UIColor.white.withAlphaComponent(1).cgColor]
        rightGradient.startPoint = CGPoint(x: 0, y: 0.5)
        rightGradient.endPoint = CGPoint(x: 1, y: 0.5)
        rightFadeView.layer.mask = rightGradient
        rightFadeView.backgroundColor = UIColor(named: "GrayBackground")
        rightFadeView.isUserInteractionEnabled = false
        bottomView.addSubview(rightFadeView)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return subModes.count
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        if indexPath.item == 0 || indexPath.item == 1 {
//            return CGSize(width: 65, height: 56)
//        } else {
//            return CGSize(width: 96, height: 56)
//        }
        
        return CGSize(width: 115, height: 56)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SubModeCell", for: indexPath) as! SubModeCell
        let mode = subModes[indexPath.item]
        let isSelected = indexPath.item == selectedSubModeIndex
        cell.configure(with: mode, isSelected: isSelected)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let originIndex = selectedSubModeIndex
        selectedSubModeIndex = indexPath.item
        centerItem(at: indexPath, animated: true)
        collectionView.reloadData()
        
        setPhotoAndVideoMode(originIndex: originIndex, valueIndex: selectedSubModeIndex)
        print("Selected item at index: \(indexPath.item), offset = \(collectionView.contentOffset.x), contentSize = \(collectionView.contentSize.width)")
    }

    func centerItem(at indexPath: IndexPath, animated: Bool) {
        guard indexPath.item < subModes.count else {
            print("Invalid index: \(indexPath.item)")
            return
        }
        let itemWidth: CGFloat = 115
        let spacing: CGFloat = 5
        let inset = collectionView.contentInset.left
        // Center of the item: index * (width + spacing) + width / 2
        let itemCenterX = CGFloat(indexPath.item) * (itemWidth + spacing) + itemWidth / 2
        // Offset to center the item in the view: itemCenterX - bounds.width / 2
        let offsetX = itemCenterX - collectionView.bounds.width / 2
        // Clamp offset to keep content within bounds
        let maxOffsetX = max(0, collectionView.contentSize.width - collectionView.bounds.width + collectionView.contentInset.right)
        let clampedOffsetX = min(max(-inset, offsetX), maxOffsetX)
        // Use animation with a smooth duration if animated is true
        if animated {
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
                self.collectionView.setContentOffset(CGPoint(x: clampedOffsetX, y: 0), animated: false)
                self.collectionView.layoutIfNeeded()
            }, completion: nil)
        } else {
            collectionView.setContentOffset(CGPoint(x: clampedOffsetX, y: 0), animated: false)
        }
    }

    func didSnapToItem(at index: Int) {
        guard index < subModes.count else {
            print("Invalid snap index: \(index)")
            return
        }
        let originIndex = selectedSubModeIndex
        selectedSubModeIndex = index
        setPhotoAndVideoMode(originIndex: originIndex, valueIndex: index)
        collectionView.reloadData()
        centerItem(at: IndexPath(item: index, section: 0), animated: true)
        
    }

    @objc private func onShootButtonTapped(_ sender: UIButton) {
        print("Shoot button tapped")
        // TODO: Implement shoot action (e.g., capture photo or start/stop video)
        if isVideoMode {
            isRecording.toggle()
            updateModeImage()
            setVisibleUIWhenRecording()
            let currentMode = settingsWrapper.getCurrentSettingValue(byName: "Video Mode")
            print("Video mode: \(isRecording ? "Started recording" : "Stopped recording") \(currentMode)")

            if isRecording {
                AudioServicesPlaySystemSound(SystemSoundID(1117))
                if currentMode == "Timelapse" {
                    controlWrapper.startTimelapseRecord()
                } else {
                    controlWrapper.startMovieRecord()
                }
            } else {
                AudioServicesPlaySystemSound(SystemSoundID(1118))
                if currentMode == "Timelapse" {
                    controlWrapper.stopTimelapseRecord()
                } else {
                    controlWrapper.stopMovieRecord()
                }
                self.avLayer.flush()
            }
            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
//                print("start resume")
//                // self.isPause = false
//                // self.PVRun = true
//                // self.runPreview()
//            }
            // TODO: Implement start/stop recording logic
        } else {
            // TODO: Implement photo capture logic
            print("Photo mode: Captured photo")
            AudioServicesPlaySystemSound(SystemSoundID(1108))
            // AppUtility.playShutterSound()
            controlWrapper.captureImage()
        }
    }

    @objc private func onMediaButtonTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "toMedia", sender: nil)
    }
    
    @objc private func onPreferenceButtonTapped(_ sender: UIButton) {
        print("Preference button tapped")
        performSegue(withIdentifier: "toPreference", sender: nil)
        // TODO: Implement preference action (e.g., open settings)
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "movieRecordElapsedTimeInSeconds" {
            if let newValue = change?[.newKey] as? UInt {
                let timeString = translateSecsToString(seconds: newValue)
                
                DispatchQueue.main.async {
                    self.recordingLabel.text = timeString
                }
            }
        } else if keyPath == "finishedAction" {
            if let newValue = change?[.newKey] as? UInt {
                if newValue == 10 {
                    print("Current value: \(newValue)")
                    // self.controlWrapper.stopPreview()
                   //  showHideLoadingBar(isShow: false)
                    // PVRun = true;
                    // isPause = false;
                    // self.runPreview()
                }
            }
            
        } else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toSettings",
           let setttingsVC = segue.destination as? SettingsViewController {
            setttingsVC.bluetoothManager = self.bluetoothManager
            setttingsVC.deviceCommandManager = self.deviceCommandManager
        } else if segue.identifier == "toPreference",
                 let preferenceVC = segue.destination as? PreferenceViewController {
           preferenceVC.isFromPreview = true
           preferenceVC.previewIsVideoMode = isVideoMode
           preferenceVC.previewSelectedSubModeIndex = selectedSubModeIndex
       }
    }
    
    func translateSecsToString(seconds: UInt, noSecond: Bool = false) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return noSecond ? String(format: "%02dh %02dm", hours, minutes) : String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
    
    @IBAction func onSettingsButtonTapped(_ sender: Any) {
        performSegue(withIdentifier: "toSettings", sender: nil)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var shouldAutorotate: Bool {
        return false
    }
}


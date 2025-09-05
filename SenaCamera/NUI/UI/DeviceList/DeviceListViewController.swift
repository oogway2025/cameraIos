import UIKit

protocol DeviceListViewControllerDelegate: AnyObject {
    func didRequestAddNewDevice(_ controller: DeviceListViewController)
}

struct Device {
    var name: String
    let isConnected: Bool
    let imageName: String
    let uuid: String
}

class DeviceListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, EditDeviceCellDelegate, RenameDeviceDelegate, DeviceSelectDelegate {
    @IBOutlet weak var labelTitle: UILabel!
    @IBOutlet weak var btnEdit: UIButton!
    
    private var selectedIndex: Int?
    private var firstSelectedIndex: Int?
    
    var isFromHome = false

    weak var delegate: DeviceListViewControllerDelegate?
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    private var devices: [Device] = [
//        Device(name: "Prims2", isConnected: true, imageName: "img_device_prism2"),
//        Device(name: "Phantom Cam", isConnected: false, imageName: "img_device_phantom"),
//        Device(name: "50C", isConnected: false, imageName: "img_device_50c")
    ]
    
    private var tempDevices: [Device] = []

    private let CELLHEIGHT: CGFloat = 124
    private let EDITCELLHEIGHT: CGFloat = 130
    private var tableHeightConstraint: NSLayoutConstraint!
    private var isEdiding: Bool = false
    private var isChanged: Bool = false

    private let connectButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Add New Device", for: .normal)
        button.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        button.titleLabel?.font = AppFonts.hB16
        button.backgroundColor = UIColor(named: "Gray800")
        button.layer.cornerRadius = 24
        button.layer.masksToBounds = true

        let icon = UIImage(named: "ic_common_add_nor")?.withRenderingMode(.alwaysTemplate)
        button.setImage(icon, for: .normal)
        button.tintColor = UIColor(named: "GrayWhite")
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)

        return button
    }()

    private let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Cancel", for: .normal)
        button.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        button.backgroundColor = UIColor(named: "Gray700")
        button.layer.cornerRadius = 12
        button.titleLabel?.font = AppFonts.bB16
        return button
    }()

    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Save", for: .normal)
        button.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        button.backgroundColor = UIColor(named: "GrayWhite")
        button.layer.cornerRadius = 12
        button.titleLabel?.font = AppFonts.bB16
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        labelTitle.font = AppFonts.hB20
        btnEdit.titleLabel?.font = AppFonts.hB16
        btnEdit.contentHorizontalAlignment = .right
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadDevliceList()
        isEdiding = false
        isChanged = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateUI()
        updateSaveButtonState()
    }

    private func loadDevliceList() {
        DeviceManager.shared.loadDevices()
        let savedItems = DeviceManager.shared.devices
        devices = savedItems.map { item in
            Device(
                name: item.deviceName,
                isConnected: item.uuid == AppUtility.lastDeviceUUID && AppUtility.isConnected(), // Or determine actual connection status
                imageName: "img_device_prism2",
                uuid: item.uuid
            )
        }

        tempDevices = devices
        
        if let index = devices.firstIndex(where: { $0.isConnected }) {
            selectedIndex = index
            firstSelectedIndex = index
        }
    }
    
    private func setupTableView() {
        view.addSubview(tableView)
        view.addSubview(connectButton)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = UIColor(named: "GrayBackground")

        tableView.register(DefaultDeviceCell.self, forCellReuseIdentifier: DefaultDeviceCell.identifier)
        tableView.register(EditDeviceCell.self, forCellReuseIdentifier: EditDeviceCell.identifier)

        tableHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: CELLHEIGHT * CGFloat(devices.count))

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 140),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableHeightConstraint,

            connectButton.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 24),
            connectButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            connectButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            connectButton.heightAnchor.constraint(equalToConstant: 64)
        ])

        connectButton.addTarget(self, action: #selector(onAddNewDevice), for: .touchUpInside)
        
        view.addSubview(cancelButton)
        view.addSubview(saveButton)

        NSLayoutConstraint.activate([
            cancelButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cancelButton.trailingAnchor.constraint(equalTo: view.centerXAnchor, constant: -4),
            cancelButton.heightAnchor.constraint(equalToConstant: 56),
            cancelButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48),

            saveButton.leadingAnchor.constraint(equalTo: view.centerXAnchor, constant: 4),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 56),
            saveButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -48)
        ])

        // Initially hide them
        cancelButton.isHidden = true
        saveButton.isHidden = true

        cancelButton.addTarget(self, action: #selector(onCancelEdit), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(onSaveEdit), for: .touchUpInside)
    }

    private func updateUI() {
        if isEdiding {
            labelTitle.text = "Edit"
            btnEdit.setTitle("Delete All", for: .normal)
            btnEdit.titleLabel?.font = AppFonts.hB16
            btnEdit.setTitleColor(UIColor(named: "PrimaryDefault"), for: .normal)
        } else {
            labelTitle.text = "My Devices"
            btnEdit.setTitle("Edit", for: .normal)
            btnEdit.isEnabled = true
            btnEdit.setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        }

        connectButton.isHidden = isEdiding
        cancelButton.isHidden = !isEdiding
        saveButton.isHidden = !isEdiding
    
        tableView.separatorStyle = isEdiding ? .none : .singleLine

        let cellHeight = isEdiding ? EDITCELLHEIGHT : CELLHEIGHT
        let contentHeight = cellHeight * CGFloat(devices.count)

        let screenHeight = UIScreen.main.bounds.height
        let topMargin: CGFloat = 140
        let bottomMargin: CGFloat = 24 + 64 + 30 // button height + spacing + bottom inset
        let maxTableHeight = screenHeight - topMargin - bottomMargin

        tableHeightConstraint.constant = min(contentHeight, maxTableHeight)

        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }

        tableView.reloadSections(IndexSet(integer: 0), with: .fade)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return devices.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return isEdiding ? EDITCELLHEIGHT : CELLHEIGHT
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let device = devices[indexPath.row]

        if isEdiding {
            let cell = tableView.dequeueReusableCell(withIdentifier: EditDeviceCell.identifier, for: indexPath) as! EditDeviceCell
            cell.configure(device: device)
            cell.delegate = self
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: DefaultDeviceCell.identifier, for: indexPath) as! DefaultDeviceCell
            cell.configure(with: device.name, isConnected: device.isConnected, imageName: device.imageName)
            cell.selectionStyle = .none
            cell.applyRoundedCorners(indexPath: indexPath, totalRows: devices.count)
            cell.setSelectedState(indexPath.row == selectedIndex)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("Selected device: \(devices[indexPath.row].name)")
        
        if isEdiding { return } // Ignore selection in edit mode

        selectedIndex = indexPath.row
        tableView.reloadData()
    }

    private func updateCurrentConnectedDevice() {
        if selectedIndex == firstSelectedIndex {
            return
        }
        
        if selectedIndex! >= devices.count {
            selectedIndex = 0
        }
        
        DeviceManager.shared.loadDevices()
        let currentSelectedDeviceItem = devices[selectedIndex ?? 0]
        var currentDevice = DeviceManager.shared.devices.first(where: {$0.uuid ==  currentSelectedDeviceItem.uuid})
        currentDevice?.date = Date()
        guard let uDevice = currentDevice else {
            return
        }
        DeviceManager.shared.updateDevice(uDevice)
        AppUtility.lastDeviceUUID = uDevice.uuid
        AppUtility.wifiSSID = uDevice.ssid
        AppUtility.wifiPassword = uDevice.password
    }
    
    @IBAction func onBack(_ sender: Any) {
        if isChanged {
            showUnsavedChangesModal {
                self.isEdiding = false
                self.devices = self.tempDevices
                self.isChanged = false
                self.updateCurrentConnectedDevice()
                self.navigationController?.popViewController(animated: true)
            }
        } else {
            updateCurrentConnectedDevice()
            navigationController?.popViewController(animated: true)
        }
    }

    @IBAction func onEdit(_ sender: Any) {
        if !isEdiding {
            isEdiding.toggle()
            updateUI()
        } else {
            isChanged = true
            updateSaveButtonState()
            devices.removeAll()
            btnEdit.isEnabled = false
            tableView.reloadData()
        }
    }

    @objc private func onAddNewDevice() {
        // performSegue(withIdentifier: "toDeviceSelect", sender: nil)
        //delegate?.didRequestAddNewDevice(self)
        isFromHome = true
        performSegue(withIdentifier: "toConnecting", sender: nil)
    }
    
    @objc private func onCancelEdit() {
        if isChanged {
            showUnsavedChangesModal {
                self.isEdiding = false
                self.devices = self.tempDevices
                self.isChanged = false
                self.updateUI()
                self.updateSaveButtonState()
            }
        } else {
            isEdiding = false
            updateUI()
        }
    }

    private func showUnsavedChangesModal(onContinue: @escaping () -> Void) {
        let modal = CommonConfirmPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Unsaved Changes"
        modal.contentString = "There are unsaved changes. Do you want to continue?"
        modal.btnOkString = "Continue"
        present(modal, animated: true, completion: nil)
    }

    @objc private func onSaveEdit() {
        print("Saving changes...")
        // Update DeviceManager with current devices
        let currentDeviceUUIDs = Set(devices.map { $0.uuid })
        let updatedDeviceItems = DeviceManager.shared.devices.filter { currentDeviceUUIDs.contains($0.uuid) }
        let finalDeviceItems = updatedDeviceItems.map { item in
            // Update device name if changed
            if let updatedDevice = devices.first(where: { $0.uuid == item.uuid }) {
                return DeviceItem(
                    uuid: item.uuid,
                    deviceName: updatedDevice.name,
                    productId: item.productId,
                    date: item.date,
                    ssid: item.ssid,
                    password: item.password,
                    serialNumber: item.serialNumber,
                    isFirstUse: item.isFirstUse,
                    isPasswordConfirmed: item.isPasswordConfirmed
                )
            }
            return item
        }
        
        // Update DeviceManager using setDevices
        DeviceManager.shared.setDevices(finalDeviceItems)
        
        // Clear lastDeviceUUID if the last connected device was deleted
        if let lastUUID = AppUtility.lastDeviceUUID,
           !finalDeviceItems.contains(where: { $0.uuid == lastUUID }) {
            AppUtility.lastDeviceUUID = nil
        }
        
        if devices.isEmpty {
            // delegate?.didRequestAddNewDevice(self)
            performSegue(withIdentifier: "toConnecting", sender: nil)
        } else {
            isChanged = false
            updateSaveButtonState()
            tempDevices = devices // Save the state
            isEdiding = false
            updateUI()
        }
    }
    
    func editItemTapped(on cell: EditDeviceCell) {
        if let indexPath = tableView.indexPath(for: cell) {
            let device = devices[indexPath.row]
            
            let renameVC = RenameDeviceViewController()
            renameVC.delegate = self
            renameVC.modalPresentationStyle = .overFullScreen
            renameVC.modalTransitionStyle = .coverVertical
            renameVC.currentName = device.name
            renameVC.indexPath = indexPath
            present(renameVC, animated: true, completion: nil)
        }
    }

    func didRenameDevice(to newName: String, at indexPath: IndexPath) {
        devices[indexPath.row].name = newName
        isChanged = true
        updateSaveButtonState()
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    func deleteItemTapped(on cell: EditDeviceCell) {
        if let indexPath = tableView.indexPath(for: cell) {
            let device = devices[indexPath.row]
            print("Delete tapped on: \(device.name)")
            devices.remove(at: indexPath.row)
            if devices.isEmpty {
                btnEdit.isEnabled = false
            }

            isChanged = true
            updateSaveButtonState()
            tableView.reloadData()
        }
    }
    
    func didSelectDevice(_ device: Device) {
        devices.append(device)
        tempDevices.append(device)
        isEdiding = false
        isChanged = false
        updateUI()
        updateSaveButtonState()
    }

    private func updateSaveButtonState() {
        saveButton.isEnabled = isChanged
        saveButton.alpha = isChanged ? 1.0 : 0.5
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDeviceSelect",
           let nav = segue.destination as? UINavigationController,
           let deviceSelectVC = nav.topViewController as? DeviceSelectViewController {
            deviceSelectVC.delegate = self
        } else if let deviceSelectVC = segue.destination as? DeviceSelectViewController {
            deviceSelectVC.delegate = self
        }
        
        if segue.identifier == "toConnecting",
           let navController = segue.destination as? UINavigationController,
           let connectingVC = navController.viewControllers.first as? ConnectingViewController {
            connectingVC.isFromHome = isFromHome
        }
    }
}

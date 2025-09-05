// SettingsViewController.swift
import UIKit

class SettingsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var titleLabel: UILabel!

    public var bluetoothManager = BluetoothManager()
    public var deviceCommandManager: DeviceCommandManager?
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    let items = [
        ("Device Settings", UIImage(named: "ic_set_devicesetiing_nor"), UIImage(named: "ic_common_arrow_right_nor")),
        ("Firmware Update", UIImage(named: "ic_set_firmware_nor"), UIImage(named: "ic_common_arrow_right_nor")),
        ("Clear Cache", UIImage(named: "ic_set_clear_nor"), UIImage(named: "ic_common_arrow_right_nor")),
        ("Help & Guide", UIImage(named: "ic_set_help_nor"), UIImage(named: "ic_common_arrow_right_nor"))
    ]
    
    var isConnected: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20

        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        isConnected = AppUtility.isConnected()
        tableView.reloadData()
    }


    func checkFirmwareVersion() -> Bool {
        var ret = false
    
        if (AppUtility.currentFirmwareVersion == "" || AppUtility.latestFirmwareVersion == "")
        {
            return false
        }
            
        if (AppUtility.currentFirmwareVersion != AppUtility.latestFirmwareVersion) {
            ret = true
        } else {
            print("Firmware is latest")
        }
        
        return ret
    }
    
    private func setupTableView() {
        view.addSubview(tableView) // ✅ Add tableView to view hierarchy

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor) // or safeAreaLayoutGuide.bottomAnchor
        ])

        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear
        // tableView.separatorStyle = .none
        tableView.separatorColor = .white.withAlphaComponent(0.05)
        tableView.separatorInset = .zero
        tableView.register(SettingsItemCell.self, forCellReuseIdentifier: SettingsItemCell.identifier)
        tableView.rowHeight = 96
    }

//    private func showLowBatteryModal(onContinue: @escaping () -> Void) {
//        let modal = LowBatteryPopupViewController()
//        modal.modalPresentationStyle = .overFullScreen
//        modal.modalTransitionStyle = .coverVertical
//        modal.onContinue = onContinue
//        modal.topTitle = "Device is Not Connected"
//        modal.contentString = "Connect your device to access all the features in the app."
//        modal.btnOkString = "Ok"
//        present(modal, animated: true, completion: nil)
//    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if !isConnected && (indexPath.row == 0 || indexPath.row == 1) {
            return
        }
        
        switch indexPath.row {
            case 0: // Device Settings
                performSegue(withIdentifier: "toDeviceSettings", sender: nil)
            case 1: // Device Settings
                performSegue(withIdentifier: "toFirmwareUpdate", sender: nil)
            case 2: // Clear Cache
                performSegue(withIdentifier: "toClearCache", sender: nil)
            case 3: // Help & Guide
                performSegue(withIdentifier: "toHelpGuide", sender: nil)
                // Add more cases as needed for other items
            default:
                break
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: SettingsItemCell.identifier, for: indexPath) as? SettingsItemCell else {
            return UITableViewCell()
        }

        let (title, leftImage, rightImage) = items[indexPath.row]

        if indexPath.row == 1 && checkFirmwareVersion() {
            cell.setUpdateButton(leftImage: leftImage, title: title, buttonTitle: "Update")
        } else {
            cell.configure(leftImage: leftImage, title: title, rightImage: rightImage)
        }

        cell.selectionStyle = .none
        
        return cell
    }

    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toClearCache",
           let clearCacheVC = segue.destination as? ClearCacheViewController {
            // clearCacheVC.someProperty = value
        }
        
        if segue.identifier == "toFirmwareUpdate",
           let firmwareUpdateVC = segue.destination as? FirmwareUpdateViewController {
            firmwareUpdateVC.bluetoothManager = self.bluetoothManager
            firmwareUpdateVC.deviceCommandManager = self.deviceCommandManager
        }
    }
}

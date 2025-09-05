import UIKit

protocol DeviceSelectDelegate: AnyObject {
    func didSelectDevice(_ device: Device)
}

struct DeviceModel {
    var name: String
    let subLabel: String
    let imageName: String
}

class DeviceSelectViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet weak var labelTitle: UILabel!

    weak var delegate: DeviceSelectDelegate?
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    private var deviceModels: [DeviceModel] = [
        DeviceModel(name: "Prims2", subLabel: "Action Cam", imageName: "img_device_prism2"),
        DeviceModel(name: "Phantom Cam", subLabel: "Smart Helmet", imageName: "img_device_phantom"),
        DeviceModel(name: "50C", subLabel: "Headset", imageName: "img_device_50c"),
        DeviceModel(name: "10C Evo", subLabel: "Headset", imageName: "img_device_10c_evo")
    ]
    
    private let CELLHEIGHT: CGFloat = 146
    private var tableHeightConstraint: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        labelTitle.font = AppFonts.hB20
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    private func setupTableView() {
        view.addSubview(tableView)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor(named: "GrayBackground")

        tableView.register(DeviceModelCell.self, forCellReuseIdentifier: DeviceModelCell.identifier)

        tableHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: CELLHEIGHT * CGFloat(deviceModels.count))

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 140),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableHeightConstraint
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return deviceModels.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return CELLHEIGHT
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.01
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let device = deviceModels[indexPath.row]

        let cell = tableView.dequeueReusableCell(withIdentifier: DeviceModelCell.identifier, for: indexPath) as! DeviceModelCell
        cell.configure(with: device.name, subLabel: device.subLabel, imageName: device.imageName)
        cell.selectionStyle = .none
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selected = deviceModels[indexPath.row]
        
        let newDevice = Device(name: selected.name, isConnected: false, imageName: selected.imageName, uuid: "")

        delegate?.didSelectDevice(newDevice)
        navigationController?.popViewController(animated: true)
    }

    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

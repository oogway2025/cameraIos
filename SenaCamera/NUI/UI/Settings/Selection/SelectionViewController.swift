class SelectionViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var titleLabel: UILabel!
    private let tableView = UITableView()

    var titleText: String = "Select Option"
    var options: [String] = []
    var selectedOption: String = ""
    var onOptionSelected: ((String, Int) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        titleLabel.text = titleText
        setupTableView()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = 96
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor(named: "Gray850")
        tableView.layer.cornerRadius = 24
        tableView.register(SelectionCell.self, forCellReuseIdentifier: "SelectionCell")

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return options.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "SelectionCell", for: indexPath) as? SelectionCell else {
            return UITableViewCell()
        }
        let option = options[indexPath.row]
        let isSelected = (option == selectedOption)
        cell.configure(language: option, isSelected: isSelected)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedOption = options[indexPath.row]
        tableView.reloadData()
//        onOptionSelected?(selectedOption, indexPath.row)
//        navigationController?.popViewController(animated: true)
    }

    @IBAction func onBack(_ sender: Any) {
        if let selectedIndex = options.firstIndex(of: selectedOption) {
            onOptionSelected?(selectedOption, selectedIndex)
        }
        navigationController?.popViewController(animated: true)
    }
}

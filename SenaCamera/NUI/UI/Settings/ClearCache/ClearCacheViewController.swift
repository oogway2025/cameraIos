// SettingsViewController.swift
import UIKit

class ClearCacheViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!
    
    private var storageView: UIView!
    private var infoView: UIView!
    
    private var sizeLabel: UILabel!
    
    private var clearCacheButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        titleLabel.font = AppFonts.hB20
        
        setupStorageView()
        setupInfoView()
        setupUpdateButton()
    }

    private func setupStorageView() {
        storageView = UIView()
        storageView.translatesAutoresizingMaskIntoConstraints = false
        storageView.backgroundColor = UIColor(named: "Gray850")
        storageView.layer.cornerRadius = 24
        view.addSubview(storageView)

        NSLayoutConstraint.activate([
            storageView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            storageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            storageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            storageView.heightAnchor.constraint(equalToConstant: 96)
        ])

        // Left label ("Storage")
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Storage"
        titleLabel.textColor = .white
        titleLabel.font = AppFonts.bM18
        storageView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: storageView.leadingAnchor, constant: 24),
            titleLabel.centerYAnchor.constraint(equalTo: storageView.centerYAnchor)
        ])

        // Right label ("455.58 MB")
        sizeLabel = UILabel()
        sizeLabel.translatesAutoresizingMaskIntoConstraints = false
        sizeLabel.text = "" // You can update dynamically later
        sizeLabel.textColor = UIColor(named: "PrimaryDefault")
        sizeLabel.font = AppFonts.bM16
        storageView.addSubview(sizeLabel)

        NSLayoutConstraint.activate([
            sizeLabel.trailingAnchor.constraint(equalTo: storageView.trailingAnchor, constant: -24),
            sizeLabel.centerYAnchor.constraint(equalTo: storageView.centerYAnchor)
        ])
        
        updateCacheLabel()
    }
    
    private func updateCacheLabel() {
        sizeLabel.text = getCacheSize()
    }
    
    private func setupInfoView() {
        infoView = UIView()
        infoView.translatesAutoresizingMaskIntoConstraints = false
        infoView.backgroundColor = .clear
        view.addSubview(infoView)

        NSLayoutConstraint.activate([
            infoView.topAnchor.constraint(equalTo: storageView.bottomAnchor, constant: 24),
            infoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            infoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        infoView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: infoView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: infoView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: infoView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: infoView.trailingAnchor)
        ])

        // First sentence
        stackView.addArrangedSubview(makeInfoRow(
            iconName: "ic_common_info",
            text: "You must allow permissions before you can use the app. Please allow in your phone settings."
        ))
    }
    
    private func makeInfoRow(iconName: String, text: String) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.alignment = .top
        container.spacing = 8
        container.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView()
        iconView.image = UIImage(named: iconName)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24)
        ])

        let label = UILabel()
        label.text = text
        label.textColor = UIColor(named: "Gray300")
        label.font = AppFonts.bR16
        AppUtility.applyLineHeight(label: label, text: text, lineHeightMultiplier: 1.5)
        label.textAlignment = .left
        label.numberOfLines = 0

        container.addArrangedSubview(iconView)
        container.addArrangedSubview(label)

        return container
    }
    
    private func setupUpdateButton() {
        clearCacheButton = UIButton(type: .system)
        clearCacheButton.translatesAutoresizingMaskIntoConstraints = false
        clearCacheButton.setTitle("Clear Cache", for: .normal)
        clearCacheButton.titleLabel?.font = AppFonts.hB18
        clearCacheButton.setTitleColor(UIColor(named: "Gray900"), for: .normal)
        clearCacheButton.backgroundColor = UIColor(named: "PrimaryDefault")
        clearCacheButton.layer.cornerRadius = 16
        clearCacheButton.addTarget(self, action: #selector(onClearCacheTapped), for: .touchUpInside)

        view.addSubview(clearCacheButton)

        NSLayoutConstraint.activate([
            clearCacheButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            clearCacheButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            clearCacheButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -48),
            clearCacheButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    private func showClearCacheModal(onContinue: @escaping () -> Void) {
        let modal = CommonOnBtnPopupViewController()
        modal.modalPresentationStyle = .overFullScreen
        modal.modalTransitionStyle = .coverVertical
        modal.onContinue = onContinue
        modal.topTitle = "Clear Cache"
        modal.contentString = "Do you wish to delete this file?"
        modal.btnOkString = "Delete"
        present(modal, animated: true, completion: nil)
    }
    
    private func getCacheSize() -> String {
        let cachePath = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first!
        let url = URL(fileURLWithPath: cachePath)

        var size: UInt64 = 0

        if let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [], errorHandler: nil) {
            for case let fileURL as URL in enumerator {
                if let fileSize = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    size += UInt64(fileSize)
                }
            }
        }

        var ret =  byteCountFormatter.string(fromByteCount: Int64(size))
        
        if (ret == "Zero KB")
        {
            ret = "0.0 MB"
        }
        
        return ret
    }

    private let byteCountFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB]
        formatter.countStyle = .file
        return formatter
    }()
    
    @objc private func onClearCacheTapped() {
        showClearCacheModal {
            let cachePath = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first!

            do {
                let files = try FileManager.default.contentsOfDirectory(atPath: cachePath)
                for file in files {
                    let filePath = (cachePath as NSString).appendingPathComponent(file)
                    try FileManager.default.removeItem(atPath: filePath)
                }
                print("✅ Cache cleared")
            } catch {
                print("❌ Failed to clear cache: \(error)")
            }

            // Update UI
            self.updateCacheLabel()
        }
    }
    
    @IBAction func onBack(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

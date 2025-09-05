import UIKit

enum AppButtonType {
    case `default`
    case white
    case gray
}

class AppButton: UIButton {

    private var type: AppButtonType = .default

    init(type: AppButtonType) {
        self.type = type
        super.init(frame: .zero)
        setupStyle()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupStyle()
    }

    override var isEnabled: Bool {
        didSet {
            updateBackgroundColor()
        }
    }

    private func setupStyle() {
        translatesAutoresizingMaskIntoConstraints = false
        titleLabel?.font = AppFonts.hB18
        layer.cornerRadius = 16

        setTitleColor(UIColor(named: "Gray400"), for: .disabled)

        updateBackgroundColor()
        updateTextColor()
    }

    private func updateBackgroundColor() {
        if !isEnabled {
            backgroundColor = UIColor(named: "Gray700")
            return
        }

        switch type {
        case .default:
            backgroundColor = UIColor(named: "PrimaryDefault")
        case .white:
            backgroundColor = .white
        case .gray:
            backgroundColor = UIColor(named: "Gray700")
        }
    }

    private func updateTextColor() {
        switch type {
        case .default, .white:
            setTitleColor(UIColor(named: "Gray900"), for: .normal)
        case .gray:
            setTitleColor(UIColor(named: "GrayWhite"), for: .normal)
        }
    }
}


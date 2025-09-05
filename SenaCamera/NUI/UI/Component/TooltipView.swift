import UIKit

class TooltipView: UIView {
    private let label = UILabel()
    private let closeButton = UIButton(type: .custom)
    private let arrowHeight: CGFloat = 6 // Per requirement
    private var arrowLayer: CAShapeLayer?
    private var backgroundLayer: CAShapeLayer?

    init(text: String) {
        super.init(frame: .zero)
        backgroundColor = .clear
        layer.masksToBounds = false
        layer.zPosition = 2000
        setupLabel(text: text)
        setupCloseButton()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLabel(text: String) {
        label.text = text
        label.textColor = .white
        label.font = AppFonts.bR16
        label.numberOfLines = 1
        label.clipsToBounds = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.zPosition = 2002
        addSubview(label)
    }

    private func setupCloseButton() {
        let image = UIImage(named: "ic_common_close_nor") ?? UIImage(systemName: "xmark.circle.fill")
        closeButton.setImage(image, for: .normal)
        closeButton.tintColor = .white
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.layer.zPosition = 2003
        addSubview(closeButton)
    }

    private func setupConstraints() {
        let verticalPadding: CGFloat = 10 // Centers label in 48pt height
        NSLayoutConstraint.activate([
            closeButton.centerYAnchor.constraint(equalTo: label.centerYAnchor),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32),

            label.topAnchor.constraint(equalTo: topAnchor, constant: arrowHeight + 6),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -verticalPadding)
        ])
    }

    private func addArrow() {
        arrowLayer = CAShapeLayer()
        guard let arrowLayer = arrowLayer else { return }
        let arrowPath = UIBezierPath()
        let midX = bounds.width / 8
        print("TooltipView bounds in addArrow: \(bounds)")

        arrowPath.move(to: CGPoint(x: midX - 8, y: arrowHeight))
        arrowPath.addLine(to: CGPoint(x: midX, y: 0))
        arrowPath.addLine(to: CGPoint(x: midX + 8, y: arrowHeight))
        arrowPath.close()

        arrowLayer.path = arrowPath.cgPath
        arrowLayer.fillColor = UIColor(named: "PointOrange")?.cgColor ?? UIColor.orange.cgColor
        arrowLayer.zPosition = 2001
        layer.insertSublayer(arrowLayer, at: UInt32(layer.sublayers?.count ?? 0))
    }

    private func addBackgroundLayer() {
        backgroundLayer = CAShapeLayer()
        guard let backgroundLayer = backgroundLayer else { return }
        let rect = bounds.insetBy(dx: 0, dy: arrowHeight)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 10)
        backgroundLayer.path = path.cgPath
        backgroundLayer.fillColor = UIColor(named: "PointOrange")?.cgColor ?? UIColor.orange.cgColor
        backgroundLayer.zPosition = 2000
        backgroundLayer.borderWidth = 1
        backgroundLayer.borderColor = UIColor.red.cgColor
        layer.insertSublayer(backgroundLayer, at: 0)
    }

    private func updateLayers() {
        arrowLayer?.removeFromSuperlayer()
        backgroundLayer?.removeFromSuperlayer()
        addBackgroundLayer()
        addArrow()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        print("TooltipView layoutSubviews bounds: \(bounds)")
        print("Label frame: \(label.frame), zPosition: \(label.layer.zPosition)")
        print("CloseButton frame: \(closeButton.frame), zPosition: \(closeButton.layer.zPosition)")
        updateLayers()
    }

    @objc private func closeTapped() {
        self.removeFromSuperview()
    }

    override var intrinsicContentSize: CGSize {
        let labelSize = label.intrinsicContentSize
        let width = min(max(labelSize.width + 56, 100), 269)
        let height: CGFloat = 54 // Per requirement: 48 (round rect) + 6 (arrow)
        print("TooltipView intrinsicContentSize: \(CGSize(width: width, height: height))")
        return CGSize(width: width, height: height)
    }
}

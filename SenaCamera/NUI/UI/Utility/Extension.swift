import LinkPresentation // Add to imports at the top
import UIKit

extension UIImage {
    func rotated90DegreesClockwise() -> UIImage? {
        let size = CGSize(width: self.size.height, height: self.size.width)

        UIGraphicsBeginImageContextWithOptions(size, false, self.scale)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }

        // Move origin to middle
        context.translateBy(x: size.width / 2, y: size.height / 2)
        // Rotate 90 degrees clockwise
        context.rotate(by: .pi / 2)
        // Draw the image with its center at the origin
        context.scaleBy(x: 1.0, y: -1.0)
        guard let cgImage = self.cgImage else { return nil }
        context.draw(cgImage, in: CGRect(x: -self.size.width / 2,
                                         y: -self.size.height / 2,
                                         width: self.size.width,
                                         height: self.size.height))

        let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return rotatedImage
    }
}

class RoundedProgressView: UIProgressView {
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Set corner radius for track
        layer.cornerRadius = bounds.height / 2 // 2 for 4-point height
        clipsToBounds = true
        
        // Set corner radius for progress sublayer
        if let progressImageView = subviews.first(where: { $0 is UIImageView }) {
            progressImageView.layer.cornerRadius = bounds.height / 2
            progressImageView.clipsToBounds = true
        }
    }
}


// Add this class within PlayViewController or as a separate file
class ImageActivityItemProvider: UIActivityItemProvider, @unchecked Sendable {
    private let image: UIImage
    private let imageName: String
    
    init(image: UIImage, imageName: String) {
        self.image = image
        self.imageName = imageName
        super.init(placeholderItem: image)
    }
    
    override func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return image
    }
    
    override func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = imageName
        metadata.iconProvider = NSItemProvider(object: image as NSItemProviderWriting)
        return metadata
    }
}

class EllipseSpinnerView: UIView {

    private let shapeLayer = CAShapeLayer()
    private var isSetupDone = false

    override func layoutSubviews() {
        super.layoutSubviews()

        if !isSetupDone {
            isSetupDone = true
            setupShape()
            startAnimating()
        }
    }

    private func setupShape() {
        let lineWidth: CGFloat = 3
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth / 2
        let center = CGPoint(x: bounds.midX, y: bounds.midY)

        let circularPath = UIBezierPath(arcCenter: center,
                                        radius: radius,
                                        startAngle: 0,
                                        endAngle: 2 * .pi,
                                        clockwise: true)

        shapeLayer.path = circularPath.cgPath
        shapeLayer.strokeColor = UIColor(named: "PrimaryDefault")?.cgColor ?? UIColor.systemBlue.cgColor
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineWidth = lineWidth
        shapeLayer.lineCap = .round

        layer.addSublayer(shapeLayer)
    }

    private func startAnimating() {
        // Rotation
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.byValue = 2 * CGFloat.pi
        rotation.duration = 2.0  // Slower rotation
        rotation.repeatCount = .infinity
        layer.add(rotation, forKey: "rotate")

        // Stroke head animation
        let headAnimation = CABasicAnimation(keyPath: "strokeStart")
        headAnimation.fromValue = 0
        headAnimation.toValue = 0.25
        headAnimation.duration = 1.0  // Slower
        headAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        // Stroke tail animation
        let tailAnimation = CABasicAnimation(keyPath: "strokeEnd")
        tailAnimation.fromValue = 0
        tailAnimation.toValue = 1
        tailAnimation.duration = 1.0
        tailAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        // Shrink head and tail
        let headShrink = CABasicAnimation(keyPath: "strokeStart")
        headShrink.beginTime = 1.0
        headShrink.fromValue = 0.25
        headShrink.toValue = 1
        headShrink.duration = 1.0
        headShrink.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let tailShrink = CABasicAnimation(keyPath: "strokeEnd")
        tailShrink.beginTime = 1.0
        tailShrink.fromValue = 1
        tailShrink.toValue = 1
        tailShrink.duration = 1.0
        tailShrink.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        // Animation group
        let group = CAAnimationGroup()
        group.animations = [headAnimation, tailAnimation, headShrink, tailShrink]
        group.duration = 2.0
        group.repeatCount = .infinity

        shapeLayer.add(group, forKey: "stroke")
    }

}


class CustomSwitch: UIControl {

    private let backgroundView = UIView()
    private let thumbView = UIView()

    private(set) var isOn: Bool = false

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        updateAppearance(animated: false)
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggle)))
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        updateAppearance(animated: false)
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggle)))
    }

    private func setupViews() {
        self.frame.size = CGSize(width: 40, height: 24)
        layer.cornerRadius = 12
        clipsToBounds = false

        // Background
        backgroundView.frame = bounds
        backgroundView.layer.cornerRadius = 12
        backgroundView.isUserInteractionEnabled = false
        addSubview(backgroundView)

        // Thumb
        thumbView.frame = CGRect(x: 3, y: 3, width: 18, height: 18)
        thumbView.layer.cornerRadius = 9
        thumbView.backgroundColor = UIColor(named: "Gray900")
        thumbView.isUserInteractionEnabled = false
        addSubview(thumbView)
    }

    @objc private func toggle() {
        isOn.toggle()
        updateAppearance(animated: true)
        sendActions(for: .valueChanged)
    }

    public func setOn(_ on: Bool, animated: Bool = true) {
        self.isOn = on
        updateAppearance(animated: animated)
    }

    private func updateAppearance(animated: Bool) {
        let bgColor = isOn ? UIColor(named: "PrimaryDefault") : UIColor(named: "Gray400")
        let thumbX = isOn ? bounds.width - thumbView.bounds.width - 3 : 3

        if animated {
            UIView.animate(withDuration: 0.25) {
                self.backgroundView.backgroundColor = bgColor
                self.thumbView.frame.origin.x = thumbX
            }
        } else {
            self.backgroundView.backgroundColor = bgColor
            self.thumbView.frame.origin.x = thumbX
        }
    }
}


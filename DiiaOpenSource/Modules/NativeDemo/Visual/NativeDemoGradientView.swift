import UIKit

final class NativeDemoGradientView: UIView {
    override class var layerClass: AnyClass {
        NativeDemoGradientLayer.self
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    private var gradientLayer: NativeDemoGradientLayer {
        guard let gradientLayer = layer as? NativeDemoGradientLayer else {
            fatalError("NativeDemoGradientView must use NativeDemoGradientLayer")
        }
        return gradientLayer
    }

    private func configure() {
        accessibilityIdentifier = "nativeDemo.visual.gradient"
        isAccessibilityElement = false
        gradientLayer.colors = [
            NativeDemoVisualStyle.topLilac.cgColor,
            NativeDemoVisualStyle.topBlue.cgColor,
            NativeDemoVisualStyle.midBlue.cgColor,
            NativeDemoVisualStyle.bottomMint.cgColor,
            NativeDemoVisualStyle.bottomYellow.cgColor
        ]
        gradientLayer.locations = [
            NSNumber(value: 0),
            NSNumber(value: 0.28),
            NSNumber(value: 0.52),
            NSNumber(value: 0.76),
            NSNumber(value: 1)
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    }
}

final class NativeDemoGradientLayer: CAGradientLayer {}

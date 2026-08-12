import UIKit

enum NativeDemoVisualStyle {
    static let referenceCanvas = CGSize(width: 390, height: 844)
    static let interfaceStyle: UIUserInterfaceStyle = .light
    static let cardCornerRadius: CGFloat = 20
    static let tabBarHeight: CGFloat = 82
    static let cardOpacity: CGFloat = 0.78

    static let topBlue = UIColor(red: 179.0 / 255.0, green: 211.0 / 255.0, blue: 234.0 / 255.0, alpha: 1)
    static let midBlue = UIColor(red: 189.0 / 255.0, green: 219.0 / 255.0, blue: 230.0 / 255.0, alpha: 1)
    static let bottomMint = UIColor(red: 215.0 / 255.0, green: 237.0 / 255.0, blue: 216.0 / 255.0, alpha: 1)
    static let topLilac = UIColor(red: 193.0 / 255.0, green: 177.0 / 255.0, blue: 226.0 / 255.0, alpha: 1)
    static let bottomYellow = UIColor(red: 247.0 / 255.0, green: 245.0 / 255.0, blue: 207.0 / 255.0, alpha: 1)
    static let cyan = UIColor(red: 149.0 / 255.0, green: 224.0 / 255.0, blue: 230.0 / 255.0, alpha: 1)
    static let paleCard = UIColor(red: 247.0 / 255.0, green: 247.0 / 255.0, blue: 255.0 / 255.0, alpha: 1)
    static let feedCard = UIColor(red: 219.0 / 255.0, green: 233.0 / 255.0, blue: 244.0 / 255.0, alpha: 1)

    static func scale(_ value: CGFloat, for width: CGFloat) -> CGFloat {
        value * width / referenceCanvas.width
    }
}

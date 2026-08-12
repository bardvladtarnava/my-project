import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoVisualStyleTests: XCTestCase {
    func testReferenceCanvasAndScalingUseApprovedCoordinates() {
        XCTAssertEqual(NativeDemoVisualStyle.referenceCanvas, CGSize(width: 390, height: 844))
        XCTAssertEqual(NativeDemoVisualStyle.scale(24, for: 390), 24, accuracy: 0.001)
    }

    func testVisualTokensUseFixedLightPaletteAndMetrics() {
        XCTAssertEqual(NativeDemoVisualStyle.cardCornerRadius, 20)
        XCTAssertEqual(NativeDemoVisualStyle.tabBarHeight, 82)
        XCTAssertEqual(NativeDemoVisualStyle.interfaceStyle, .light)
        XCTAssertEqual(NativeDemoVisualStyle.cardOpacity, 0.78, accuracy: 0.001)
        assertColor(NativeDemoVisualStyle.topBlue, red: 179, green: 211, blue: 234)
        assertColor(NativeDemoVisualStyle.midBlue, red: 189, green: 219, blue: 230)
        assertColor(NativeDemoVisualStyle.bottomMint, red: 215, green: 237, blue: 216)
        assertColor(NativeDemoVisualStyle.topLilac, red: 193, green: 177, blue: 226)
        assertColor(NativeDemoVisualStyle.bottomYellow, red: 247, green: 245, blue: 207)
        assertColor(NativeDemoVisualStyle.cyan, red: 149, green: 224, blue: 230)
        assertColor(NativeDemoVisualStyle.paleCard, red: 247, green: 247, blue: 255)
        assertColor(NativeDemoVisualStyle.feedCard, red: 219, green: 233, blue: 244)
    }

    func testGradientViewUsesStableDiagonalPastelLayer() {
        let view = NativeDemoGradientView()
        view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        view.layoutIfNeeded()

        let layer = try! XCTUnwrap(view.layer as? CAGradientLayer)
        XCTAssertEqual(view.accessibilityIdentifier, "nativeDemo.visual.gradient")
        XCTAssertEqual(layer.startPoint, CGPoint(x: 0, y: 0))
        XCTAssertEqual(layer.endPoint, CGPoint(x: 1, y: 1))
        guard let locations = layer.locations else {
            return XCTFail("Gradient locations are required")
        }
        XCTAssertEqual(locations, [
            NSNumber(value: 0),
            NSNumber(value: 0.28),
            NSNumber(value: 0.52),
            NSNumber(value: 0.76),
            NSNumber(value: 1)
        ])
        XCTAssertEqual(layer.frame, view.bounds)
        XCTAssertEqual(layer.colors?.count, 5)
    }

    private func assertColor(_ color: UIColor, red: CGFloat, green: CGFloat, blue: CGFloat) {
        var actualRed: CGFloat = 0
        var actualGreen: CGFloat = 0
        var actualBlue: CGFloat = 0
        var actualAlpha: CGFloat = 0
        XCTAssertTrue(color.getRed(&actualRed, green: &actualGreen, blue: &actualBlue, alpha: &actualAlpha))
        XCTAssertEqual(actualRed * 255, red, accuracy: 0.001)
        XCTAssertEqual(actualGreen * 255, green, accuracy: 0.001)
        XCTAssertEqual(actualBlue * 255, blue, accuracy: 0.001)
        XCTAssertEqual(actualAlpha, 1, accuracy: 0.001)
    }
}

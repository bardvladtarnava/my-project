import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoQRServiceTests: XCTestCase {
    func testPayloadUsesAndroidDemoPathsAndFreshLowercaseTokens() {
        let repository = NativeDemoRepository()
        let service = NativeDemoQRService()

        let expectedPrefixes = [
            "id-card": "https://diia.app/documents//demo-id-card-1/share/",
            "foreign-passport": "https://diia.app/documents//demo-foreign-passport-1/share/",
            "taxpayer": "https://diia.app/documents//demo-taxpayer-card-1/share/",
            "e-document": "https://diia.app/documents//demo-edocument-1/share/",
            "driver-license": "https://diia.app/documents/driver-license/demo-dl-1/share/"
        ]

        for document in repository.documents {
            let first = service.makePayload(for: document)
            let second = service.makePayload(for: document)
            let prefix = try! XCTUnwrap(expectedPrefixes[document.id])

            XCTAssertTrue(first.hasPrefix(prefix))
            XCTAssertNotEqual(first, second)
            XCTAssertTrue(first.dropFirst(prefix.count).range(of: "^[0-9a-f]{64}$", options: .regularExpression) != nil)
        }
    }

    func testMakeImageRendersAtRequestedSize() {
        let image = NativeDemoQRService().makeImage(
            payload: "https://diia.app/documents//demo-id-card-1/share/0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
            size: CGSize(width: 240, height: 240)
        )

        XCTAssertEqual(image?.size, CGSize(width: 240, height: 240))
    }

    func testSeparateQRPresentationsUseFreshTokensWhileRetryRetainsTheCurrentPayload() throws {
        var renderedPayloads: [String] = []
        let successfulImage = UIGraphicsImageRenderer(size: CGSize(width: 224, height: 224)).image { context in
            UIColor.black.setFill()
            context.cgContext.fill(CGRect(x: 0, y: 0, width: 224, height: 224))
        }
        let service = NativeDemoQRService(imageRenderer: { payload, _ in
            renderedPayloads.append(payload)
            return renderedPayloads.count == 1 ? nil : successfulImage
        })
        let document = try XCTUnwrap(NativeDemoRepository().documents.first)
        let cell = NativeDemoDocumentCell(frame: CGRect(x: 0, y: 0, width: 320, height: 430))
        cell.configure(document: document, qrService: service)
        let codeView = cell.codeView

        XCTAssertTrue(renderedPayloads.isEmpty, "Configuring a hidden reverse face must not spend a QR presentation token.")
        cell.showCode()

        XCTAssertEqual(renderedPayloads.count, 1)
        XCTAssertTrue(codeView.isShowingRenderError)
        XCTAssertEqual(codeView.renderErrorText, "Не вдалося створити QR-код")
        XCTAssertFalse(codeView.retryButton.isHidden)
        XCTAssertNil(codeView.renderedImage)
        XCTAssertFalse(cell.cardFlipShouldReceiveTouch(in: codeView.retryButton))

        codeView.retryButton.sendActions(for: .touchUpInside)

        XCTAssertEqual(renderedPayloads.count, 2)
        XCTAssertEqual(renderedPayloads[1], renderedPayloads[0], "A retry must render the failed presentation payload again.")
        XCTAssertFalse(codeView.isShowingRenderError)
        XCTAssertTrue(codeView.retryButton.isHidden)
        XCTAssertNotNil(codeView.renderedImage)

        let flipElement = try XCTUnwrap(cell.contentView.qrRecursiveFirst(withAccessibilityIdentifier: "nativeDemo.document.flip"))
        XCTAssertTrue(flipElement.accessibilityActivate())
        XCTAssertFalse(cell.isShowingCode)
        cell.showCode()

        XCTAssertEqual(renderedPayloads.count, 3)
        XCTAssertNotEqual(renderedPayloads[2], renderedPayloads[0])
        for payload in [renderedPayloads[0], renderedPayloads[2]] {
            let token = try XCTUnwrap(payload.split(separator: "/").last.map(String.init))
            XCTAssertNotNil(token.range(of: "^[0-9a-f]{64}$", options: .regularExpression))
        }
    }
}

private extension UIView {
    func qrRecursiveFirst(withAccessibilityIdentifier identifier: String) -> UIView? {
        if accessibilityIdentifier == identifier { return self }
        return subviews.lazy.compactMap { $0.qrRecursiveFirst(withAccessibilityIdentifier: identifier) }.first
    }
}

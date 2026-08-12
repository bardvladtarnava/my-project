import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoFeedVisualTests: XCTestCase {
    func testReferenceCriticalSectionsFollowTheApprovedOrderAt390Points() {
        let controller = makeController()

        XCTAssertLessThan(controller.frame(of: .greeting).minY, controller.frame(of: .invincibility).minY)
        XCTAssertLessThan(controller.frame(of: .invincibility).minY, controller.frame(of: .quickActions).minY)
        XCTAssertLessThan(controller.frame(of: .droneBanner).minY, controller.frame(of: .newsHeading).minY)
        XCTAssertGreaterThan(controller.frame(of: .notifications).minY, controller.frame(of: .newsHeading).minY)
    }

    func testReferenceGeometryUsesApprovedMarginsAndCardMetricsAt390Points() {
        let controller = makeController()

        XCTAssertEqual(controller.frame(of: .greeting).height, 30, accuracy: 0.001)
        XCTAssertEqual(controller.frame(of: .invincibility).origin.x, 24, accuracy: 0.001)
        XCTAssertEqual(controller.frame(of: .invincibility).size, CGSize(width: 342, height: 158))
        XCTAssertEqual(controller.frame(of: .invincibility).minY, controller.frame(of: .greeting).maxY + 24, accuracy: 0.001)
        XCTAssertEqual(controller.frame(of: .quickActions).minY, controller.frame(of: .invincibility).maxY + 24, accuracy: 0.001)
        XCTAssertEqual(controller.frame(of: .droneBanner).minY, controller.frame(of: .quickActions).maxY + 24, accuracy: 0.001)
        XCTAssertEqual(controller.frame(of: .droneBanner).size, CGSize(width: 342, height: 204))
        XCTAssertEqual(controller.frame(of: .newsHeading).minY, controller.frame(of: .droneBanner).maxY + 24, accuracy: 0.001)
    }

    func testNilActionsAreInertAndBundledImagesResolveWithoutRemoteURLs() throws {
        let controller = makeController()

        XCTAssertFalse(controller.performAction(for: "drone-line"))
        XCTAssertFalse(controller.performAction(for: "feed-news-1"))
        XCTAssertTrue(controller.routedActionIDs.isEmpty)

        let imageURLs = try controller.resolvedImageURLs.map { try XCTUnwrap($0) }
        XCTAssertEqual(imageURLs.map(\.lastPathComponent), [
            "feed_banner_drone_line.jpg", "feed_news_1.jpg", "feed_news_2.jpg",
            "feed_news_2.jpg", "feed_news_2.jpg", "feed_news_2.jpg", "feed_news_2.jpg"
        ])
        XCTAssertTrue(imageURLs.allSatisfy { $0.isFileURL })
    }

    private func makeController() -> NativeDemoFeedViewController {
        let controller = NativeDemoFeedModule(feed: NativeDemoRepository().feed).viewController()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        return controller
    }
}

import XCTest
import UIKit
import DiiaMVPModule
import DiiaUIComponents
@testable import DiiaOpenSource

final class NativeDemoFeedTests: XCTestCase {
    func testLegacyProviderBuildsCompleteFixtureAndPreservesSourceNilActions() throws {
        let repository = NativeDemoRepository()
        let model = NativeDemoFeedContentProvider(feed: repository.feed).initialModel

        XCTAssertTrue(repository.feed.notifications.allSatisfy { $0.action == nil })
        XCTAssertNil(repository.feed.invincibilityCard.action)
        XCTAssertTrue(repository.feed.quickActions.allSatisfy { $0.action == nil })
        XCTAssertNil(repository.feed.droneLineBanner.action)
        XCTAssertTrue(repository.feed.news.allSatisfy { $0.action == nil })
        XCTAssertTrue(repository.feed.popularServices.allSatisfy { $0.action == nil })

        let topGroup: DSTopGroupOrg = try XCTUnwrap(model.topGroup.first?.parseValue(forKey: "topGroupOrg"))
        let notifications: DSSmallNotificationCarouselModel = try XCTUnwrap(model.body[1].parseValue(forKey: "smallNotificationCarouselOrg"))
        let invincibility: DSWhiteCardModel = try XCTUnwrap(model.body[2].parseValue(forKey: "whiteCardMlc"))
        let quickActions: DSButtonIconRoundedGroupModel = try XCTUnwrap(model.body[3].parseValue(forKey: "btnIconRoundedGroupOrg"))
        let banner: DSImageCardModel = try XCTUnwrap(model.body[4].parseValue(forKey: "imageCardMlc"))
        let news: DSHalvedCardCarouselModel = try XCTUnwrap(model.body[6].parseValue(forKey: "halvedCardCarouselOrg"))
        let services: DSListGroup = try XCTUnwrap(model.body[8].parseValue(forKey: "listItemGroupOrg"))

        XCTAssertEqual(topGroup.titleGroupMlc?.heroText, repository.feed.greeting)
        XCTAssertEqual(model.body.count, 9)
        XCTAssertEqual(notifications.dotNavigationAtm.count, 2)
        XCTAssertEqual(notifications.items.count, 2)
        XCTAssertTrue(notifications.items.allSatisfy { $0.smallNotificationMlc?.action == nil })
        XCTAssertEqual(invincibility.action.type, "nativeDemoNoOp")
        XCTAssertEqual(quickActions.items.count, 3)
        XCTAssertTrue(quickActions.items.allSatisfy { $0.btnIconRoundedMlc.action.type == "nativeDemoNoOp" })
        XCTAssertEqual(banner.action.type, "nativeDemoNoOp")
        XCTAssertEqual(news.dotNavigationAtm.count, 6)
        XCTAssertEqual(news.items.count, 6)
        XCTAssertTrue(news.items.allSatisfy { $0.halvedCardMlc?.action == nil })
        XCTAssertEqual(services.items.count, 3)
        XCTAssertTrue(services.items.allSatisfy { $0.action == nil })
    }

    func testProviderUsesPermanentBundledFeedAssets() throws {
        let bundle = Bundle(for: FeedViewController.self)
        let resourceNames = ["feed_banner_drone_line", "feed_news_1", "feed_news_2"]
        let expectedURLs = try resourceNames.map { name in
            try XCTUnwrap(bundle.url(forResource: name, withExtension: "jpg", subdirectory: "NativeDemoFeed"))
        }
        let model = NativeDemoFeedContentProvider(feed: NativeDemoRepository().feed).initialModel
        let banner: DSImageCardModel = try XCTUnwrap(model.body[4].parseValue(forKey: "imageCardMlc"))
        let news: DSHalvedCardCarouselModel = try XCTUnwrap(model.body[6].parseValue(forKey: "halvedCardCarouselOrg"))
        let emittedURLs = [banner.image] + news.items.compactMap { $0.halvedCardMlc?.image }

        XCTAssertEqual(expectedURLs.map(\.lastPathComponent), ["feed_banner_drone_line.jpg", "feed_news_1.jpg", "feed_news_2.jpg"])
        XCTAssertEqual(banner.image, expectedURLs[0].absoluteString)
        XCTAssertTrue(emittedURLs.allSatisfy { !$0.hasSuffix("/dev/null") })
        XCTAssertTrue(emittedURLs.allSatisfy { $0.hasPrefix("file://") })
    }

    func testConstructorReturnsVisibleLocalFallbackWhenDecodingFails() throws {
        let feed = NativeDemoRepository().feed
        let model = NativeDemoFeedConstructor.buildModel(feed: feed, decoder: FailingFeedDecoder())
        let topGroup: DSTopGroupOrg = try XCTUnwrap(model.topGroup.first?.parseValue(forKey: "topGroupOrg"))
        let fallback: DSTitleLabelMlc = try XCTUnwrap(model.body.first?.parseValue(forKey: "sectionTitleAtm"))

        XCTAssertEqual(topGroup.titleGroupMlc?.heroText, feed.greeting)
        XCTAssertEqual(model.body.count, 1)
        XCTAssertEqual(fallback.label, "Не вдалося завантажити стрічку")
    }

    func testDemoPresenterAvoidsAPIObserversTickerAndNavigation() {
        let view = FeedViewSpy()
        let provider = NativeDemoFeedContentProvider(feed: NativeDemoRepository().feed)
        var factoryCalls = 0
        let presenter = FeedPresenter(
            view: view,
            contentProvider: provider,
            apiClientFactory: {
                factoryCalls += 1
                fatalError("The demo feed must not create an API client")
            }
        )

        presenter.configureView()
        presenter.onViewWillAppear()
        presenter.onViewDidAppear()
        presenter.handleAction(actionModel: DSActionParameter(type: "nativeDemoNoOp"))

        XCTAssertEqual(factoryCalls, 0)
        XCTAssertEqual(view.models.count, 1)
        XCTAssertEqual(view.tickerCallCount, 0)
        XCTAssertTrue(view.openedModules.isEmpty)
        XCTAssertFalse(presenter.isObservingLegacyUpdates)
    }

    func testNativeModuleKeepsAllFixtureActionsInert() {
        let controller = NativeDemoFeedModule(feed: NativeDemoRepository().feed).viewController()
        controller.loadViewIfNeeded()

        XCTAssertFalse(controller.performAction(for: "invincibility"))
        XCTAssertFalse(controller.performAction(for: "scanner"))
        XCTAssertFalse(controller.performAction(for: "feed-service-1"))
        XCTAssertTrue(controller.routedActionIDs.isEmpty)
    }

    func testKnownQuickActionsMapToDistinctExplicitCoreGraphicsArtwork() throws {
        let artwork = [
            NativeDemoFeedImageResolver.knownQuickActionArtwork(for: "scanner"),
            NativeDemoFeedImageResolver.knownQuickActionArtwork(for: "military-bonds"),
            NativeDemoFeedImageResolver.knownQuickActionArtwork(for: "offline")
        ]

        XCTAssertEqual(artwork, [.scanner, .militaryBonds, .offline])
        XCTAssertEqual(Set(artwork.compactMap { $0 }).count, 3)
        XCTAssertNil(NativeDemoFeedImageResolver.knownQuickActionArtwork(for: "future-action"))

        let rendered = try artwork.map { kind in
            try XCTUnwrap(NativeDemoFeedArtworkRenderer.image(
                kind: try XCTUnwrap(kind),
                size: CGSize(width: 32, height: 32)
            ).pngData())
        }
        XCTAssertEqual(Set(rendered).count, 3)
    }

    func testFeedArtworkPaletteIsFixedAcrossLightAndDarkTraits() throws {
        let expectedRGBA: [[CGFloat]] = [
            [1, 1, 1, 1],
            [42.0 / 255.0, 109.0 / 255.0, 232.0 / 255.0, 1],
            [248.0 / 255.0, 218.0 / 255.0, 55.0 / 255.0, 1],
            [47.0 / 255.0, 139.0 / 255.0, 92.0 / 255.0, 1]
        ]
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)

        XCTAssertEqual(NativeDemoFeedArtworkPalette.fixedColors.count, expectedRGBA.count)
        for (color, expected) in zip(NativeDemoFeedArtworkPalette.fixedColors, expectedRGBA) {
            let lightRGBA = try rgbaComponents(of: color.resolvedColor(with: light))
            let darkRGBA = try rgbaComponents(of: color.resolvedColor(with: dark))
            assertRGBAEqual(lightRGBA, expected, accuracy: 0.000_001)
            assertRGBAEqual(darkRGBA, expected, accuracy: 0.000_001)
        }
        var lightImage = UIImage()
        var darkImage = UIImage()
        light.performAsCurrent {
            lightImage = NativeDemoFeedArtworkRenderer.image(
                kind: .invincibilityMotifs,
                size: CGSize(width: 78, height: 24)
            )
        }
        dark.performAsCurrent {
            darkImage = NativeDemoFeedArtworkRenderer.image(
                kind: .invincibilityMotifs,
                size: CGSize(width: 78, height: 24)
            )
        }
        XCTAssertEqual(lightImage.pngData(), darkImage.pngData())
        let pixels = try rgbaBytes(of: lightImage)
        XCTAssertTrue(contains(pixel: [42, 109, 232, 255], in: pixels))
        XCTAssertTrue(contains(pixel: [248, 218, 55, 255], in: pixels))
        XCTAssertTrue(contains(pixel: [47, 139, 92, 255], in: pixels))
    }

    func testNativeModuleUsesTheFeedInvincibilityCardFixture() {
        let card = NativeDemoFeedItem(
            id: "approved-card", label: "Approved", title: "Card fixture", imageName: nil, action: nil
        )
        let feed = NativeDemoFeed(
            greeting: "Greeting", notifications: [], invincibilityCard: card, quickActions: [],
            droneLineBanner: .init(id: "banner", label: "Banner", title: nil, imageName: nil, action: nil),
            news: [], popularServices: []
        )
        let controller = NativeDemoFeedModule(feed: feed).viewController()
        controller.loadViewIfNeeded()

        XCTAssertEqual(controller.itemID(for: .invincibility), "approved-card")
    }

    private func rgbaComponents(of color: UIColor) throws -> [CGFloat] {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        XCTAssertTrue(color.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
        return [red, green, blue, alpha]
    }

    private func assertRGBAEqual(
        _ actual: [CGFloat],
        _ expected: [CGFloat],
        accuracy: CGFloat,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(actual.count, expected.count, file: file, line: line)
        for (actualComponent, expectedComponent) in zip(actual, expected) {
            XCTAssertEqual(actualComponent, expectedComponent, accuracy: accuracy, file: file, line: line)
        }
    }

    private func rgbaBytes(of image: UIImage) throws -> [UInt8] {
        let cgImage = try XCTUnwrap(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cgImage.width * cgImage.height * 4)
        let colorSpace = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
        let bitmapInfo = CGBitmapInfo(rawValue:
            CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        )
        try bytes.withUnsafeMutableBytes { storage in
            let context = try XCTUnwrap(CGContext(
                data: storage.baseAddress,
                width: cgImage.width,
                height: cgImage.height,
                bitsPerComponent: 8,
                bytesPerRow: cgImage.width * 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo.rawValue
            ))
            context.setBlendMode(.copy)
            context.draw(cgImage, in: CGRect(
                x: 0,
                y: 0,
                width: CGFloat(cgImage.width),
                height: CGFloat(cgImage.height)
            ))
        }
        return bytes
    }

    private func contains(pixel: [UInt8], in bytes: [UInt8]) -> Bool {
        stride(from: 0, to: bytes.count, by: 4).contains { offset in
            Array(bytes[offset..<(offset + 4)]) == pixel
        }
    }
}

private struct FailingFeedDecoder: NativeDemoFeedModelDecoding {
    func decode(_: Data) throws -> DSConstructorModel {
        throw NativeDemoFeedTestError.invalidPayload
    }
}

private enum NativeDemoFeedTestError: Error {
    case invalidPayload
}

private final class FeedViewSpy: UIViewController, FeedView {
    private(set) var models: [DSConstructorModel] = []
    private(set) var tickerCallCount = 0
    private(set) var openedModules: [BaseModule] = []

    func setLoadingState(_: LoadingState) {}
    func configure(with model: DSConstructorModel) { models.append(model) }
    func isVisible() -> Bool { false }
    func setTickerText(_: String?) { tickerCallCount += 1 }
    func open(module: BaseModule) { openedModules.append(module) }
    func showChild(module _: BaseModule) {}
    func present(module _: BaseModule) {}
    func replace(with _: BaseModule, animated _: Bool) {}
    func openAsRoot(module _: BaseModule) {}
    func closeModule(animated _: Bool) {}
    func closeToRoot(animated _: Bool) {}
    func closeToView(view _: BaseView?, animated _: Bool) {}
    func showProgress() {}
    func hideProgress() {}
    func showError(error _: String) {}
    func showMessage(message _: String) {}
    func showSuccessMessage(message _: String) {}
}

import CoreGraphics
import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoSnapshotTests: XCTestCase {
    private static let canvasSize = CGSize(width: 390, height: 844)
    private static let comparisonContentSize = CGSize(width: 390, height: 728)
    private static let allowedChangedFraction = 0.01
    private static let demoDefaultsKeys = [
        "nativeDemo.enabled",
        "nativeDemo.order",
        "nativeDemo.texts",
        "nativeDemo.photos",
        "nativeDemo.offsets"
    ]

    private var savedDemoDefaults: [String: Any] = [:]

    override func setUp() {
        super.setUp()
        savedDemoDefaults = [:]
        Self.demoDefaultsKeys.forEach { key in
            if let value = UserDefaults.standard.object(forKey: key) {
                savedDemoDefaults[key] = value
            }
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    override func tearDown() {
        Self.demoDefaultsKeys.forEach { key in
            UserDefaults.standard.removeObject(forKey: key)
            if let value = savedDemoDefaults[key] {
                UserDefaults.standard.set(value, forKey: key)
            }
        }
        savedDemoDefaults = [:]
        super.tearDown()
    }

    func testPixelDiffReportsIdenticalImagesAsUnchanged() throws {
        let pixels = repeatedPixel([17, 34, 51, 255], count: 4)
        let image = try makeImage(width: 2, height: 2, rgba: pixels)
        let mask = try makeImage(width: 2, height: 2, rgba: repeatedPixel([255, 255, 255, 255], count: 4))

        let result = NativeDemoPixelDiff.compare(actual: image, reference: image, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 0)
        XCTAssertEqual(result.comparedPixelCount, 4)
        XCTAssertEqual(result.changedFraction, 0, accuracy: 0.000_001)
    }

    func testPixelDiffCountsOneChangedUnmaskedPixel() throws {
        let reference = try makeImage(
            width: 2,
            height: 2,
            rgba: repeatedPixel([0, 0, 0, 255], count: 4)
        )
        var actualPixels = repeatedPixel([0, 0, 0, 255], count: 4)
        actualPixels.replaceSubrange(4..<8, with: [255, 255, 255, 255])
        let actual = try makeImage(width: 2, height: 2, rgba: actualPixels)
        let mask = try makeImage(width: 2, height: 2, rgba: repeatedPixel([255, 255, 255, 255], count: 4))

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 1)
        XCTAssertEqual(result.comparedPixelCount, 4)
        XCTAssertEqual(result.changedFraction, 0.25, accuracy: 0.000_001)
        XCTAssertNotNil(result.heatmap)
    }

    func testPixelDiffExcludesChangedMaskedPixels() throws {
        let reference = try makeImage(
            width: 2,
            height: 2,
            rgba: repeatedPixel([0, 0, 0, 255], count: 4)
        )
        var actualPixels = repeatedPixel([0, 0, 0, 255], count: 4)
        actualPixels.replaceSubrange(8..<12, with: [255, 0, 0, 255])
        let actual = try makeImage(width: 2, height: 2, rgba: actualPixels)
        var maskPixels = repeatedPixel([255, 255, 255, 255], count: 4)
        maskPixels.replaceSubrange(8..<12, with: [0, 0, 0, 255])
        let mask = try makeImage(width: 2, height: 2, rgba: maskPixels)

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 0)
        XCTAssertEqual(result.comparedPixelCount, 3)
        XCTAssertEqual(result.changedFraction, 0, accuracy: 0.000_001)
    }

    func testPixelDiffReportsEveryDimensionOnMismatch() throws {
        let actual = try makeImage(width: 2, height: 2, rgba: repeatedPixel([0, 0, 0, 255], count: 4))
        let reference = try makeImage(width: 3, height: 2, rgba: repeatedPixel([0, 0, 0, 255], count: 6))
        let mask = try makeImage(width: 2, height: 1, rgba: repeatedPixel([255, 255, 255, 255], count: 2))

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        guard let error = result.error else {
            return XCTFail("Expected an explicit dimensionMismatch, got no error")
        }
        guard case let .dimensionMismatch(actualSize, referenceSize, maskSize) = error else {
            return XCTFail("Expected an explicit dimensionMismatch, got \(String(describing: result.error))")
        }
        XCTAssertEqual(actualSize, NativeDemoPixelDimensions(width: 2, height: 2))
        XCTAssertEqual(referenceSize, NativeDemoPixelDimensions(width: 3, height: 2))
        XCTAssertEqual(maskSize, NativeDemoPixelDimensions(width: 2, height: 1))
        XCTAssertEqual(result.comparedPixelCount, 0)
        XCTAssertEqual(result.changedPixelCount, 0)
        XCTAssertNil(result.heatmap)
    }

    func testPixelDiffCalculatesOnePercentThresholdFromUnmaskedPixels() throws {
        let reference = try makeImage(
            width: 10,
            height: 10,
            rgba: repeatedPixel([0, 0, 0, 255], count: 100)
        )
        var actualPixels = repeatedPixel([0, 0, 0, 255], count: 100)
        actualPixels.replaceSubrange(0..<4, with: [255, 255, 255, 255])
        let actual = try makeImage(width: 10, height: 10, rgba: actualPixels)
        let mask = try makeImage(
            width: 10,
            height: 10,
            rgba: repeatedPixel([255, 255, 255, 255], count: 100)
        )

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 1)
        XCTAssertEqual(result.comparedPixelCount, 100)
        XCTAssertEqual(result.changedFraction, 0.01, accuracy: 0.000_001)
        XCTAssertLessThanOrEqual(result.changedFraction, Self.allowedChangedFraction)
    }

    func testPixelDiffAcceptsToleranceThreeAndChangesAtFour() throws {
        let reference = try makeImage(width: 2, height: 1, rgba: [0, 0, 0, 255, 0, 0, 0, 255])
        let actual = try makeImage(width: 2, height: 1, rgba: [3, 0, 0, 255, 4, 0, 0, 255])
        let mask = try makeImage(width: 2, height: 1, rgba: repeatedPixel([255, 255, 255, 255], count: 2))

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 1)
        XCTAssertEqual(result.comparedPixelCount, 2)
        XCTAssertEqual(result.changedFraction, 0.5, accuracy: 0.000_001)
    }

    func testPixelDiffMaskRequiresAlphaAndLuminanceAtLeast128() throws {
        let reference = try makeImage(width: 4, height: 1, rgba: repeatedPixel([0, 0, 0, 255], count: 4))
        let actual = try makeImage(width: 4, height: 1, rgba: repeatedPixel([255, 255, 255, 255], count: 4))
        let mask = try makeImage(width: 4, height: 1, rgba: [
            255, 255, 255, 127,
            255, 255, 255, 128,
            127, 127, 127, 255,
            128, 128, 128, 255
        ])

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 2)
        XCTAssertEqual(result.comparedPixelCount, 2)
        XCTAssertEqual(result.changedFraction, 1, accuracy: 0.000_001)
    }

    func testPixelDiffReportsMaskExcludesAllPixels() throws {
        let image = try makeImage(width: 2, height: 1, rgba: repeatedPixel([0, 0, 0, 255], count: 2))
        let mask = try makeImage(width: 2, height: 1, rgba: repeatedPixel([0, 0, 0, 255], count: 2))

        let result = NativeDemoPixelDiff.compare(actual: image, reference: image, mask: mask)

        XCTAssertEqual(result.error, .maskExcludesAllPixels)
        XCTAssertEqual(result.changedPixelCount, 0)
        XCTAssertEqual(result.comparedPixelCount, 0)
        XCTAssertNil(result.heatmap)
    }

    func testPixelDiffNormalizesImageOrientationBeforeComparison() throws {
        let underlying = try makeCGImage(width: 2, height: 1, rgba: [255, 0, 0, 255, 0, 0, 255, 255])
        let oriented = UIImage(cgImage: underlying, scale: 1, orientation: .left)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let reference = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 2), format: format).image { _ in
            oriented.draw(in: CGRect(x: 0, y: 0, width: 1, height: 2))
        }
        let mask = try makeImage(width: 1, height: 2, rgba: repeatedPixel([255, 255, 255, 255], count: 2))

        let result = NativeDemoPixelDiff.compare(actual: oriented, reference: reference, mask: mask)

        XCTAssertNil(result.error)
        XCTAssertEqual(result.changedPixelCount, 0)
        XCTAssertEqual(result.comparedPixelCount, 2)
    }

    func testPixelDiffHeatmapDistinguishesChangedUnchangedAndExcludedPixels() throws {
        let reference = try makeImage(width: 3, height: 1, rgba: [
            0, 0, 0, 255,
            90, 90, 90, 255,
            255, 255, 255, 255
        ])
        let actual = try makeImage(width: 3, height: 1, rgba: [
            255, 255, 255, 255,
            90, 90, 90, 255,
            0, 0, 0, 255
        ])
        let mask = try makeImage(width: 3, height: 1, rgba: [
            255, 255, 255, 255,
            255, 255, 255, 255,
            0, 0, 0, 255
        ])

        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)
        let heatmap = try XCTUnwrap(result.heatmap)

        XCTAssertEqual(try rgbaBytes(of: heatmap), [
            255, 0, 0, 255,
            30, 30, 30, 255,
            0, 0, 0, 255
        ])
    }

    func testReferenceManifestDefinesExactApplicationContentCrops() throws {
        let manifest = try loadManifest()

        XCTAssertEqual(manifest.comparisonContentSize, NativeDemoPixelDimensions(width: 390, height: 728))
        XCTAssertEqual(
            manifest.references.map(\.id),
            ["feed", "document-face", "services", "document-management"]
        )
        XCTAssertTrue(
            Set(manifest.references.map(\.id)).isDisjoint(with: ["services-search", "menu", "secret-borders"]),
            "States without a supplied source image remain hosted/manual-only; never fabricate their baselines."
        )
        XCTAssertEqual(
            Dictionary(uniqueKeysWithValues: manifest.references.map { ($0.id, $0.referenceContentRect) }),
            [
                "feed": NativeDemoPixelRect(x: 0, y: 59, width: 390, height: 732),
                "document-face": NativeDemoPixelRect(x: 0, y: 59, width: 390, height: 777),
                "services": NativeDemoPixelRect(x: 0, y: 59, width: 390, height: 732),
                "document-management": NativeDemoPixelRect(x: 0, y: 59, width: 390, height: 732)
            ]
        )
    }

    func testActualTransformCropsFromLaidOutSafeAreaTopThroughExclusiveTabBoundary() throws {
        let transform = try XCTUnwrap(NativeDemoSnapshotTransform.actual(
            sourceBounds: CGRect(x: 17, y: 23, width: 390, height: 728),
            safeAreaInsets: UIEdgeInsets(top: 59, left: 0, bottom: 34, right: 0),
            outputSize: NativeDemoPixelDimensions(width: 390, height: 728)
        ))

        XCTAssertEqual(transform.sourceRect, NativeDemoPixelRect(x: 0, y: 59, width: 390, height: 669))
        XCTAssertEqual(transform.sourceRect.y + transform.sourceRect.height, 728)
        XCTAssertEqual(transform.outputSize, NativeDemoPixelDimensions(width: 390, height: 728))
    }

    func testReferenceTransformRetainsManifestCropAndAllowsAnExclusiveMaximumAtCanvasEdge() throws {
        let spec = NativeDemoReferenceSpec(
            id: "fixture",
            baselinePath: "fixture.png",
            maskPath: "fixture-mask.png",
            referenceContentRect: NativeDemoPixelRect(x: 2, y: 3, width: 7, height: 7)
        )
        let output = NativeDemoPixelDimensions(width: 6, height: 8)
        let transform = try XCTUnwrap(NativeDemoSnapshotTransform.reference(
            spec: spec,
            sourceSize: NativeDemoPixelDimensions(width: 9, height: 10),
            outputSize: output
        ))

        XCTAssertEqual(transform.sourceRect, NativeDemoPixelRect(x: 2, y: 3, width: 7, height: 7))
        XCTAssertEqual(transform.sourceRect.x + transform.sourceRect.width, 9)
        XCTAssertEqual(transform.sourceRect.y + transform.sourceRect.height, 10)
        XCTAssertEqual(transform.outputSize, output)
        XCTAssertNil(NativeDemoSnapshotTransform.reference(
            spec: NativeDemoReferenceSpec(
                id: "past-exclusive-max",
                baselinePath: "fixture.png",
                maskPath: "fixture-mask.png",
                referenceContentRect: NativeDemoPixelRect(x: 2, y: 3, width: 8, height: 7)
            ),
            sourceSize: NativeDemoPixelDimensions(width: 9, height: 10),
            outputSize: output
        ))
    }

    func testComparisonPreparationCropsInclusiveOriginExclusiveMaxAndNormalizesSize() throws {
        let rows: [[UInt8]] = [
            [255, 0, 0, 255],
            [0, 255, 0, 255],
            [0, 0, 255, 255],
            [255, 255, 255, 255]
        ]
        let source = try makeImage(width: 1, height: 4, rgba: rows.flatMap { $0 })
        let crop = NativeDemoPixelRect(x: 0, y: 1, width: 1, height: 2)

        let prepared = try XCTUnwrap(NativeDemoPixelDiff.prepareForComparison(
            source,
            crop: crop,
            outputSize: NativeDemoPixelDimensions(width: 1, height: 2),
            interpolationQuality: .none
        ))

        XCTAssertEqual(try rgbaBytes(of: prepared), rows[1] + rows[2])
    }

    func testPrepareForComparisonResizesCroppedPixelsAndPreservesExclusiveMaxBoundary() throws {
        let black: [UInt8] = [0, 0, 0, 255]
        let red: [UInt8] = [255, 0, 0, 255]
        let green: [UInt8] = [0, 255, 0, 255]
        let blue: [UInt8] = [0, 0, 255, 255]
        let white: [UInt8] = [255, 255, 255, 255]
        let source = try makeImage(width: 4, height: 4, rgba: [
            black, black, black, black,
            black, red, green, black,
            black, blue, white, black,
            black, black, black, black
        ].flatMap { $0 })

        let prepared = try XCTUnwrap(NativeDemoPixelDiff.prepareForComparison(
            source,
            crop: NativeDemoPixelRect(x: 1, y: 1, width: 2, height: 2),
            outputSize: NativeDemoPixelDimensions(width: 4, height: 4),
            interpolationQuality: .none
        ))

        XCTAssertEqual(prepared.cgImage?.width, 4)
        XCTAssertEqual(prepared.cgImage?.height, 4)
        XCTAssertEqual(try rgbaBytes(of: prepared), [
            red, red, green, green,
            red, red, green, green,
            blue, blue, white, white,
            blue, blue, white, white
        ].flatMap { $0 })
    }

    func testDefaultFeedMatchesApprovedMaskedReference() throws {
        let (root, window) = try hostDefaultDemoRoot()
        defer { window.isHidden = true }

        XCTAssertTrue(root.selectedController is NativeDemoFeedViewController)
        try assertMatchesApprovedReference(id: "feed", root: root, window: window)
    }

    func testProductionRoutedDocumentFaceMatchesApprovedMaskedReference() throws {
        let (root, window) = try hostDefaultDemoRoot()
        defer { window.isHidden = true }

        root.processAction(action: .documents(type: nil))
        settle(root: root, window: window)
        XCTAssertTrue(root.selectedController is NativeDemoDocumentsViewController)
        try assertMatchesApprovedReference(id: "document-face", root: root, window: window)
    }

    func testProductionRoutedServicesMatchesApprovedMaskedReference() throws {
        let (root, window) = try hostDefaultDemoRoot()
        defer { window.isHidden = true }

        root.processAction(action: .publicService)
        settle(root: root, window: window)
        XCTAssertTrue(root.selectedController is NativeDemoServicesViewController)
        try assertMatchesApprovedReference(id: "services", root: root, window: window)
    }

    func testProductionRoutedDocumentManagementMatchesApprovedMaskedReference() throws {
        let (root, window) = try hostDefaultDemoRoot()
        defer { window.isHidden = true }

        root.processAction(action: .documents(type: nil))
        settle(root: root, window: window)
        let documents = try XCTUnwrap(root.selectedController as? NativeDemoDocumentsViewController)
        let collectionView = try XCTUnwrap(documents.view.snapshotRecursiveFirst(of: UICollectionView.self))
        let managementPath = IndexPath(item: documents.pageCount - 1, section: 0)
        collectionView.scrollToItem(at: managementPath, at: .centeredHorizontally, animated: false)
        settle(root: root, window: window)
        XCTAssertEqual(documents.currentPage, managementPath.item)
        XCTAssertTrue(collectionView.cellForItem(at: managementPath) is NativeDemoDocumentManagementCell)

        try assertMatchesApprovedReference(id: "document-management", root: root, window: window)
    }

    func testManualOnlyStatesEmitDeterministicAttachmentsWithoutInventedBaselines() throws {
        let suiteName = "NativeDemoSnapshotTests.manual-only.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = NativeDemoStateStore(defaults: defaults)
        store.setSecretMode(true)
        let root = NativeDemoTabBarController(moduleProvider: NativeDemoModuleFactory(
            repository: NativeDemoRepository(),
            stateStore: store
        ))
        let window = UIWindow(frame: CGRect(origin: .zero, size: Self.canvasSize))
        let animationsWereEnabled = UIView.areAnimationsEnabled
        UIView.setAnimationsEnabled(false)
        defer {
            UIView.setAnimationsEnabled(animationsWereEnabled)
            window.isHidden = true
        }
        window.rootViewController = root
        window.makeKeyAndVisible()
        root.loadViewIfNeeded()

        root.processAction(action: .publicService)
        settle(root: root, window: window)
        let services = try XCTUnwrap(root.selectedController as? NativeDemoServicesViewController)
        services.searchButton.sendActions(for: .touchUpInside)
        settle(root: root, window: window)
        XCTAssertTrue(services.presentedViewController is NativeDemoServiceSearchViewController)
        attachManualInspection(name: "services-search-manual.png", window: window)
        services.dismiss(animated: false)

        root.processAction(action: .settings)
        settle(root: root, window: window)
        XCTAssertTrue(root.selectedController is NativeDemoMenuViewController)
        attachManualInspection(name: "menu-manual.png", window: window)

        root.processAction(action: .documents(type: nil))
        settle(root: root, window: window)
        let documents = try XCTUnwrap(root.selectedController as? NativeDemoDocumentsViewController)
        documents.refreshSecretModeAppearance()
        settle(root: root, window: window)
        XCTAssertTrue(store.snapshot.isSecretModeEnabled)
        attachManualInspection(name: "secret-borders-manual.png", window: window)
    }

    private func hostDefaultDemoRoot() throws -> (NativeDemoTabBarController, UIWindow) {
        XCTAssertTrue(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource"]))
        XCTAssertTrue(NativeDemoConfiguration.isEnabled)
        let controller = try XCTUnwrap(
            MainTabBarModule().viewController() as? NativeDemoTabBarController,
            "The production default module must build NativeDemoTabBarController."
        )
        let window = UIWindow(frame: CGRect(origin: .zero, size: Self.canvasSize))
        let animationsWereEnabled = UIView.areAnimationsEnabled
        UIView.setAnimationsEnabled(false)
        addTeardownBlock { UIView.setAnimationsEnabled(animationsWereEnabled) }
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        settle(root: controller, window: window)
        return (controller, window)
    }

    private func settle(root: UIViewController, window: UIWindow) {
        window.setNeedsLayout()
        window.layoutIfNeeded()
        root.view.setNeedsLayout()
        root.view.layoutIfNeeded()
        root.children.forEach {
            $0.view.setNeedsLayout()
            $0.view.layoutIfNeeded()
        }
    }

    private func assertMatchesApprovedReference(
        id: String,
        root: UIViewController,
        window: UIWindow,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let actual = try renderSelectedApplicationContent(root: root, window: window, file: file, line: line)
        guard let manifest = try? loadManifest() else {
            attachFailureImages(id: id, actual: actual, reference: nil, mask: nil, heatmap: nil)
            XCTFail("Missing or invalid NativeDemoPixelPerfect/manifest.json", file: file, line: line)
            return
        }
        let outputSize = NativeDemoPixelDimensions(width: 390, height: 728)
        guard manifest.comparisonContentSize == outputSize,
              let referenceSpec = manifest.references.first(where: { $0.id == id }),
              NativeDemoSnapshotTransform.reference(
                  spec: referenceSpec,
                  sourceSize: manifest.referenceCanvas,
                  outputSize: outputSize
              ) != nil else {
            attachFailureImages(id: id, actual: actual, reference: nil, mask: nil, heatmap: nil)
            XCTFail("Manifest has no valid application-content specification for \(id)", file: file, line: line)
            return
        }
        let reference = loadRequiredImage(id: id, suffix: nil, file: file, line: line)
        let mask = loadRequiredImage(id: id, suffix: "mask", file: file, line: line)
        guard let reference, let mask else {
            attachFailureImages(id: id, actual: actual, reference: reference, mask: mask, heatmap: nil)
            return
        }
        let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)

        if let error = result.error {
            attachFailureImages(id: id, actual: actual, reference: reference, mask: mask, heatmap: nil)
            XCTFail("\(id) pixel comparison could not run: \(error)", file: file, line: line)
            return
        }

        if result.changedFraction > Self.allowedChangedFraction {
            attachFailureImages(id: id, actual: actual, reference: reference, mask: mask, heatmap: result.heatmap)
        }

        XCTAssertGreaterThan(result.comparedPixelCount, 0, "\(id) mask excludes every pixel", file: file, line: line)
        XCTAssertLessThanOrEqual(
            result.changedFraction,
            Self.allowedChangedFraction,
            "\(id) masked changed fraction was \(percentage(result.changedFraction)); " +
                "\(result.changedPixelCount)/\(result.comparedPixelCount) compared pixels changed",
            file: file,
            line: line
        )
    }

    private func renderSelectedApplicationContent(
        root: UIViewController,
        window: UIWindow,
        file: StaticString,
        line: UInt
    ) throws -> UIImage {
        settle(root: root, window: window)
        let selected = try XCTUnwrap(
            (root as? NativeDemoTabBarController)?.selectedController,
            "Snapshot root must expose its selected application-content controller.",
            file: file,
            line: line
        )
        selected.loadViewIfNeeded()
        selected.view.layoutIfNeeded()
        let contentBounds = selected.view.bounds.integral
        guard let transform = NativeDemoSnapshotTransform.actual(
            sourceBounds: contentBounds,
            safeAreaInsets: selected.view.safeAreaInsets,
            outputSize: NativeDemoPixelDimensions(
                width: Int(Self.comparisonContentSize.width),
                height: Int(Self.comparisonContentSize.height)
            )
        ) else {
            throw NativeDemoSnapshotError.invalidApplicationContentRect(contentBounds)
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let fullContent = UIGraphicsImageRenderer(size: contentBounds.size, format: format).image { context in
            UIColor.white.setFill()
            context.cgContext.fill(CGRect(origin: .zero, size: contentBounds.size))
            context.cgContext.translateBy(x: -contentBounds.minX, y: -contentBounds.minY)
            selected.view.layer.render(in: context.cgContext)
        }
        guard let prepared = NativeDemoPixelDiff.prepareForComparison(
            fullContent,
            crop: transform.sourceRect,
            outputSize: transform.outputSize
        ) else {
            throw NativeDemoSnapshotError.invalidApplicationContentRect(transform.sourceRect.cgRect)
        }
        return prepared
    }

    private func loadRequiredImage(
        id: String,
        suffix: String?,
        file: StaticString,
        line: UInt
    ) -> UIImage? {
        let resourceName = [id, suffix].compactMap { $0 }.joined(separator: "-")
        let relativePath = "NativeDemoPixelPerfect/\(resourceName).png"
        guard let url = Bundle(for: NativeDemoSnapshotTests.self).url(
            forResource: resourceName,
            withExtension: "png",
            subdirectory: "NativeDemoPixelPerfect"
        ) else {
            XCTFail("Missing required test resource: \(relativePath)", file: file, line: line)
            return nil
        }
        guard let image = UIImage(contentsOfFile: url.path) else {
            XCTFail("Required test resource is not a decodable PNG: \(relativePath)", file: file, line: line)
            return nil
        }
        return image
    }

    private func loadManifest() throws -> NativeDemoReferenceManifest {
        let resourceName = "manifest"
        let relativePath = "NativeDemoPixelPerfect/manifest.json"
        let url = try XCTUnwrap(Bundle(for: NativeDemoSnapshotTests.self).url(
            forResource: resourceName,
            withExtension: "json",
            subdirectory: "NativeDemoPixelPerfect"
        ), "Missing required test resource: \(relativePath)")
        return try JSONDecoder().decode(NativeDemoReferenceManifest.self, from: Data(contentsOf: url))
    }

    private func attachFailureImages(
        id: String,
        actual: UIImage,
        reference: UIImage?,
        mask: UIImage?,
        heatmap: UIImage?
    ) {
        XCTContext.runActivity(named: "\(id) masked pixel comparison failure") { activity in
            [
                ("\(id)-actual.png", actual),
                ("\(id)-reference.png", reference),
                ("\(id)-mask.png", mask),
                ("\(id)-diff.png", heatmap)
            ].forEach { name, image in
                guard let image else { return }
                let attachment = XCTAttachment(image: image)
                attachment.name = name
                attachment.lifetime = .keepAlways
                activity.add(attachment)
            }
        }
    }

    private func attachManualInspection(name: String, window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: Self.canvasSize, format: format).image { context in
            UIColor.white.setFill()
            context.cgContext.fill(CGRect(origin: .zero, size: Self.canvasSize))
            window.layer.render(in: context.cgContext)
        }
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func percentage(_ fraction: Double) -> String {
        String(format: "%.4f%%", fraction * 100)
    }

    private func repeatedPixel(_ pixel: [UInt8], count: Int) -> [UInt8] {
        precondition(pixel.count == 4)
        return Array(repeating: pixel, count: count).flatMap { $0 }
    }

    private func makeImage(width: Int, height: Int, rgba: [UInt8]) throws -> UIImage {
        UIImage(cgImage: try makeCGImage(width: width, height: height, rgba: rgba), scale: 1, orientation: .up)
    }

    private func makeCGImage(width: Int, height: Int, rgba: [UInt8]) throws -> CGImage {
        XCTAssertEqual(rgba.count, width * height * 4)
        let data = Data(rgba) as CFData
        let provider = try XCTUnwrap(CGDataProvider(data: data))
        let colorSpace = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
        let bitmapInfo = CGBitmapInfo(rawValue:
            CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        )
        let image = try XCTUnwrap(CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ))
        return image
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
}

private enum NativeDemoSnapshotError: Error {
    case invalidApplicationContentRect(CGRect)
}

private extension UIView {
    func snapshotRecursiveFirst<View: UIView>(of type: View.Type) -> View? {
        if let match = self as? View { return match }
        return subviews.lazy.compactMap { $0.snapshotRecursiveFirst(of: type) }.first
    }
}

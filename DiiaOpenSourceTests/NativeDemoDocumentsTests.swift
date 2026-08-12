import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoDocumentsTests: XCTestCase {
    func testFaceAccessibilityContainerExposesStackMenuAndEditableElements() throws {
        let suiteName = "NativeDemoDocumentsTests.accessibility.face.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = NativeDemoStateStore(defaults: defaults)
        store.setSecretMode(true)
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "foreign-passport" })
        let cell = NativeDemoDocumentCell(frame: CGRect(x: 0, y: 0, width: 326, height: 464))
        cell.configure(document: document, qrService: NativeDemoQRService(), stateStore: store)

        let elements = cell.contentView.visibleAccessibilityViews
        let editable = try XCTUnwrap(cell.faceView.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))

        XCTAssertFalse(cell.isAccessibilityElement)
        XCTAssertFalse(cell.contentView.isAccessibilityElement)
        XCTAssertTrue(elements.contains { $0 === editable })
        XCTAssertTrue(elements.contains { $0 === cell.faceView.stackButton })
        XCTAssertTrue(elements.contains { $0 === cell.faceView.documentMenuButton })
    }

    func testCardAccessibilityElementActivatesFlipAndDescribesVisibleSide() throws {
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "id-card" })
        let cell = NativeDemoDocumentCell(frame: CGRect(x: 0, y: 0, width: 326, height: 464))
        cell.configure(document: document, qrService: NativeDemoQRService())
        cell.layoutIfNeeded()
        let flipElement = try XCTUnwrap(
            cell.contentView.visibleAccessibilityViews.first {
                $0.accessibilityIdentifier == "nativeDemo.document.flip"
            }
        )

        XCTAssertEqual(flipElement.frame, cell.contentView.bounds)
        XCTAssertEqual(flipElement.accessibilityLabel, "Паспорт громадянина України")
        XCTAssertEqual(flipElement.accessibilityValue, "Документ")
        XCTAssertEqual(flipElement.accessibilityHint, "Показати QR-код")
        XCTAssertTrue(flipElement.accessibilityTraits.contains(.button))

        XCTAssertTrue(flipElement.accessibilityActivate())

        XCTAssertTrue(cell.isShowingCode)
        XCTAssertEqual(flipElement.accessibilityValue, "QR-код")
        XCTAssertEqual(flipElement.accessibilityHint, "Показати документ")
    }

    func testQRAccessibilityContainerExposesRetrySeparatelyFromCardFlip() throws {
        let service = NativeDemoQRService(imageRenderer: { _, _ in nil })
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "id-card" })
        let cell = NativeDemoDocumentCell(frame: CGRect(x: 0, y: 0, width: 326, height: 464))
        cell.configure(document: document, qrService: service)
        cell.showCode()

        let elements = cell.contentView.visibleAccessibilityViews
        let flipElement = try XCTUnwrap(
            elements.first { $0.accessibilityIdentifier == "nativeDemo.document.flip" }
        )

        XCTAssertFalse(cell.contentView.isAccessibilityElement)
        XCTAssertTrue(cell.codeView.isShowingRenderError)
        XCTAssertTrue(cell.codeView.retryButton.isAccessibilityElement)
        XCTAssertTrue(elements.contains { $0 === flipElement })
        XCTAssertTrue(elements.contains { $0 === cell.codeView.retryButton })
        XCTAssertFalse(elements.contains { $0 === cell.faceView.documentMenuButton })
    }

    func testReferenceLayoutUsesApprovedCardCarouselAndPageGeometryAt390Points() {
        let layout = NativeDemoDocumentVisualLayout(canvasWidth: 390)

        XCTAssertEqual(layout.cardSize, CGSize(width: 326, height: 464))
        XCTAssertEqual(layout.cardCornerRadius, 20, accuracy: 0.001)
        XCTAssertEqual(layout.carouselHorizontalMargin, 32, accuracy: 0.001)
        XCTAssertEqual(layout.carouselInterCardSpacing, 14, accuracy: 0.001)
        XCTAssertEqual(layout.carouselCardFrame(at: 0), CGRect(x: 32, y: 119, width: 326, height: 464))
        XCTAssertEqual(layout.carouselCardFrame(at: 1), CGRect(x: 372, y: 119, width: 326, height: 464))
        XCTAssertEqual(layout.carouselVisiblePeek, 18, accuracy: 0.001)
        XCTAssertEqual(layout.pageControlTop, 595, accuracy: 0.001)
        XCTAssertGreaterThan(layout.pageControlTop, layout.carouselCardFrame(at: 0).maxY)

        let halfWidth = NativeDemoDocumentVisualLayout(canvasWidth: 195)
        XCTAssertEqual(halfWidth.cardSize, CGSize(width: 163, height: 232))
        XCTAssertEqual(halfWidth.carouselHorizontalMargin, 16, accuracy: 0.001)
        XCTAssertEqual(halfWidth.carouselInterCardSpacing, 7, accuracy: 0.001)
    }

    func testReferenceDocumentFaceKeepsPortraitTickerHolderMenuAndQRInsideTheSameCard() throws {
        let layout = NativeDemoDocumentVisualLayout(canvasWidth: 390)
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "id-card" })
        let cell = NativeDemoDocumentCell(frame: CGRect(origin: .zero, size: layout.cardSize))

        cell.apply(layout: layout)
        cell.configure(document: document, qrService: NativeDemoQRService())
        cell.layoutIfNeeded()

        XCTAssertEqual(cell.faceView.frame, CGRect(origin: .zero, size: layout.cardSize))
        XCTAssertEqual(cell.codeView.frame, CGRect(origin: .zero, size: layout.cardSize))
        XCTAssertEqual(cell.codeView.visibleQRCodeFrame, CGRect(x: 51, y: 106, width: 224, height: 224))
        XCTAssertEqual(cell.faceView.layer.cornerRadius, 20, accuracy: 0.001)
        XCTAssertEqual(cell.codeView.layer.cornerRadius, 20, accuracy: 0.001)
        XCTAssertEqual(cell.faceView.visiblePortraitFrame, CGRect(x: 18, y: 96, width: 139, height: 185))
        XCTAssertEqual(cell.faceView.visibleTickerFrame, CGRect(x: 0, y: 305, width: 326, height: 32))
        XCTAssertEqual(cell.faceView.visibleOwnerFrame, CGRect(x: 18, y: 363, width: 234, height: 77))
        XCTAssertEqual(cell.faceView.visibleMenuFrame, CGRect(x: 264, y: 396, width: 44, height: 44))
        XCTAssertEqual(cell.faceView.visibleMenuVisualFrame, CGRect(x: 270, y: 402, width: 32, height: 32))
        XCTAssertLessThan(cell.faceView.visiblePortraitFrame.maxY, cell.faceView.visibleTickerFrame.minY)
        XCTAssertLessThan(cell.faceView.visibleTickerFrame.maxY, cell.faceView.visibleOwnerFrame.minY)
        XCTAssertTrue(cell.faceView.visibleOwnerFrame.intersects(cell.faceView.visibleMenuFrame) == false)
    }

    func testForeignStackPreservesItsVisualSizeInsideAMinimum44PointTargetAtReferenceAndNarrowWidths() throws {
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "foreign-passport" })

        for width in [CGFloat(390), CGFloat(320)] {
            let layout = NativeDemoDocumentVisualLayout(canvasWidth: width)
            let cell = NativeDemoDocumentCell(frame: CGRect(origin: .zero, size: layout.cardSize))
            let host = UIViewController()
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 844))
            window.rootViewController = host
            host.view.addSubview(cell)
            window.makeKeyAndVisible()
            cell.apply(layout: layout)
            cell.configure(document: document, qrService: NativeDemoQRService())
            cell.layoutIfNeeded()

            let hitFrame = cell.faceView.visibleStackHitTargetFrame
            let visualFrame = cell.faceView.visibleStackVisualFrame
            let formerlyClippedPoint = CGPoint(x: hitFrame.midX, y: hitFrame.minY + 6)
            let stackParent = try XCTUnwrap(cell.faceView.stackButton.superview)
            XCTAssertGreaterThanOrEqual(hitFrame.width, 44)
            XCTAssertGreaterThanOrEqual(hitFrame.height, 44)
            XCTAssertGreaterThanOrEqual(cell.faceView.stackButton.accessibilityFrame.width, 44)
            XCTAssertGreaterThanOrEqual(cell.faceView.stackButton.accessibilityFrame.height, 44)
            XCTAssertTrue(stackParent.bounds.contains(cell.faceView.stackButton.frame))
            XCTAssertLessThan(formerlyClippedPoint.y, visualFrame.minY)
            XCTAssertTrue(
                cell.faceView.hitTest(formerlyClippedPoint, with: nil) === cell.faceView.stackButton,
                "The stack button must receive hits in the 12-point region above its unchanged visual."
            )
            XCTAssertEqual(visualFrame.size, CGSize(width: layout.stackButtonSize, height: layout.stackButtonSize))
            XCTAssertEqual(visualFrame.maxY, hitFrame.maxY, accuracy: 0.001)
            XCTAssertEqual(visualFrame.maxX, hitFrame.maxX, accuracy: 0.001)
            if width == 390 {
                XCTAssertEqual(hitFrame, CGRect(x: 264, y: 351, width: 44, height: 44))
                XCTAssertEqual(visualFrame, CGRect(x: 276, y: 363, width: 32, height: 32))
            }
            window.isHidden = true
        }
    }

    func testManagementPageUsesTwoReferenceCardsAndDispatchesBothRealCallbacks() {
        let layout = NativeDemoDocumentVisualLayout(canvasWidth: 390)
        let cell = NativeDemoDocumentManagementCell(frame: CGRect(origin: .zero, size: layout.cardSize))
        var addCount = 0
        var reorderCount = 0
        cell.onAdd = { addCount += 1 }
        cell.onReorder = { reorderCount += 1 }

        cell.apply(layout: layout)
        cell.layoutIfNeeded()

        XCTAssertEqual(cell.addButton.frame, CGRect(x: 0, y: 10, width: 326, height: 206))
        XCTAssertEqual(cell.reorderButton.frame, CGRect(x: 0, y: 226, width: 326, height: 228))
        XCTAssertEqual(cell.reorderButton.frame.minY - cell.addButton.frame.maxY, 10, accuracy: 0.001)
        XCTAssertEqual(cell.addButton.configuration?.title, "Додати документ")
        XCTAssertEqual(cell.reorderButton.configuration?.title, "Змінити порядок\nдокументів")
        XCTAssertNotNil(cell.addButton.configuration?.image)
        XCTAssertNotNil(cell.reorderButton.configuration?.image)

        cell.addButton.sendActions(for: .touchUpInside)
        cell.reorderButton.sendActions(for: .touchUpInside)

        XCTAssertEqual(addCount, 1)
        XCTAssertEqual(reorderCount, 1)
    }

    func testDocumentsCanvasUsesPastelGradientAndReferencePageControlPosition() throws {
        let suiteName = "NativeDemoDocumentsTests.visual.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let controller = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: NativeDemoStateStore(defaults: defaults)
        )
        let window = host(controller)
        defer { window.isHidden = true }

        let gradient = try XCTUnwrap(controller.view.subviews.first as? NativeDemoGradientView)
        let pageControl = try XCTUnwrap(controller.view.subviews.compactMap { $0 as? UIPageControl }.first)
        let collection = try XCTUnwrap(controller.view.subviews.compactMap { $0 as? UICollectionView }.first)
        XCTAssertEqual(gradient.frame, controller.view.bounds)
        XCTAssertEqual(pageControl.frame.minY, 595, accuracy: 0.001)
        XCTAssertEqual(pageControl.frame.height, 32, accuracy: 0.001)
        XCTAssertEqual(collection.frame, controller.view.bounds)
        XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
    }

    func testPagesFollowNormalizedSnapshotOrderAndIncludeManagementPage() {
        let suiteName = "NativeDemoDocumentsTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = NativeDemoStateStore(defaults: defaults)
        store.setDocumentOrder(["driver-license", "unknown", "driver-license", "id-card"])
        let controller = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: store
        )

        XCTAssertEqual(
            controller.documentPages.map(\.id),
            ["driver-license", "id-card", "foreign-passport", "taxpayer", "e-document"]
        )
        XCTAssertEqual(controller.pageCount, 6)
        XCTAssertTrue(controller.hasManagementPage)
    }

    func testDocumentCardUsesFlipCodeWithoutEanTimerOrPersistentForeignStackSheet() {
        let repository = NativeDemoRepository()
        let foreignPassport = repository.documents.first { $0.id == "foreign-passport" }!
        let eDocument = repository.documents.first { $0.id == "e-document" }!

        let cell = NativeDemoDocumentCell(frame: .zero)
        cell.configure(document: foreignPassport, qrService: NativeDemoQRService())
        cell.showCode()

        XCTAssertTrue(cell.isShowingCode)
        XCTAssertEqual(cell.faceView.stackBadgeText, "2")
        XCTAssertFalse(cell.faceView.stackInteractionLeavesPersistentSheet)
        XCTAssertFalse(cell.codeView.hasEANToggle)
        XCTAssertFalse(cell.codeView.showsTimer)

        let eDocumentFace = NativeDemoDocumentFaceView(document: eDocument)
        XCTAssertNil(eDocumentFace.renderedStatus)
    }

    func testRefreshPagesReloadsLoadedCollectionAndClampsVisiblePage() {
        let suiteName = "NativeDemoDocumentsTests.refresh.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let repository = MutableDocumentsRepository(documents: NativeDemoRepository().documents)
        let controller = NativeDemoDocumentsViewController(
            repository: repository,
            stateStore: NativeDemoStateStore(defaults: defaults)
        )
        controller.loadViewIfNeeded()
        controller.updateVisiblePage(to: 5)

        repository.documents = []
        controller.refreshPages()

        XCTAssertEqual(controller.pageCount, 1)
        XCTAssertEqual(controller.currentPage, 0)
    }

    func testDefaultPhotoResetRestoresTheBundledAndroidFixture() throws {
        let suiteName = "NativeDemoDocumentsTests.photo-reset.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = NativeDemoStateStore(defaults: defaults)
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "id-card" })
        let key = try XCTUnwrap(store.photoKey(document: document, slot: .portrait))
        let defaultImage = try XCTUnwrap(NativeDemoDocumentAssetLoader.image(named: "demo_face_id_card.jpg"))
        let controller = NativeDemoSecretModeController(stateStore: store)
        let face = NativeDemoDocumentFaceView(document: document, stateStore: store, secretController: controller)
        let photo = try XCTUnwrap(face.subviews.recursiveFirst(of: NativeDemoEditablePhotoView.self))
        let replacement = UIGraphicsImageRenderer(size: CGSize(width: 32, height: 32)).image { context in
            UIColor.red.setFill()
            context.cgContext.fill(CGRect(x: 0, y: 0, width: 32, height: 32))
        }
        let replacementData = try XCTUnwrap(replacement.jpegData(compressionQuality: 0.8))

        controller.savePhoto(replacementData.base64EncodedString(), for: key)
        XCTAssertNotEqual(photo.image?.pngData(), defaultImage.pngData())

        controller.resetPhoto(for: key)
        XCTAssertEqual(photo.image?.pngData(), defaultImage.pngData())
    }

    func testForeignStackAndDocumentMenuControlsConsumeCardTouchAndDispatchRealActions() throws {
        let suiteName = "NativeDemoDocumentsTests.controls.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let controller = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: NativeDemoStateStore(defaults: defaults)
        )
        let window = host(controller)
        defer { window.isHidden = true }
        let collectionView = try XCTUnwrap(controller.view.subviews.recursiveFirst(of: UICollectionView.self))

        let foreignCell = try XCTUnwrap(
            controller.collectionView(collectionView, cellForItemAt: IndexPath(item: 1, section: 0))
                as? NativeDemoDocumentCell
        )
        var stackDispatchCount = 0
        foreignCell.faceView.onStackAction = { stackDispatchCount += 1 }
        XCTAssertFalse(foreignCell.cardFlipShouldReceiveTouch(in: foreignCell.faceView.stackButton))
        foreignCell.faceView.stackButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(stackDispatchCount, 1)
        XCTAssertFalse(foreignCell.isShowingCode)
        XCTAssertNil(controller.presentedViewController)

        let idCardCell = try XCTUnwrap(
            controller.collectionView(collectionView, cellForItemAt: IndexPath(item: 0, section: 0))
                as? NativeDemoDocumentCell
        )
        XCTAssertFalse(idCardCell.cardFlipShouldReceiveTouch(in: idCardCell.faceView.documentMenuButton))
        idCardCell.faceView.documentMenuButton.sendActions(for: .touchUpInside)
        XCTAssertFalse(idCardCell.isShowingCode)
        XCTAssertTrue(controller.presentedViewController is NativeDemoDocumentActionsViewController)
    }

    private func host(_ controller: UIViewController) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        UIView.performWithoutAnimation {
            controller.loadViewIfNeeded()
            window.layoutIfNeeded()
        }
        return window
    }
}

private extension Array where Element == UIView {
    func recursiveFirst<View: UIView>(of type: View.Type) -> View? {
        for view in self {
            if let match = view as? View { return match }
            if let match = view.subviews.recursiveFirst(of: type) { return match }
        }
        return nil
    }
}

private extension UIView {
    var visibleAccessibilityViews: [UIView] {
        guard !isHidden, alpha > 0.01, !accessibilityElementsHidden else { return [] }
        if isAccessibilityElement { return [self] }
        return subviews.flatMap { $0.visibleAccessibilityViews }
    }
}

private final class MutableDocumentsRepository: NativeDemoRepositoryProtocol {
    var documents: [NativeDemoDocument]
    private let base = NativeDemoRepository()

    init(documents: [NativeDemoDocument]) {
        self.documents = documents
    }

    var feed: NativeDemoFeed { base.feed }
    var serviceCategories: [NativeDemoServiceCategory] { base.serviceCategories }
    var menuSections: [NativeDemoMenuSection] { base.menuSections }
    var menuFooter: NativeDemoMenuFooter { base.menuFooter }
    var settingsRows: [NativeDemoSettingsRow] { base.settingsRows }
    var demoVersion: String { base.demoVersion }
}

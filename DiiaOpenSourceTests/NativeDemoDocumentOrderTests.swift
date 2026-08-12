import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoDocumentOrderTests: XCTestCase {
    func testOrderScreenUsesDemoGradientAndReferenceCardLanguageWithoutChangingGripGeometry() throws {
        let controller = NativeDemoDocumentOrderViewController(
            documents: NativeDemoRepository().documents,
            onSave: { _ in }
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        controller.loadViewIfNeeded()
        window.layoutIfNeeded()

        let gradient = try XCTUnwrap(controller.view.subviews.first as? NativeDemoGradientView)
        let collection = try XCTUnwrap(controller.view.subviews.compactMap { $0 as? UICollectionView }.first)
        let cell = controller.collectionView(
            collection,
            cellForItemAt: IndexPath(item: 0, section: 0)
        ) as! NativeDemoDocumentOrderCell
        cell.frame = CGRect(x: 16, y: 8, width: 358, height: 88)
        cell.layoutIfNeeded()

        XCTAssertEqual(gradient.frame, controller.view.bounds)
        XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
        XCTAssertEqual(cell.contentView.layer.cornerRadius, 20, accuracy: 0.001)
        XCTAssertEqual(cell.gripFrame.size, CGSize(width: 24, height: 24))
        XCTAssertTrue(cell.isGripHit(at: cell.gripCenter))
        XCTAssertFalse(cell.isGripHit(at: CGPoint(x: 24, y: 44)))
    }

    func testGripGatedGestureHandlerAllowsInteractiveMoveAndCollectionCallbackChangesOnlyInMemoryOrder() {
        let documents = NativeDemoRepository().documents
        var savedOrders: [[String]] = []
        let controller = NativeDemoDocumentOrderViewController(documents: documents) {
            savedOrders.append($0.map(\.id))
        }

        var begunIndexes: [IndexPath] = []
        var updatedLocations: [CGPoint] = []
        var endedCount = 0
        let sourceIndexPath = IndexPath(item: 0, section: 0)
        let location = CGPoint(x: 334, y: 44)

        controller.processReorderGesture(
            state: .began,
            location: location,
            indexPath: sourceIndexPath,
            isGripHit: false,
            beginInteractiveMovement: { begunIndexes.append($0); return true },
            updateInteractiveMovement: { updatedLocations.append($0) },
            endInteractiveMovement: { endedCount += 1 },
            cancelInteractiveMovement: {}
        )
        XCTAssertTrue(begunIndexes.isEmpty)

        controller.processReorderGesture(
            state: .began,
            location: location,
            indexPath: sourceIndexPath,
            isGripHit: true,
            beginInteractiveMovement: { begunIndexes.append($0); return true },
            updateInteractiveMovement: { updatedLocations.append($0) },
            endInteractiveMovement: { endedCount += 1 },
            cancelInteractiveMovement: {}
        )
        controller.processReorderGesture(
            state: .changed,
            location: CGPoint(x: 334, y: 132),
            indexPath: nil,
            isGripHit: false,
            beginInteractiveMovement: { _ in false },
            updateInteractiveMovement: { updatedLocations.append($0) },
            endInteractiveMovement: { endedCount += 1 },
            cancelInteractiveMovement: {}
        )
        controller.processReorderGesture(
            state: .ended,
            location: CGPoint(x: 334, y: 132),
            indexPath: nil,
            isGripHit: false,
            beginInteractiveMovement: { _ in false },
            updateInteractiveMovement: { updatedLocations.append($0) },
            endInteractiveMovement: { endedCount += 1 },
            cancelInteractiveMovement: {}
        )

        XCTAssertEqual(begunIndexes, [sourceIndexPath])
        XCTAssertEqual(updatedLocations, [CGPoint(x: 334, y: 132)])
        XCTAssertEqual(endedCount, 1)

        controller.collectionView(
            UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout()),
            moveItemAt: sourceIndexPath,
            to: IndexPath(item: 1, section: 0)
        )

        XCTAssertEqual(controller.documents.map(\.id), [
            "foreign-passport", "id-card", "taxpayer", "e-document", "driver-license"
        ])
        XCTAssertEqual(controller.title, "Змінити порядок")
        XCTAssertEqual(controller.documents.count, 5)
        controller.loadViewIfNeeded()
        let collectionView = controller.view.subviews.compactMap { $0 as? UICollectionView }.first
        XCTAssertEqual(collectionView?.numberOfItems(inSection: 0), 5)
        XCTAssertTrue(savedOrders.isEmpty)
    }

    func testAppResigningActiveSavesChangedOrderOnlyOnce() {
        var savedOrders: [[String]] = []
        let controller = NativeDemoDocumentOrderViewController(documents: NativeDemoRepository().documents) {
            savedOrders.append($0.map(\.id))
        }
        controller.moveDocument(from: 0, to: 1)

        controller.applicationWillResignActive()
        controller.applicationWillResignActive()

        XCTAssertEqual(savedOrders, [[
            "foreign-passport", "id-card", "taxpayer", "e-document", "driver-license"
        ]])
    }

    func testSavedOrderRestoresInANewDocumentsController() {
        let suiteName = "NativeDemoDocumentOrderTests.restored.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let stateStore = NativeDemoStateStore(defaults: defaults)
        let orderController = NativeDemoDocumentOrderViewController(
            documents: NativeDemoRepository().documents,
            onSave: { stateStore.setDocumentOrder($0.map(\.id)) }
        )
        orderController.moveDocument(from: 0, to: 1)

        orderController.applicationWillResignActive()
        let documentsController = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: NativeDemoStateStore(defaults: defaults)
        )

        XCTAssertEqual(documentsController.documentPages.map(\.id), [
            "foreign-passport", "id-card", "taxpayer", "e-document", "driver-license"
        ])
    }

    func testVoiceOverMoveActionsInvokeConfiguredCellCallbackAndRefreshBounds() {
        let documents = NativeDemoRepository().documents
        let controller = NativeDemoDocumentOrderViewController(documents: documents, onSave: { _ in })
        controller.loadViewIfNeeded()
        let collectionView = try! XCTUnwrap(controller.view.subviews.compactMap { $0 as? UICollectionView }.first)
        let firstCell = controller.collectionView(collectionView, cellForItemAt: IndexPath(item: 0, section: 0)) as! NativeDemoDocumentOrderCell
        firstCell.frame = CGRect(x: 0, y: 0, width: 358, height: 88)
        firstCell.layoutIfNeeded()

        XCTAssertTrue(firstCell.isAccessibilityElement)
        XCTAssertFalse(firstCell.contentView.isAccessibilityElement)
        XCTAssertEqual(firstCell.accessibilityTraits, .button)
        XCTAssertEqual(firstCell.accessibilityCustomActions?.map(\.name), ["Перемістити вниз"])
        XCTAssertTrue(firstCell.isGripHit(at: firstCell.gripCenter))
        XCTAssertFalse(firstCell.isGripHit(at: CGPoint(x: 24, y: 40)))
        let moveDown = try! XCTUnwrap(firstCell.accessibilityCustomActions?.first)
        let target = try! XCTUnwrap(moveDown.target)
        XCTAssertTrue(UIApplication.shared.sendAction(moveDown.selector, to: target, from: moveDown, for: nil))
        XCTAssertEqual(controller.documents.map(\.id), [
            "foreign-passport", "id-card", "taxpayer", "e-document", "driver-license"
        ])

        let updatedFirstCell = controller.collectionView(collectionView, cellForItemAt: IndexPath(item: 0, section: 0)) as! NativeDemoDocumentOrderCell
        XCTAssertEqual(updatedFirstCell.accessibilityCustomActions?.count, 1)

        let movedCell = controller.collectionView(collectionView, cellForItemAt: IndexPath(item: 1, section: 0)) as! NativeDemoDocumentOrderCell
        XCTAssertEqual(movedCell.accessibilityCustomActions?.count, 2)

        let lastCell = controller.collectionView(collectionView, cellForItemAt: IndexPath(item: documents.count - 1, section: 0)) as! NativeDemoDocumentOrderCell
        XCTAssertEqual(lastCell.accessibilityCustomActions?.map(\.name), ["Перемістити вгору"])
    }

    func testDocumentsReorderIntegrationPersistsAndRefreshesCarousel() {
        let suiteName = "NativeDemoDocumentOrderTests.integration.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let documentsController = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: NativeDemoStateStore(defaults: defaults)
        )
        let orderController = documentsController.makeDocumentOrderController()

        orderController.moveDocument(from: 0, to: 1)
        orderController.applicationWillResignActive()

        XCTAssertEqual(Array(documentsController.documentPages.map(\.id).prefix(2)), ["foreign-passport", "id-card"])
    }

    func testExistingDocumentsControllerRefreshesAfterMenuSettingsReorderOnAppearance() {
        let suiteName = "NativeDemoDocumentOrderTests.menu-integration.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let repository = NativeDemoRepository()
        let stateStore = NativeDemoStateStore(defaults: defaults)
        let documentsController = NativeDemoDocumentsViewController(
            repository: repository,
            stateStore: stateStore
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = documentsController
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        documentsController.loadViewIfNeeded()
        documentsController.updateVisiblePage(to: 3)
        documentsController.beginAppearanceTransition(false, animated: false)
        documentsController.endAppearanceTransition()

        let menuPresenter = NativeDemoMenuPresenter(
            repository: repository,
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )
        let settingsController = NativeDemoSettingsViewController(presenter: menuPresenter)
        let orderController = settingsController.makeDocumentOrderController()
        orderController.moveDocument(from: 0, to: 1)
        orderController.applicationWillResignActive()

        XCTAssertEqual(documentsController.documentPages.first?.id, "id-card")
        documentsController.beginAppearanceTransition(true, animated: false)
        documentsController.endAppearanceTransition()

        XCTAssertEqual(Array(documentsController.documentPages.map(\.id).prefix(2)), ["foreign-passport", "id-card"])
        XCTAssertEqual(documentsController.currentPage, 3)
    }
}

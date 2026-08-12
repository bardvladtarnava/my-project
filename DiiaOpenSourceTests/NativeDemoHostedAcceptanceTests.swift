import PhotosUI
import XCTest
import UIKit
import DiiaDocumentsCommonTypes
@testable import DiiaOpenSource

final class NativeDemoHostedAcceptanceTests: XCTestCase {
    func testDefaultLaunchRoutesToHostedNativeFeedAndFeedControlRemainsOfflineNoOp() throws {
        XCTAssertTrue(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource"]))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let navigationController = UINavigationController()
        AppRouter.instance.configure(window: window, navigationController: navigationController)

        AppRouter.instance.start()
        window.layoutIfNeeded()

        let root = try XCTUnwrap(navigationController.viewControllers.first as? NativeDemoTabBarController)
        root.loadViewIfNeeded()
        root.view.layoutIfNeeded()
        let feed = try XCTUnwrap(root.selectedController as? NativeDemoFeedViewController)
        let invincibility = try XCTUnwrap(
            feed.view.hostedRecursiveFirst(withAccessibilityIdentifier: "nativeDemo.feed.invincibility") as? UIControl
        )

        invincibility.sendActions(for: .touchUpInside)

        XCTAssertTrue(root.parent === navigationController)
        XCTAssertEqual(root.children.count, 1)
        XCTAssertTrue(root.children.first === feed)
        XCTAssertTrue(feed.view.isDescendant(of: root.view))
        XCTAssertTrue(feed.routedActionIDs.isEmpty)
        XCTAssertTrue(root.view.hostedRecursiveViews.allSatisfy {
            !String(reflecting: type(of: $0)).contains("WKWebView")
        })
        XCTAssertTrue(AppRouter.instance.didFinishStarting)
        XCTAssertTrue(AppRouter.instance.didFinishStartingWithPincode)
        window.isHidden = true
    }

    func testHostedDocumentFlipAndQRRetryUseLiveAccessibilityAndButtonActions() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        var shouldFailRendering = true
        var renderCount = 0
        let renderedImage = UIGraphicsImageRenderer(size: CGSize(width: 32, height: 32)).image { context in
            UIColor.black.setFill()
            context.cgContext.fill(CGRect(x: 0, y: 0, width: 32, height: 32))
        }
        let qrService = NativeDemoQRService { _, _ in
            renderCount += 1
            return shouldFailRendering ? nil : renderedImage
        }
        let controller = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: store,
            qrService: qrService
        )
        let (root, window) = hostDemoRoot(moduleProvider: HostedModuleProvider(documents: controller))
        defer { window.isHidden = true }
        root.processAction(action: .documents(type: nil))
        window.layoutIfNeeded()
        XCTAssertTrue(root.selectedController === controller)
        let cell = try documentCell(at: 0, in: controller)
        let flipControl = try XCTUnwrap(
            cell.contentView.hostedRecursiveFirst(withAccessibilityIdentifier: "nativeDemo.document.flip")
        )

        XCTAssertTrue(flipControl.accessibilityActivate())
        XCTAssertTrue(cell.isShowingCode)
        XCTAssertTrue(cell.codeView.isShowingRenderError)
        XCTAssertFalse(cell.codeView.retryButton.isHidden)
        let rendersBeforeRetry = renderCount

        shouldFailRendering = false
        cell.codeView.retryButton.sendActions(for: .touchUpInside)

        XCTAssertEqual(renderCount, rendersBeforeRetry + 1)
        XCTAssertFalse(cell.codeView.isShowingRenderError)
        XCTAssertNotNil(cell.codeView.renderedImage)
        XCTAssertTrue(cell.codeView.retryButton.isHidden)
        XCTAssertTrue(flipControl.accessibilityActivate())
        XCTAssertFalse(cell.isShowingCode)
    }

    func testHostedSecretUsesLiveTextResetAndPhotoPickerCancellationActions() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        store.setSecretMode(true)
        let repository = NativeDemoRepository()
        let factory = NativeDemoModuleFactory(repository: repository, stateStore: store)
        let (root, window) = hostDemoRoot(moduleProvider: factory)
        defer { window.isHidden = true }
        root.processAction(action: .documents(type: nil))
        window.layoutIfNeeded()
        let controller = try XCTUnwrap(root.selectedController as? NativeDemoDocumentsViewController)
        let document = try XCTUnwrap(repository.documents.first { $0.id == "id-card" })
        let cell = try documentCell(at: 0, in: controller)
        let editableText = try XCTUnwrap(cell.faceView.hostedRecursiveFirst(of: NativeDemoEditableTextView.self))
        let textKey = try XCTUnwrap(editableText.accessibilityIdentifier)
        controller.secretModeController.saveText("Temporary hosted value", for: textKey)

        XCTAssertTrue(editableText.accessibilityActivate())
        let textAlert = try XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(textAlert.actions.count, 3)
        XCTAssertEqual(textAlert.textFields?.count, 1)
        XCTAssertEqual(store.snapshot.texts[textKey], "Temporary hosted value")
        try activateAlertAction(titled: try XCTUnwrap(textAlert.actions[1].title), in: textAlert)
        XCTAssertNil(store.snapshot.texts[textKey])
        XCTAssertNil(controller.presentedViewController)

        let photoKey = try XCTUnwrap(store.photoKey(document: document, slot: .portrait))
        let editablePhoto = try XCTUnwrap(cell.faceView.hostedRecursiveFirst(of: NativeDemoEditablePhotoView.self))
        controller.secretModeController.savePhoto("existing", for: photoKey)
        XCTAssertTrue(editablePhoto.accessibilityActivate())
        let picker = try XCTUnwrap(controller.presentedViewController as? PHPickerViewController)

        controller.secretModeController.picker(picker, didFinishPicking: [])
        let cancellation = expectation(description: "Hosted picker cancellation completes")
        DispatchQueue.main.async { cancellation.fulfill() }
        wait(for: [cancellation], timeout: 1)
        XCTAssertEqual(store.snapshot.photos[photoKey], "existing")
        XCTAssertNil(controller.presentedViewController)
    }

    func testPhotoPickerResultHandlerStoresSuccessAndPresentsErrorOutsideHostedPickerInteraction() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        let controller = NativeDemoDocumentsViewController(
            repository: NativeDemoRepository(),
            stateStore: store
        )
        let window = host(controller)
        defer { window.isHidden = true }
        let document = try XCTUnwrap(NativeDemoRepository().documents.first { $0.id == "id-card" })
        let photoKey = try XCTUnwrap(store.photoKey(document: document, slot: .portrait))
        controller.secretModeController.savePhoto("existing", for: photoKey)

        let image = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64)).image { context in
            UIColor.blue.setFill()
            context.cgContext.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
        }
        controller.secretModeController.handlePhotoPickerResult(image: image, for: photoKey)
        XCTAssertNotEqual(store.snapshot.photos[photoKey], "existing")
        XCTAssertNil(controller.presentedViewController)

        controller.secretModeController.handlePhotoPickerResult(image: nil, for: photoKey)
        let errorAlert = try XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(errorAlert.title, NativeDemoSecretModeController.photoErrorModel.title)
        XCTAssertEqual(errorAlert.actions.count, 1)
    }

    func testHostedManagementButtonsAndOrderCloseRefreshTheExistingDocumentsController() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        let factory = NativeDemoModuleFactory(repository: NativeDemoRepository(), stateStore: store)
        let (root, window) = hostDemoRoot(moduleProvider: factory)
        defer { window.isHidden = true }
        root.processAction(action: .documents(type: nil))
        window.layoutIfNeeded()
        let controller = try XCTUnwrap(root.selectedController as? NativeDemoDocumentsViewController)
        let collectionView = try XCTUnwrap(controller.view.hostedRecursiveFirst(of: UICollectionView.self))
        let managementPath = IndexPath(item: controller.pageCount - 1, section: 0)
        collectionView.scrollToItem(at: managementPath, at: .centeredHorizontally, animated: false)
        window.layoutIfNeeded()
        controller.view.layoutIfNeeded()
        let managementCell = try XCTUnwrap(collectionView.cellForItem(at: managementPath) as? NativeDemoDocumentManagementCell)

        managementCell.addButton.sendActions(for: .touchUpInside)
        let addSheet = try XCTUnwrap(controller.presentedViewController)
        XCTAssertEqual(addSheet.modalPresentationStyle, .pageSheet)
        controller.dismiss(animated: false)

        managementCell.reorderButton.sendActions(for: .touchUpInside)
        let navigationController = try XCTUnwrap(controller.presentedViewController as? UINavigationController)
        let orderController = try XCTUnwrap(
            navigationController.viewControllers.first as? NativeDemoDocumentOrderViewController
        )
        orderController.loadViewIfNeeded()
        window.layoutIfNeeded()
        orderController.view.layoutIfNeeded()
        let orderCollection = try XCTUnwrap(orderController.view.hostedRecursiveFirst(of: UICollectionView.self))
        let firstTwoBeforeMove = Array(controller.documentPages.map(\.id).prefix(2))

        let firstCell = try XCTUnwrap(
            orderCollection.cellForItem(at: IndexPath(item: 0, section: 0)) as? NativeDemoDocumentOrderCell
        )
        let moveDown = try XCTUnwrap(firstCell.accessibilityCustomActions?.first)
        let moveTarget = try XCTUnwrap(moveDown.target)
        XCTAssertTrue(UIApplication.shared.sendAction(moveDown.selector, to: moveTarget, from: moveDown, for: nil))
        let closeButton = try XCTUnwrap(orderController.navigationItem.leftBarButtonItem)
        let closeAction = try XCTUnwrap(closeButton.action)
        XCTAssertTrue(UIApplication.shared.sendAction(closeAction, to: closeButton.target, from: closeButton, for: nil))

        XCTAssertNil(controller.presentedViewController)
        XCTAssertEqual(Array(controller.documentPages.map(\.id).prefix(2)), Array(firstTwoBeforeMove.reversed()))
        XCTAssertEqual(store.snapshot.documentOrder.prefix(2), controller.documentPages.map(\.id).prefix(2))
    }

    func testHostedServicesSearchButtonFocusAndEditingEventUseProductionActions() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        let factory = NativeDemoModuleFactory(repository: NativeDemoRepository(), stateStore: store)
        let (root, window) = hostDemoRoot(moduleProvider: factory)
        defer { window.isHidden = true }
        root.processAction(action: .publicService)
        window.layoutIfNeeded()
        let controller = try XCTUnwrap(root.selectedController as? NativeDemoServicesViewController)

        controller.searchButton.sendActions(for: .touchUpInside)

        let search = try XCTUnwrap(controller.presentedViewController as? NativeDemoServiceSearchViewController)
        XCTAssertEqual(search.modalPresentationStyle, .fullScreen)
        search.loadViewIfNeeded()
        search.beginAppearanceTransition(true, animated: false)
        search.endAppearanceTransition()
        XCTAssertTrue(search.searchTextField.isFirstResponder)

        search.searchTextField.text = "\u{0434}\u{0456}"
        search.searchTextField.sendActions(for: .editingChanged)
        XCTAssertEqual(search.visibleResults.map(\.id), ["diiaCard"])
        search.backButton.sendActions(for: .touchUpInside)
        XCTAssertNil(controller.presentedViewController)
    }

    func testHostedMenuUpdateAndLogoutButtonsKeepExternalAndStateEffectsSafe() throws {
        let (store, cleanup) = makeStateStore()
        defer { cleanup() }
        store.setText("Saved", for: "text/demo")
        var openedURLs: [URL] = []
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: store,
            deviceID: "demo-device-id",
            urlOpener: { url, _, completion in
                openedURLs.append(url)
                completion(false)
            }
        )
        let controller = NativeDemoMenuViewController(presenter: presenter)
        presenter.attach(view: controller)
        let (root, window) = hostDemoRoot(moduleProvider: HostedModuleProvider(menu: controller))
        defer { window.isHidden = true }
        root.processAction(action: .settings)
        window.layoutIfNeeded()
        XCTAssertTrue(root.selectedController === controller)

        let updateButton = try XCTUnwrap(
            controller.view.hostedRecursiveFirst(withAccessibilityIdentifier: "nativeDemo.menu.row.update") as? UIButton
        )
        updateButton.sendActions(for: .touchUpInside)
        let updateAlert = try XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(openedURLs.count, 0)
        XCTAssertEqual(updateAlert.actions.count, 2)
        try activateAlertAction(titled: try XCTUnwrap(updateAlert.actions[1].title), in: updateAlert)
        let feedback = expectation(description: "Hosted update failure feedback")
        DispatchQueue.main.async { feedback.fulfill() }
        wait(for: [feedback], timeout: 1)
        let failureAlert = try XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(failureAlert.actions.count, 1)
        XCTAssertEqual(openedURLs, [URL(string: "https://apps.apple.com/ua/app/id1489717872")!])
        controller.dismiss(animated: false)

        let beforeLogout = store.snapshot
        let logoutButton = try XCTUnwrap(
            controller.view.hostedRecursiveFirst(withAccessibilityIdentifier: "nativeDemo.menu.logout") as? UIButton
        )
        logoutButton.sendActions(for: .touchUpInside)
        let logoutAlert = try XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(logoutAlert.actions.count, 2)
        XCTAssertEqual(logoutAlert.actions.last?.style, .destructive)
        try activateAlertAction(titled: try XCTUnwrap(logoutAlert.actions.last?.title), in: logoutAlert)
        XCTAssertNil(controller.presentedViewController)
        XCTAssertEqual(store.snapshot, beforeLogout)
    }

    private func documentCell(
        at index: Int,
        in controller: NativeDemoDocumentsViewController
    ) throws -> NativeDemoDocumentCell {
        let collectionView = try XCTUnwrap(controller.view.hostedRecursiveFirst(of: UICollectionView.self))
        let path = IndexPath(item: index, section: 0)
        if let visible = collectionView.cellForItem(at: path) as? NativeDemoDocumentCell {
            return visible
        }
        return try XCTUnwrap(
            controller.collectionView(collectionView, cellForItemAt: path) as? NativeDemoDocumentCell
        )
    }

    private func host(_ controller: UIViewController) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let animationsWereEnabled = UIView.areAnimationsEnabled
        UIView.setAnimationsEnabled(false)
        addTeardownBlock { UIView.setAnimationsEnabled(animationsWereEnabled) }
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        window.layoutIfNeeded()
        controller.view.layoutIfNeeded()
        return window
    }

    private func hostDemoRoot(
        moduleProvider: MainTabModuleProviding
    ) -> (NativeDemoTabBarController, UIWindow) {
        let root = NativeDemoTabBarController(moduleProvider: moduleProvider)
        return (root, host(root))
    }

    private func activateAlertAction(titled title: String, in alert: UIAlertController) throws {
        alert.loadViewIfNeeded()
        alert.view.setNeedsLayout()
        alert.view.layoutIfNeeded()
        let actionElement = try XCTUnwrap(
            alert.view.hostedRecursiveViews.first {
                $0.isAccessibilityElement &&
                    $0.accessibilityLabel == title &&
                    $0.accessibilityTraits.contains(.button)
            },
            "UIAlertController did not expose an accessible action titled \(title)."
        )
        XCTAssertTrue(actionElement.accessibilityActivate(), "Could not activate live alert action \(title).")
    }

    private func makeStateStore() -> (NativeDemoStateStore, () -> Void) {
        let suiteName = "NativeDemoHostedAcceptanceTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return (NativeDemoStateStore(defaults: defaults), {
            defaults.removePersistentDomain(forName: suiteName)
        })
    }
}

private final class HostedModuleProvider: MainTabModuleProviding {
    private let feed: UIViewController
    private let documents: UIViewController
    private let services: UIViewController
    private let menu: UIViewController

    init(
        feed: UIViewController = UIViewController(),
        documents: UIViewController = UIViewController(),
        services: UIViewController = UIViewController(),
        menu: UIViewController = UIViewController()
    ) {
        self.feed = feed
        self.documents = documents
        self.services = services
        self.menu = menu
    }

    func feedModule() -> UIViewController { feed }

    func documentsModule(holder _: DocumentCollectionHolderProtocol) -> UIViewController { documents }

    func servicesModule() -> UIViewController { services }

    func menuModule() -> UIViewController { menu }
}

private extension UIView {
    var hostedRecursiveViews: [UIView] { [self] + subviews.flatMap(\.hostedRecursiveViews) }

    func hostedRecursiveFirst<View: UIView>(of type: View.Type) -> View? {
        if let match = self as? View { return match }
        return subviews.lazy.compactMap { $0.hostedRecursiveFirst(of: type) }.first
    }

    func hostedRecursiveFirst(withAccessibilityIdentifier identifier: String) -> UIView? {
        if accessibilityIdentifier == identifier { return self }
        return subviews.lazy.compactMap {
            $0.hostedRecursiveFirst(withAccessibilityIdentifier: identifier)
        }.first
    }
}

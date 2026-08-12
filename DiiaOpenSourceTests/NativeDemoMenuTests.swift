import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoMenuTests: XCTestCase {
    func testMenuUsesRepositorySectionAndRowOrderWithCurrentSecretLabel() {
        let stateStore = makeStateStore()
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )

        XCTAssertEqual(presenter.sections.map(\.id), ["personal", "signing", "settings", "support"])
        XCTAssertEqual(presenter.sections.map { $0.items.map(\.id) }, [
            ["notifications"],
            ["diia-sign", "signing-history"],
            ["settings", "update", "devices", "secret-mode"],
            ["support", "copy-device-id", "faq"]
        ])
        XCTAssertEqual(presenter.sections[2].items.last?.title, "Секретний режим: вимкнено")
        XCTAssertEqual(presenter.footer.logout.title, "Вийти")
        XCTAssertEqual(presenter.footer.policy.resource, "https://diia.gov.ua/app_policy")
    }

    func testSecretModeToggleUpdatesLabelAndPreservesSavedDemoEdits() {
        let stateStore = makeStateStore()
        stateStore.setText("Змінений текст", for: "text/demo")
        stateStore.setPhoto("photo-data", for: "photo/demo")
        stateStore.setOffset(.init(x: 5, y: 7), for: "offset/demo")
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )

        XCTAssertEqual(presenter.perform(route: .secretMode), .reloadMenu)
        XCTAssertTrue(stateStore.snapshot.isSecretModeEnabled)
        XCTAssertEqual(presenter.sections[2].items.last?.title, "Секретний режим: увімкнено")

        XCTAssertEqual(presenter.perform(route: .secretMode), .reloadMenu)
        XCTAssertFalse(stateStore.snapshot.isSecretModeEnabled)
        XCTAssertEqual(presenter.sections[2].items.last?.title, "Секретний режим: вимкнено")
        XCTAssertEqual(stateStore.snapshot.texts["text/demo"], "Змінений текст")
        XCTAssertEqual(stateStore.snapshot.photos["photo/demo"], "photo-data")
        XCTAssertEqual(stateStore.snapshot.offsets["offset/demo"], .init(x: 5, y: 7))
    }

    func testRoutesProvideEmptyAndLocalOnlyNativeScreens() {
        let presenter = makePresenter()

        XCTAssertEqual(presenter.perform(route: .notifications), .stub(.init(title: "Повідомлення", message: nil)))
        XCTAssertEqual(presenter.perform(route: .faq), .stub(.init(title: "Питання та відповіді", message: nil)))
        XCTAssertEqual(presenter.perform(route: .diiaSign), .stub(.init(
            title: "Дія.Підпис",
            message: "Дія.Підпис недоступний у демо-версії."
        )))
        XCTAssertEqual(presenter.perform(route: .devices), .stub(.init(
            title: "Підключені пристрої",
            message: "У демо-версії немає підключених пристроїв."
        )))
        XCTAssertEqual(presenter.perform(route: .support), .stub(.init(
            title: "Служба підтримки",
            message: "Служба підтримки недоступна у демо-версії."
        )))
        XCTAssertEqual(presenter.perform(route: .signingHistory), .message(.init(
            title: "Історія підписань",
            message: "Історія підписань недоступна у демо-версії."
        )))

        let empty = NativeDemoStubViewController(descriptor: .init(title: "Повідомлення", message: nil))
        empty.loadViewIfNeeded()
        XCTAssertEqual(empty.title, "Повідомлення")
        XCTAssertNil(empty.message)
        XCTAssertNotNil(empty.view.findSubview(withAccessibilityIdentifier: "nativeDemo.visual.gradient"))
    }

    func testCopyDeviceIDReportsSuccessAndFailure() {
        var copiedValue: String?
        let success = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: makeStateStore(),
            deviceID: "demo-device-id",
            pasteboardWriter: { value in copiedValue = value; return true }
        )
        XCTAssertEqual(success.perform(route: .copyDeviceID), .message(.init(
            title: "Номер пристрою",
            message: "Номер пристрою скопійовано."
        )))
        XCTAssertEqual(copiedValue, "demo-device-id")

        let failure = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: makeStateStore(),
            deviceID: "demo-device-id",
            pasteboardWriter: { _ in false }
        )
        XCTAssertEqual(failure.perform(route: .copyDeviceID), .message(.init(
            title: "Номер пристрою",
            message: "Не вдалося скопіювати номер пристрою."
        )))
    }

    func testUpdateRequiresConfirmationBeforeOpeningAppStoreURL() {
        let presenter = makePresenter()
        XCTAssertEqual(presenter.perform(route: .update), .updateConfirmation(.init(
            title: "Оновити застосунок?",
            message: "Відкрити сторінку застосунку в App Store?",
            cancelTitle: "Скасувати",
            confirmTitle: "Відкрити",
            url: URL(string: "https://apps.apple.com/ua/app/id1489717872")!
        )))
    }

    func testConfirmedUpdateUsesInjectedCompletionOpenerAndReportsFailure() {
        let feedback = expectation(description: "Native App Store failure feedback")
        var openedURL: URL?
        var openedOptions: [UIApplication.OpenExternalURLOptionsKey: Any]?
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: makeStateStore(),
            deviceID: "demo-device-id",
            urlOpener: { url, options, completion in
                openedURL = url
                openedOptions = options
                completion(false)
            }
        )
        let view = NativeDemoMenuViewSpy()
        view.onPresent = { action in
            if action == .message(.init(
                title: "Не вдалося відкрити App Store",
                message: "Спробуйте ще раз."
            )) {
                feedback.fulfill()
            }
        }
        presenter.attach(view: view)
        let action = presenter.perform(route: .update)
        guard case .updateConfirmation(let confirmation) = action else {
            return XCTFail("Update must require confirmation")
        }

        XCTAssertNil(openedURL, "Building the confirmation must not open the URL")
        presenter.confirmUpdate(confirmation)
        wait(for: [feedback], timeout: 1)

        XCTAssertEqual(openedURL?.absoluteString, "https://apps.apple.com/ua/app/id1489717872")
        XCTAssertEqual(openedOptions?.count, 0)
        XCTAssertEqual(view.presentedActions.last, .message(.init(
            title: "Не вдалося відкрити App Store",
            message: "Спробуйте ще раз."
        )))
    }

    func testConfirmedUpdateSuccessOpensExactURLWithoutFailureFeedback() {
        var openedURL: URL?
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: makeStateStore(),
            deviceID: "demo-device-id",
            urlOpener: { url, options, completion in
                openedURL = url
                XCTAssertTrue(options.isEmpty)
                completion(true)
            }
        )
        let view = NativeDemoMenuViewSpy()
        presenter.attach(view: view)
        guard case .updateConfirmation(let confirmation) = presenter.perform(route: .update) else {
            return XCTFail("Update must require confirmation")
        }

        presenter.confirmUpdate(confirmation)

        XCTAssertEqual(openedURL?.absoluteString, "https://apps.apple.com/ua/app/id1489717872")
        XCTAssertTrue(view.presentedActions.isEmpty)
    }

    func testLogoutUsesExactConfirmationAndLeavesDemoStateUntouched() {
        let stateStore = makeStateStore()
        stateStore.setSecretMode(true)
        stateStore.setText("Змінений текст", for: "text/demo")
        stateStore.setDocumentOrder(["foreign-passport", "id-card"])
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )
        let beforeLogout = stateStore.snapshot

        XCTAssertEqual(presenter.logoutAlert, .init(
            title: "Хочете вийти із застосунку?",
            message: "Для входу буде потрібна повторна авторизація",
            cancelTitle: "Залишитися",
            confirmTitle: "Вийти"
        ))
        XCTAssertEqual(presenter.perform(route: .logout), .logoutConfirmation(presenter.logoutAlert))
        presenter.logout()

        XCTAssertEqual(stateStore.snapshot, beforeLogout)
    }

    func testPolicyActionReportsLocalOfflineMessageThroughAttachedView() {
        let presenter = makePresenter()
        let view = NativeDemoMenuViewSpy()
        presenter.attach(view: view)

        presenter.showPersonalDataMessage()

        XCTAssertEqual(view.presentedActions, [.message(.init(
            title: "Повідомлення про обробку персональних даних",
            message: "Політика доступна у демо-версії без переходу в мережу."
        ))])
    }

    func testSettingsUseRequiredOrderAndSharedDocumentOrderStore() {
        let stateStore = makeStateStore()
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )
        let settings = NativeDemoSettingsViewController(presenter: presenter)

        XCTAssertEqual(settings.rows.map(\.title), [
            "Змінити порядок документів",
            "Змінити код для входу",
            "Налаштувати сповіщення",
            "Біометрична авторизація"
        ])
        XCTAssertEqual(settings.rows.map(\.kind), [.documentOrder, .pin, .notifications, .biometric])
        XCTAssertFalse(settings.isBiometricEnabled)
        settings.setBiometricEnabled(true)
        XCTAssertTrue(settings.isBiometricEnabled)

        let order = settings.makeDocumentOrderController()
        order.moveDocument(from: 0, to: 1)
        order.applicationWillResignActive()
        XCTAssertEqual(Array(stateStore.snapshot.documentOrder.prefix(2)), ["foreign-passport", "id-card"])
    }

    func testDemoMenuModuleBuildsDedicatedLightGradientControllerWithExactRowsAndVersion() {
        let stateStore = makeStateStore()
        let controller = NativeDemoMenuModule(
            repository: NativeDemoRepository(),
            stateStore: stateStore
        ).viewController()

        let menu = try! XCTUnwrap(controller as? NativeDemoMenuViewController)
        XCTAssertEqual(menu.overrideUserInterfaceStyle, .light)
        menu.loadViewIfNeeded()

        XCTAssertNotNil(menu.view.findSubview(withAccessibilityIdentifier: "nativeDemo.visual.gradient"))
        XCTAssertEqual(menu.displayedVersion, "4.25.4.3")
        XCTAssertEqual(menu.displayedSectionIDs, ["personal", "signing", "settings", "support"])
        XCTAssertEqual(menu.displayedRowIDs, [
            "notifications",
            "diia-sign", "signing-history",
            "settings", "update", "devices", "secret-mode",
            "support", "copy-device-id", "faq"
        ])
        XCTAssertEqual(menu.view.recursiveLabelTexts.filter { $0 == "Повідомлення" }.count, 1)
        XCTAssertEqual(menu.view.recursiveLabelTexts.filter { $0 == "Секретний режим: вимкнено" }.count, 1)
    }

    func testDemoMenuRowsDispatchThroughAttachedPresenterAndRefreshSecretLabel() {
        let stateStore = makeStateStore()
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )
        let controller = NativeDemoMenuViewController(presenter: presenter)
        presenter.attach(view: controller)
        controller.loadViewIfNeeded()

        XCTAssertTrue(controller.selectRow(withID: "secret-mode"))
        XCTAssertTrue(stateStore.snapshot.isSecretModeEnabled)
        XCTAssertTrue(controller.view.recursiveLabelTexts.contains("Секретний режим: увімкнено"))
        XCTAssertFalse(controller.selectRow(withID: "unknown-route"))
    }

    func testDemoMenuSectionUsesTranslucentCardExactSeparatorsAndAccessibleButtons() {
        let section = NativeDemoMenuSectionView(section: .init(id: "settings", items: [
            .init(id: "settings", title: "Налаштування", route: "settings"),
            .init(id: "update", title: "Оновити застосунок", route: "update"),
            .init(id: "devices", title: "Підключені пристрої", route: "devices")
        ]), onSelect: { _ in })

        XCTAssertEqual(section.rowIDs, ["settings", "update", "devices"])
        XCTAssertEqual(section.separatorCount, 2)
        XCTAssertEqual(section.layer.cornerRadius, NativeDemoVisualStyle.cardCornerRadius)
        XCTAssertEqual(section.backgroundColor, NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity))
        XCTAssertTrue(section.accessibleRows.allSatisfy { $0.accessibilityTraits.contains(.button) })
    }

    func testDemoMenuLocalRoutesForceLightPastelTheme() {
        let presenter = makePresenter()
        let settings = NativeDemoSettingsViewController(presenter: presenter)
        let stub = NativeDemoStubViewController(descriptor: .init(title: "Повідомлення", message: nil))

        XCTAssertEqual(settings.overrideUserInterfaceStyle, .light)
        XCTAssertEqual(stub.overrideUserInterfaceStyle, .light)
        settings.loadViewIfNeeded()
        stub.loadViewIfNeeded()
        XCTAssertNotNil(settings.view.findSubview(withAccessibilityIdentifier: "nativeDemo.visual.gradient"))
        XCTAssertNotNil(stub.view.findSubview(withAccessibilityIdentifier: "nativeDemo.visual.gradient"))
    }

    func testDemoMenuHeaderUsesAndroidVersionWhileLegacyKeepsTheIOSVersion() {
        let (demoController, demoWindow) = makeMenuViewController()
        defer { demoWindow.isHidden = true }
        XCTAssertTrue(demoController.view.recursiveLabelTexts.contains { $0.contains("4.25.4.3") })

        let legacyController = MenuViewController.storyboardInstantiate()
        let legacyPresenter = MenuPresenter(view: legacyController)
        legacyController.presenter = legacyPresenter
        let legacyWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        legacyWindow.rootViewController = legacyController
        legacyWindow.makeKeyAndVisible()
        defer { legacyWindow.isHidden = true }
        legacyController.loadViewIfNeeded()

        XCTAssertTrue(legacyController.view.recursiveLabelTexts.contains {
            $0.contains(AppConstants.App.appVersion)
        })
    }

    func testSelectDispatchesActionsToAttachedMenuViewAndReloadsSecretMode() {
        let stateStore = makeStateStore()
        let presenter = NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: stateStore,
            deviceID: "demo-device-id"
        )
        let view = NativeDemoMenuViewSpy()
        presenter.attach(view: view)

        presenter.configureView()
        presenter.select(routeString: NativeDemoMenuRoute.notifications.rawValue)
        presenter.select(routeString: NativeDemoMenuRoute.secretMode.rawValue)
        presenter.select(routeString: "unknown-route")

        XCTAssertEqual(view.presentedActions, [
            .stub(.init(title: "Повідомлення", message: nil)),
            .reloadMenu
        ])
        XCTAssertEqual(view.renderedSections.count, 2)
        XCTAssertEqual(view.renderedSections.last?[2].items.last?.title, "Секретний режим: увімкнено")
        XCTAssertTrue(stateStore.snapshot.isSecretModeEnabled)
    }

    func testModalRootControllersExposeAccessibleCloseControlsWithWiredHandlers() {
        var stubDismissals = 0
        let stub = NativeDemoStubViewController(
            descriptor: .init(title: "Повідомлення", message: nil),
            onDismiss: { stubDismissals += 1 }
        )
        stub.loadViewIfNeeded()
        let stubClose = try! XCTUnwrap(stub.navigationItem.leftBarButtonItem)
        XCTAssertEqual(stubClose.accessibilityLabel, "Закрити")
        XCTAssertTrue(UIApplication.shared.sendAction(stubClose.action!, to: stubClose.target, from: stubClose, for: nil))
        XCTAssertEqual(stubDismissals, 1)

        var settingsDismissals = 0
        let settings = NativeDemoSettingsViewController(
            presenter: makePresenter(),
            onDismiss: { settingsDismissals += 1 }
        )
        settings.loadViewIfNeeded()
        let settingsClose = try! XCTUnwrap(settings.navigationItem.leftBarButtonItem)
        XCTAssertEqual(settingsClose.accessibilityLabel, "Закрити")
        XCTAssertTrue(UIApplication.shared.sendAction(settingsClose.action!, to: settingsClose.target, from: settingsClose, for: nil))
        XCTAssertEqual(settingsDismissals, 1)
    }

    func testMenuViewPresentsNativeModalAndConfirmationActions() {
        let (controller, window) = makeMenuViewController()
        defer { window.isHidden = true }
        controller.presentDemoMenu(action: .stub(.init(title: "Повідомлення", message: nil)))

        let stubNavigation = try! XCTUnwrap(controller.presentedViewController as? UINavigationController)
        XCTAssertEqual(stubNavigation.modalPresentationStyle, .fullScreen)
        XCTAssertTrue(stubNavigation.topViewController is NativeDemoStubViewController)
        controller.dismiss(animated: false)

        controller.presentDemoMenu(action: .settings)
        let settingsNavigation = try! XCTUnwrap(controller.presentedViewController as? UINavigationController)
        XCTAssertEqual(settingsNavigation.modalPresentationStyle, .fullScreen)
        XCTAssertTrue(settingsNavigation.topViewController is NativeDemoSettingsViewController)
        controller.dismiss(animated: false)

        controller.presentDemoMenu(action: .updateConfirmation(.init(
            title: "Оновити застосунок?",
            message: "Відкрити сторінку застосунку в App Store?",
            cancelTitle: "Скасувати",
            confirmTitle: "Відкрити",
            url: URL(string: "https://apps.apple.com/ua/app/id1489717872")!
        )))
        let updateAlert = try! XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(updateAlert.actions.map(\.title), ["Скасувати", "Відкрити"])
        controller.dismiss(animated: false)

        controller.presentDemoMenu(action: .logoutConfirmation(makePresenter().logoutAlert))
        let logoutAlert = try! XCTUnwrap(controller.presentedViewController as? UIAlertController)
        XCTAssertEqual(logoutAlert.actions.map(\.title), ["Залишитися", "Вийти"])
    }

    private func makePresenter() -> NativeDemoMenuPresenter {
        NativeDemoMenuPresenter(
            repository: NativeDemoRepository(),
            stateStore: makeStateStore(),
            deviceID: "demo-device-id"
        )
    }

    private func makeMenuViewController() -> (NativeDemoMenuViewController, UIWindow) {
        let presenter = makePresenter()
        let controller = NativeDemoMenuViewController(presenter: presenter)
        presenter.attach(view: controller)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        let animationsWereEnabled = UIView.areAnimationsEnabled
        UIView.setAnimationsEnabled(false)
        addTeardownBlock { UIView.setAnimationsEnabled(animationsWereEnabled) }
        controller.loadViewIfNeeded()
        return (controller, window)
    }

    private func makeStateStore() -> NativeDemoStateStore {
        let suiteName = "NativeDemoMenuTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        addTeardownBlock { defaults.removePersistentDomain(forName: suiteName) }
        return NativeDemoStateStore(defaults: defaults)
    }
}

private final class NativeDemoMenuViewSpy: NativeDemoMenuView {
    private(set) var renderedSections: [[NativeDemoMenuSection]] = []
    private(set) var renderedFooters: [NativeDemoMenuFooter] = []
    private(set) var presentedActions: [NativeDemoMenuAction] = []
    var onPresent: ((NativeDemoMenuAction) -> Void)?

    func renderDemoMenu(sections: [NativeDemoMenuSection], footer: NativeDemoMenuFooter) {
        renderedSections.append(sections)
        renderedFooters.append(footer)
    }

    func presentDemoMenu(action: NativeDemoMenuAction) {
        presentedActions.append(action)
        onPresent?(action)
    }
}

private extension UIView {
    var recursiveLabelTexts: [String] {
        let own = (self as? UILabel)?.text.map { [$0] } ?? []
        return own + subviews.flatMap(\.recursiveLabelTexts)
    }

    func findSubview(withAccessibilityIdentifier identifier: String) -> UIView? {
        if accessibilityIdentifier == identifier { return self }
        return subviews.lazy.compactMap { $0.findSubview(withAccessibilityIdentifier: identifier) }.first
    }
}

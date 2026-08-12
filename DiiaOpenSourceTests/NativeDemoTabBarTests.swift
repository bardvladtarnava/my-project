import XCTest
import UIKit
import DiiaDocumentsCommonTypes
@testable import DiiaOpenSource

final class NativeDemoTabBarTests: XCTestCase {
    func testTabRootUsesFixedLightFourItemAppearance() {
        let provider = TabModuleProviderSpy()
        let controller = NativeDemoTabBarController(moduleProvider: provider)
        controller.loadViewIfNeeded()

        XCTAssertEqual(controller.itemTitles, ["Стрічка", "Документи", "Сервіси", "Меню"])
        XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
        XCTAssertEqual(controller.tabBarHeight, NativeDemoVisualStyle.tabBarHeight)
        XCTAssertEqual(controller.tabBarBackgroundColor, .black)
        XCTAssertTrue(controller.selectedController === provider.feedController)
        XCTAssertEqual(provider.createdModules, ["feed", "documents", "services", "menu"])
    }

    func testTabRootRoutesActionsAndRetainsModuleInstancesWithProperContainment() {
        let provider = TabModuleProviderSpy()
        let controller = NativeDemoTabBarController(moduleProvider: provider)
        let window = host(controller)
        defer { window.isHidden = true }

        assertSelection(controller, is: provider.feedController)
        controller.processAction(action: .documents(type: nil))
        XCTAssertTrue(controller.selectedController === provider.documentsController)
        assertSelection(controller, is: provider.documentsController)
        controller.processAction(action: .documents(type: .driverLicense))
        XCTAssertEqual(provider.documentsController.receivedActions, [.driverLicense.rawValue])
        controller.processAction(action: .publicService)
        assertSelection(controller, is: provider.servicesController)
        controller.processAction(action: .settings)
        assertSelection(controller, is: provider.menuController)
        controller.processAction(action: .feed)
        assertSelection(controller, is: provider.feedController)

        XCTAssertEqual(provider.createdModules, ["feed", "documents", "services", "menu"])
    }

    func testMainTabModuleUsesNativeDemoRootByDefaultAndLegacyRootWhenDisabled() {
        XCTAssertTrue(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource"]))
        XCTAssertTrue(MainTabBarModule().viewController() is NativeDemoTabBarController)
        XCTAssertFalse(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource", "-UseLegacyIOSFlow"]))
        XCTAssertTrue(MainTabBarModule(isNativeDemoEnabled: true).viewController() is NativeDemoTabBarController)
        let legacyRoot = MainTabBarModule(isNativeDemoEnabled: false).viewController()
        XCTAssertTrue(legacyRoot is MainTabBarViewController)
        XCTAssertNotNil((legacyRoot as? MainTabBarViewController)?.presenter)
    }

    private func assertSelection(
        _ controller: NativeDemoTabBarController,
        is expected: UIViewController,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        controller.view.layoutIfNeeded()
        XCTAssertTrue(controller.selectedController === expected, file: file, line: line)
        XCTAssertEqual(controller.children.count, 1, file: file, line: line)
        XCTAssertTrue(controller.children.first === expected, file: file, line: line)
        XCTAssertTrue(expected.view.isDescendant(of: controller.view), file: file, line: line)
        XCTAssertTrue(expected.parent === controller, file: file, line: line)
    }

    private func host(_ controller: UIViewController) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        window.layoutIfNeeded()
        return window
    }
}

private final class TabModuleProviderSpy: MainTabModuleProviding {
    let feedController = UIViewController()
    let documentsController = TabEmbeddableController()
    let servicesController = UIViewController()
    let menuController = UIViewController()
    private(set) var createdModules: [String] = []

    func feedModule() -> UIViewController {
        createdModules.append("feed")
        return feedController
    }

    func documentsModule(holder _: DocumentCollectionHolderProtocol) -> UIViewController {
        createdModules.append("documents")
        return documentsController
    }

    func servicesModule() -> UIViewController {
        createdModules.append("services")
        return servicesController
    }

    func menuModule() -> UIViewController {
        createdModules.append("menu")
        return menuController
    }
}

private final class TabEmbeddableController: UIViewController, MainEmbeddable {
    private(set) var receivedActions: [String] = []

    func onSameSelected() {}

    func processAction(action: String) {
        receivedActions.append(action)
    }
}

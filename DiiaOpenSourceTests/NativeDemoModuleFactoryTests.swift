import XCTest
import UIKit
import DiiaDocumentsCommonTypes
#if canImport(WebKit)
import WebKit
#endif
@testable import DiiaOpenSource

final class NativeDemoModuleFactoryTests: XCTestCase {
    func testDemoRootAndFactoryTabsContainNoWebParityRuntime() throws {
        let suiteName = "NativeDemoModuleFactoryTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let factory = NativeDemoModuleFactory(
            repository: NativeDemoRepository(),
            stateStore: NativeDemoStateStore(defaults: defaults)
        )

        let controllers = [
            factory.feedModule(),
            factory.documentsModule(holder: DemoDocumentsHolder()),
            factory.servicesModule(),
            factory.menuModule()
        ]

        XCTAssertEqual(controllers.count, 4)
        XCTAssertEqual(controllers.map(\.title), [nil, "Documents", "Services", "Menu"])
        XCTAssertTrue(controllers[0] is NativeDemoFeedViewController)
        XCTAssertTrue(controllers[1] is NativeDemoDocumentsViewController)
        XCTAssertTrue(controllers[2] is NativeDemoServicesViewController)
        XCTAssertTrue(controllers[3] is NativeDemoMenuViewController)

        let demoRoot = MainTabBarModule().viewController()
        XCTAssertTrue(demoRoot is NativeDemoTabBarController)
        demoRoot.loadViewIfNeeded()
        let routingRoot = try XCTUnwrap(
            demoRoot as? MainTabRoutingProtocol,
            "The native demo root must expose MainTabRoutingProtocol."
        )

        controllers.forEach { controller in
            controller.loadViewIfNeeded()
            assertNativeHierarchy(controller)
        }

        let routedTabs: [(action: MainTabAction, name: String, matches: (UIViewController) -> Bool)] = [
            (.feed, "Feed", { $0 is NativeDemoFeedViewController }),
            (.documents(type: nil), "Documents", { $0 is NativeDemoDocumentsViewController }),
            (.publicService, "Services", { $0 is NativeDemoServicesViewController }),
            (.settings, "Menu", { $0 is NativeDemoMenuViewController })
        ]

        for tab in routedTabs {
            routingRoot.processAction(action: tab.action)
            demoRoot.loadViewIfNeeded()
            XCTAssertEqual(demoRoot.children.count, 1, "\(tab.name) must be the only selected tab child.")
            let selectedController = try XCTUnwrap(demoRoot.children.first, "\(tab.name) must be attached to the demo root.")
            selectedController.loadViewIfNeeded()
            XCTAssertTrue(tab.matches(selectedController), "Expected native \(tab.name) controller, got \(String(reflecting: type(of: selectedController))).")
            XCTAssertTrue(selectedController.view.isDescendant(of: demoRoot.view), "\(tab.name) must be presented in the demo root hierarchy.")
            assertNativeHierarchy(selectedController)
            assertNativeHierarchy(demoRoot)
        }

        XCTAssertNil(Bundle.main.url(
            forResource: "index",
            withExtension: "html",
            subdirectory: "AndroidParityWeb"
        ))
    }

    func testLegacyMenuModuleStillBuildsStoryboardControllerWithLegacyVersion() {
        let controller = MenuModule().viewController()

        XCTAssertTrue(controller is MenuViewController)
        XCTAssertFalse(controller is NativeDemoMenuViewController)
        XCTAssertEqual(controller.overrideUserInterfaceStyle, .unspecified)
        XCTAssertNil(controller.title)
    }

    func testOnlyExactLegacyOptOutBuildsTheOriginalIOSRoot() {
        let exactArguments = ["DiiaOpenSource", "-UseLegacyIOSFlow"]
        XCTAssertFalse(NativeDemoConfiguration.isEnabled(arguments: exactArguments))
        let legacyRoot = MainTabBarModule(
            isNativeDemoEnabled: NativeDemoConfiguration.isEnabled(arguments: exactArguments)
        ).viewController()
        XCTAssertTrue(legacyRoot is MainTabBarViewController)
        XCTAssertFalse(legacyRoot is NativeDemoTabBarController)

        let nearMatches = [
            ["DiiaOpenSource", "--UseLegacyIOSFlow"],
            ["DiiaOpenSource", "-UseLegacyIOSFlow=true"],
            ["DiiaOpenSource", "-uselegacyiosflow"]
        ]
        nearMatches.forEach { arguments in
            XCTAssertTrue(
                NativeDemoConfiguration.isEnabled(arguments: arguments),
                "Only the exact -UseLegacyIOSFlow argument may leave the native demo."
            )
            XCTAssertTrue(MainTabBarModule(
                isNativeDemoEnabled: NativeDemoConfiguration.isEnabled(arguments: arguments)
            ).viewController() is NativeDemoTabBarController)
        }
    }
}

private final class DemoDocumentsHolder: DocumentCollectionHolderProtocol {
    func updateBackgroundImage(image: UIImage?) {}
}

private func assertNativeHierarchy(_ controller: UIViewController, file: StaticString = #filePath, line: UInt = #line) {
    controller.loadViewIfNeeded()
    XCTAssertFalse(
        String(reflecting: type(of: controller)).contains("AndroidParity"),
        "Unexpected Android parity controller: \(String(reflecting: type(of: controller)))",
        file: file,
        line: line
    )
    XCTAssertFalse(containsWebView(in: controller.view), file: file, line: line)
    controller.children.forEach { assertNativeHierarchy($0, file: file, line: line) }
}

private func containsWebView(in view: UIView) -> Bool {
#if canImport(WebKit)
    if view is WKWebView {
        return true
    }
#else
    if String(reflecting: type(of: view)).contains("WKWebView") {
        return true
    }
#endif
    return view.subviews.contains(where: containsWebView)
}

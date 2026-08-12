import Foundation
import UIKit
import DiiaMVPModule

enum NativeDemoMenuRoute: String, CaseIterable {
    case notifications
    case diiaSign = "diia-sign"
    case signingHistory = "signing-history"
    case settings
    case update
    case devices
    case secretMode = "secret-mode"
    case support
    case copyDeviceID = "copy-device-id"
    case faq
    case logout
}

struct NativeDemoMenuStub: Equatable {
    let title: String
    let message: String?
}

struct NativeDemoMenuMessage: Equatable {
    let title: String
    let message: String
}

struct NativeDemoMenuUpdateConfirmation: Equatable {
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String
    let url: URL
}

struct NativeDemoMenuLogoutAlert: Equatable {
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String
}

enum NativeDemoMenuAction: Equatable {
    case stub(NativeDemoMenuStub)
    case message(NativeDemoMenuMessage)
    case settings
    case updateConfirmation(NativeDemoMenuUpdateConfirmation)
    case reloadMenu
    case logoutConfirmation(NativeDemoMenuLogoutAlert)
}

protocol NativeDemoMenuView: AnyObject {
    func renderDemoMenu(sections: [NativeDemoMenuSection], footer: NativeDemoMenuFooter)
    func presentDemoMenu(action: NativeDemoMenuAction)
}

final class NativeDemoMenuPresenter: MenuAction {
    typealias URLOpener = (
        URL,
        [UIApplication.OpenExternalURLOptionsKey: Any],
        @escaping (Bool) -> Void
    ) -> Void

    private let repository: NativeDemoRepositoryProtocol
    private let stateStore: NativeDemoStateStoreProtocol
    private let deviceID: String
    private let pasteboardWriter: (String) -> Bool
    private let urlOpener: URLOpener
    private weak var view: NativeDemoMenuView?

    init(
        repository: NativeDemoRepositoryProtocol,
        stateStore: NativeDemoStateStoreProtocol,
        deviceID: String = AppConstants.App.mobileUID,
        pasteboardWriter: @escaping (String) -> Bool = NativeDemoMenuPresenter.copyToPasteboard,
        urlOpener: @escaping URLOpener = NativeDemoMenuPresenter.openURL
    ) {
        self.repository = repository
        self.stateStore = stateStore
        self.deviceID = deviceID
        self.pasteboardWriter = pasteboardWriter
        self.urlOpener = urlOpener
    }

    var sections: [NativeDemoMenuSection] {
        repository.menuSections.map { section in
            guard section.items.contains(where: { $0.route == NativeDemoMenuRoute.secretMode.rawValue }) else {
                return section
            }
            return NativeDemoMenuSection(
                id: section.id,
                items: section.items.map { item in
                    guard item.route == NativeDemoMenuRoute.secretMode.rawValue else { return item }
                    return NativeDemoMenuItem(
                        id: item.id,
                        title: stateStore.snapshot.isSecretModeEnabled
                            ? "Секретний режим: увімкнено"
                            : "Секретний режим: вимкнено",
                        route: item.route
                    )
                }
            )
        }
    }

    var footer: NativeDemoMenuFooter { repository.menuFooter }
    var settingsRows: [NativeDemoSettingsRow] { repository.settingsRows }
    var demoVersion: String { repository.demoVersion }

    let logoutAlert = NativeDemoMenuLogoutAlert(
        title: "Хочете вийти із застосунку?",
        message: "Для входу буде потрібна повторна авторизація",
        cancelTitle: "Залишитися",
        confirmTitle: "Вийти"
    )

    func attach(view: NativeDemoMenuView) {
        self.view = view
    }

    func configureView() {
        view?.renderDemoMenu(sections: sections, footer: footer)
    }

    // Demo logout deliberately has no authentication, routing, clearing, or process side effect.
    func logout() {}

    func showPersonalDataMessage() {
        view?.presentDemoMenu(action: .message(.init(
            title: footer.policy.title,
            message: "Політика доступна у демо-версії без переходу в мережу."
        )))
    }

    func select(routeString: String) {
        guard let route = NativeDemoMenuRoute(rawValue: routeString) else { return }
        let action = perform(route: route)
        view?.presentDemoMenu(action: action)
        if action == .reloadMenu {
            configureView()
        }
    }

    func perform(route: NativeDemoMenuRoute) -> NativeDemoMenuAction {
        switch route {
        case .notifications:
            return .stub(.init(title: "Повідомлення", message: nil))
        case .diiaSign:
            return .stub(.init(title: "Дія.Підпис", message: "Дія.Підпис недоступний у демо-версії."))
        case .signingHistory:
            return .message(.init(title: "Історія підписань", message: "Історія підписань недоступна у демо-версії."))
        case .settings:
            return .settings
        case .update:
            return .updateConfirmation(.init(
                title: "Оновити застосунок?",
                message: "Відкрити сторінку застосунку в App Store?",
                cancelTitle: "Скасувати",
                confirmTitle: "Відкрити",
                url: URL(string: "https://apps.apple.com/ua/app/id1489717872")!
            ))
        case .devices:
            return .stub(.init(title: "Підключені пристрої", message: "У демо-версії немає підключених пристроїв."))
        case .secretMode:
            stateStore.setSecretMode(!stateStore.snapshot.isSecretModeEnabled)
            return .reloadMenu
        case .support:
            return .stub(.init(title: "Служба підтримки", message: "Служба підтримки недоступна у демо-версії."))
        case .copyDeviceID:
            let didCopy = pasteboardWriter(deviceID)
            return .message(.init(
                title: "Номер пристрою",
                message: didCopy ? "Номер пристрою скопійовано." : "Не вдалося скопіювати номер пристрою."
            ))
        case .faq:
            return .stub(.init(title: "Питання та відповіді", message: nil))
        case .logout:
            return .logoutConfirmation(logoutAlert)
        }
    }

    func makeDocumentOrderController() -> NativeDemoDocumentOrderViewController {
        let orderedDocuments = NativeDemoDocumentsViewController.normalizedDocuments(
            repository.documents,
            requestedOrder: stateStore.snapshot.documentOrder
        )
        return NativeDemoDocumentOrderViewController(documents: orderedDocuments) { [stateStore] documents in
            stateStore.setDocumentOrder(documents.map(\.id))
        }
    }

    func confirmUpdate(_ confirmation: NativeDemoMenuUpdateConfirmation) {
        urlOpener(confirmation.url, [:]) { [weak self] didOpen in
            guard !didOpen else { return }
            DispatchQueue.main.async {
                self?.view?.presentDemoMenu(action: .message(.init(
                    title: "Не вдалося відкрити App Store",
                    message: "Спробуйте ще раз."
                )))
            }
        }
    }

    private static func copyToPasteboard(_ value: String) -> Bool {
        UIPasteboard.general.string = value
        return UIPasteboard.general.string == value
    }

    private static func openURL(
        _ url: URL,
        options: [UIApplication.OpenExternalURLOptionsKey: Any],
        completion: @escaping (Bool) -> Void
    ) {
        UIApplication.shared.open(url, options: options, completionHandler: completion)
    }
}

import UIKit
import DiiaMVPModule

final class NativeDemoMenuModule: BaseModule {
    private let repository: NativeDemoRepositoryProtocol
    private let stateStore: NativeDemoStateStoreProtocol

    init(repository: NativeDemoRepositoryProtocol, stateStore: NativeDemoStateStoreProtocol) {
        self.repository = repository
        self.stateStore = stateStore
    }

    func viewController() -> UIViewController {
        let presenter = NativeDemoMenuPresenter(repository: repository, stateStore: stateStore)
        let view = NativeDemoMenuViewController(presenter: presenter)
        presenter.attach(view: view)
        return view
    }
}

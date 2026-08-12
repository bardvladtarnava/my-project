import UIKit
import DiiaMVPModule

final class NativeDemoDocumentsModule: BaseModule {
    private let view: NativeDemoDocumentsViewController

    init(repository: NativeDemoRepositoryProtocol, stateStore: NativeDemoStateStoreProtocol) {
        view = NativeDemoDocumentsViewController(repository: repository, stateStore: stateStore)
    }

    func viewController() -> UIViewController {
        view
    }
}

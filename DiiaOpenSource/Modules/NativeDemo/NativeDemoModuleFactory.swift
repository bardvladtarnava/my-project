import UIKit
import DiiaDocumentsCommonTypes

protocol MainTabModuleProviding {
    func feedModule() -> UIViewController
    func documentsModule(holder: DocumentCollectionHolderProtocol) -> UIViewController
    func servicesModule() -> UIViewController
    func menuModule() -> UIViewController
}

final class NativeDemoModuleFactory: MainTabModuleProviding {
    private let repository: NativeDemoRepositoryProtocol
    private let stateStore: NativeDemoStateStoreProtocol

    init(repository: NativeDemoRepositoryProtocol, stateStore: NativeDemoStateStoreProtocol) {
        self.repository = repository
        self.stateStore = stateStore
    }

    convenience init() {
        self.init(repository: NativeDemoRepository(), stateStore: NativeDemoStateStore())
    }

    func feedModule() -> UIViewController {
        NativeDemoFeedModule(feed: repository.feed).viewController()
    }

    func documentsModule(holder _: DocumentCollectionHolderProtocol) -> UIViewController {
        NativeDemoDocumentsModule(repository: repository, stateStore: stateStore).viewController()
    }

    func servicesModule() -> UIViewController {
        NativeDemoServicesModule(repository: repository).viewController()
    }

    func menuModule() -> UIViewController {
        NativeDemoMenuModule(repository: repository, stateStore: stateStore).viewController()
    }
}

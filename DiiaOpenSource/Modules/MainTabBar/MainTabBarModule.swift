import UIKit
import DiiaMVPModule
       
final class MainTabBarModule: BaseModule {
    private let view: UIViewController
    private var presenter: MainTabBarPresenter?
    
    init(isNativeDemoEnabled: Bool = NativeDemoConfiguration.isEnabled) {
        if isNativeDemoEnabled {
            let repository = NativeDemoRepository()
            let stateStore = NativeDemoStateStore()
            view = NativeDemoTabBarController(
                moduleProvider: NativeDemoModuleFactory(repository: repository, stateStore: stateStore)
            )
        } else {
            let legacyView = MainTabBarViewController.storyboardInstantiate()
            let legacyPresenter = MainTabBarPresenter(view: legacyView)
            legacyView.presenter = legacyPresenter
            view = legacyView
            presenter = legacyPresenter
        }
    }

    func viewController() -> UIViewController {
        view
    }
}

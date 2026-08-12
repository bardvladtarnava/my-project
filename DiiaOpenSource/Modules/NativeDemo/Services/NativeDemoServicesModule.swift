import UIKit

struct NativeDemoServicesModule {
    let repository: NativeDemoRepositoryProtocol

    func viewController() -> UIViewController {
        NativeDemoServicesViewController(repository: repository)
    }
}

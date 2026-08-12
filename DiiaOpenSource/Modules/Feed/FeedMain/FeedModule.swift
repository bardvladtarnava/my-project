
import UIKit
import DiiaMVPModule

final class FeedModule: BaseModule {
    private let view: FeedViewController
    private let presenter: FeedPresenter
    
    init(contentProvider: FeedContentProviding? = nil) {
        view = FeedViewController()
        presenter = FeedPresenter(view: view, contentProvider: contentProvider)
        view.presenter = presenter
    }

    func viewController() -> UIViewController {
        return view
    }
}

import UIKit

/// The demo-only Feed entry point. It deliberately does not depend on the legacy Feed module.
struct NativeDemoFeedModule {
    let feed: NativeDemoFeed

    func viewController() -> NativeDemoFeedViewController {
        NativeDemoFeedViewController(feed: feed)
    }
}

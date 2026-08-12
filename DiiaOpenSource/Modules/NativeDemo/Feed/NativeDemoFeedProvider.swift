import DiiaUIComponents

protocol FeedContentProviding {
    var initialModel: DSConstructorModel { get }
    var allowsNetworkRefresh: Bool { get }
}

struct NativeDemoFeedContentProvider: FeedContentProviding {
    let initialModel: DSConstructorModel
    let allowsNetworkRefresh = false

    init(feed: NativeDemoFeed) {
        initialModel = NativeDemoFeedConstructor.buildModel(feed: feed)
    }
}

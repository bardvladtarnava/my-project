import UIKit

enum NativeDemoFeedSection: CaseIterable {
    case greeting
    case invincibility
    case quickActions
    case droneBanner
    case newsHeading
    case notifications
}

final class NativeDemoFeedViewController: UIViewController {
    private let feed: NativeDemoFeed
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stack = UIStackView()
    private var sectionViews: [NativeDemoFeedSection: UIView] = [:]
    private var sectionItemIDs: [NativeDemoFeedSection: String] = [:]
    private var actionsByID: [String: String] = [:]

    private(set) var routedActionIDs: [String] = []
    private(set) var resolvedImageURLs: [URL?] = []

    init(feed: NativeDemoFeed) {
        self.feed = feed
        super.init(nibName: nil, bundle: nil)
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureBackground()
        configureScrollView()
        configureContent()
    }

    func frame(of section: NativeDemoFeedSection) -> CGRect {
        guard let sectionView = sectionViews[section] else { return .zero }
        return sectionView.convert(sectionView.bounds, to: view)
    }

    func itemID(for section: NativeDemoFeedSection) -> String? {
        sectionItemIDs[section]
    }

    /// Returns false for fixture items without an action. The demo intentionally has no routing work for them.
    @discardableResult
    func performAction(for id: String) -> Bool {
        guard let action = actionsByID[id] else { return false }
        routedActionIDs.append(action)
        return true
    }

    private func configureBackground() {
        let background = NativeDemoGradientView()
        background.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(background)
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            background.topAnchor.constraint(equalTo: view.topAnchor),
            background.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = .clear
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.accessibilityIdentifier = "nativeDemo.feed.scroll"
        contentView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    private func configureContent() {
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])

        let greeting = NativeDemoFeedGreetingView(text: feed.greeting)
        greeting.heightAnchor.constraint(equalToConstant: 30).isActive = true
        add(greeting, as: .greeting)

        let invincibility = NativeDemoFeedInvincibilityCardView(item: feed.invincibilityCard) { [weak self] in
            self?.performAction(for: self?.feed.invincibilityCard.id ?? "")
        }
        invincibility.heightAnchor.constraint(equalToConstant: 158).isActive = true
        add(invincibility, as: .invincibility)
        sectionItemIDs[.invincibility] = feed.invincibilityCard.id
        record(item: feed.invincibilityCard)

        let quickActions = NativeDemoFeedQuickActionsView(items: feed.quickActions) { [weak self] id in
            self?.performAction(for: id)
        }
        quickActions.heightAnchor.constraint(equalToConstant: 100).isActive = true
        add(quickActions, as: .quickActions)
        feed.quickActions.forEach { record(item: $0) }

        let bannerURL = NativeDemoFeedImageResolver.url(named: feed.droneLineBanner.imageName)
        let droneBanner = NativeDemoFeedDroneBannerView(item: feed.droneLineBanner, imageURL: bannerURL) { [weak self] in
            self?.performAction(for: self?.feed.droneLineBanner.id ?? "")
        }
        droneBanner.heightAnchor.constraint(equalToConstant: 204).isActive = true
        add(droneBanner, as: .droneBanner)
        record(item: feed.droneLineBanner)
        resolvedImageURLs.append(bannerURL)

        let newsHeading = NativeDemoFeedHeadingView(text: "Що нового?")
        newsHeading.heightAnchor.constraint(equalToConstant: 28).isActive = true
        add(newsHeading, as: .newsHeading)

        let newsURLs = feed.news.map { NativeDemoFeedImageResolver.url(named: $0.imageName) }
        let news = NativeDemoFeedNewsCarouselView(items: feed.news, imageURLs: newsURLs) { [weak self] id in
            self?.performAction(for: id)
        }
        news.heightAnchor.constraint(equalToConstant: 212).isActive = true
        stack.addArrangedSubview(news)
        feed.news.forEach { record(item: $0) }
        resolvedImageURLs.append(contentsOf: newsURLs)

        let servicesHeading = NativeDemoFeedHeadingView(text: "Популярні послуги")
        servicesHeading.heightAnchor.constraint(equalToConstant: 28).isActive = true
        stack.addArrangedSubview(servicesHeading)

        let services = NativeDemoFeedServicesView(items: feed.popularServices) { [weak self] id in
            self?.performAction(for: id)
        }
        services.heightAnchor.constraint(equalToConstant: 174).isActive = true
        stack.addArrangedSubview(services)
        feed.popularServices.forEach { record(item: $0) }

        let notificationsHeading = NativeDemoFeedHeadingView(text: "Нові повідомлення")
        notificationsHeading.heightAnchor.constraint(equalToConstant: 28).isActive = true
        add(notificationsHeading, as: .notifications)

        let notifications = NativeDemoFeedNotificationsView(items: feed.notifications) { [weak self] id in
            self?.performAction(for: id)
        }
        notifications.heightAnchor.constraint(equalToConstant: 176).isActive = true
        stack.addArrangedSubview(notifications)
        feed.notifications.forEach { record(item: $0) }
    }

    private func add(_ view: UIView, as section: NativeDemoFeedSection) {
        sectionViews[section] = view
        stack.addArrangedSubview(view)
    }

    private func record(item: NativeDemoFeedItem) {
        if let action = item.action {
            actionsByID[item.id] = action
        }
    }
}

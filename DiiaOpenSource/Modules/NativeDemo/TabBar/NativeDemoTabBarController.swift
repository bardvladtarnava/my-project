import UIKit
import DiiaDocumentsCommonTypes

final class NativeDemoTabBarController: UIViewController, MainTabRoutingProtocol {
    private enum Tab: Int, CaseIterable {
        case feed
        case documents
        case services
        case menu

        var title: String {
            switch self {
            case .feed: return "Стрічка"
            case .documents: return "Документи"
            case .services: return "Сервіси"
            case .menu: return "Меню"
            }
        }

        var inactiveImage: UIImage? {
            switch self {
            case .feed: return R.image.menuFeedInactive.image
            case .documents: return R.image.menuDocumentsInactive.image
            case .services: return R.image.menuServicesInactive.image
            case .menu: return R.image.menuSettingsInactive.image
            }
        }

        var activeImage: UIImage? {
            switch self {
            case .feed: return R.image.menuFeedActive.image
            case .documents: return R.image.menuDocumentsActive.image
            case .services: return R.image.menuServicesActive.image
            case .menu: return R.image.menuSettingsActive.image
            }
        }

        init?(action: MainTabAction) {
            switch action {
            case .feed: self = .feed
            case .documents: self = .documents
            case .publicService: self = .services
            case .settings: self = .menu
            }
        }
    }

    private let modules: [UIViewController]
    private let contentView = UIView()
    private let barView = UIView()
    private var tabItemViews: [NativeDemoTabBarItemView] = []
    private var selectedTab: Tab = .feed
    private var attachedController: UIViewController?

    var itemTitles: [String] { Tab.allCases.map(\.title) }
    var selectedController: UIViewController { modules[selectedTab.rawValue] }
    var tabBarHeight: CGFloat { NativeDemoVisualStyle.tabBarHeight }
    var tabBarBackgroundColor: UIColor? { barView.backgroundColor }

    init(moduleProvider: MainTabModuleProviding = NativeDemoModuleFactory()) {
        modules = [
            moduleProvider.feedModule(),
            moduleProvider.documentsModule(holder: NativeDemoDocumentsHolder()),
            moduleProvider.servicesModule(),
            moduleProvider.menuModule()
        ]
        super.init(nibName: nil, bundle: nil)
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        select(tab: selectedTab)
    }

    func processAction(action: MainTabAction) {
        guard let tab = Tab(action: action) else { return }
        select(tab: tab)

        if case let .documents(type) = action,
           let childAction = type?.rawValue,
           let embeddable = selectedController as? MainEmbeddable {
             embeddable.processAction(action: childAction)
        }
    }

    private func configureView() {
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        contentView.translatesAutoresizingMaskIntoConstraints = false
        barView.translatesAutoresizingMaskIntoConstraints = false
        barView.backgroundColor = .black
        barView.accessibilityIdentifier = "nativeDemo.tabBar"

        view.addSubview(contentView)
        view.addSubview(barView)

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: view.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: barView.topAnchor),
            barView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            barView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            barView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            barView.heightAnchor.constraint(equalToConstant: NativeDemoVisualStyle.tabBarHeight)
        ])

        let items = UIStackView()
        items.axis = .horizontal
        items.distribution = .fillEqually
        items.translatesAutoresizingMaskIntoConstraints = false
        barView.addSubview(items)
        NSLayoutConstraint.activate([
            items.leadingAnchor.constraint(equalTo: barView.leadingAnchor),
            items.trailingAnchor.constraint(equalTo: barView.trailingAnchor),
            items.topAnchor.constraint(equalTo: barView.topAnchor),
            items.bottomAnchor.constraint(equalTo: barView.bottomAnchor)
        ])

        tabItemViews = Tab.allCases.map { tab in
            let item = NativeDemoTabBarItemView(
                title: tab.title,
                inactiveImage: tab.inactiveImage,
                activeImage: tab.activeImage
            )
            item.tag = tab.rawValue
            item.accessibilityIdentifier = "nativeDemo.tab.\(tab.rawValue)"
            item.addTarget(self, action: #selector(tabItemTapped(_:)), for: .touchUpInside)
            items.addArrangedSubview(item)
            return item
        }
    }

    @objc private func tabItemTapped(_ sender: NativeDemoTabBarItemView) {
        guard let tab = Tab(rawValue: sender.tag) else { return }
        select(tab: tab)
    }

    private func select(tab: Tab) {
        selectedTab = tab
        tabItemViews.enumerated().forEach { index, item in
            item.setSelected(index == tab.rawValue)
        }

        guard isViewLoaded else { return }
        let controller = selectedController
        guard attachedController !== controller else { return }

        if let attachedController {
            attachedController.willMove(toParent: nil)
            attachedController.view.removeFromSuperview()
            attachedController.removeFromParent()
        }

        addChild(controller)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        controller.didMove(toParent: self)
        attachedController = controller
    }
}

private final class NativeDemoDocumentsHolder: NSObject, DocumentCollectionHolderProtocol {
    func updateBackgroundImage(image _: UIImage?) {}
}

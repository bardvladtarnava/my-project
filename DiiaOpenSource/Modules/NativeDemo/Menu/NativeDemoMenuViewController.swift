import UIKit

final class NativeDemoMenuViewController: UIViewController {
    private let presenter: NativeDemoMenuPresenter
    private let gradientView = NativeDemoGradientView()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let contentStack = UIStackView()
    private let sectionsStack = UIStackView()
    private let titleLabel = UILabel()
    private let versionLabel = UILabel()
    private let logoutButton = UIButton(type: .system)
    private let policyButton = UIButton(type: .system)
    private var sectionViews: [NativeDemoMenuSectionView] = []
    private var logoutRoute = NativeDemoMenuRoute.logout.rawValue

    private(set) var displayedVersion: String
    private(set) var displayedSectionIDs: [String] = []
    private(set) var displayedRowIDs: [String] = []

    init(presenter: NativeDemoMenuPresenter) {
        self.presenter = presenter
        displayedVersion = presenter.demoVersion
        super.init(nibName: nil, bundle: nil)
        title = "Menu"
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
        presenter.configureView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presenter.configureView()
    }

    @discardableResult
    func selectRow(withID id: String) -> Bool {
        guard let sectionView = sectionViews.first(where: { $0.rowIDs.contains(id) }) else { return false }
        return sectionView.selectRow(withID: id)
    }

    private func configureBackground() {
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gradientView)
        NSLayoutConstraint.activate([
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = .clear
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.accessibilityIdentifier = "nativeDemo.menu.scroll"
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
        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            contentStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28)
        ])

        let header = UIStackView()
        header.axis = .vertical
        header.spacing = 2

        titleLabel.text = "Меню"
        titleLabel.textColor = .black
        titleLabel.font = nativeDemoFont("e-UkraineHead-Regular", size: 32, fallback: .regular)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.accessibilityTraits = .header
        titleLabel.accessibilityIdentifier = "nativeDemo.menu.title"

        versionLabel.textColor = UIColor.black.withAlphaComponent(0.58)
        versionLabel.font = nativeDemoFont("e-Ukraine-Regular", size: 15, fallback: .regular)
        versionLabel.adjustsFontForContentSizeCategory = true
        versionLabel.accessibilityIdentifier = "nativeDemo.menu.version"

        header.addArrangedSubview(titleLabel)
        header.addArrangedSubview(versionLabel)
        contentStack.addArrangedSubview(header)

        sectionsStack.axis = .vertical
        sectionsStack.spacing = 12
        contentStack.addArrangedSubview(sectionsStack)

        configureFooterButtons()
        contentStack.addArrangedSubview(logoutButton)
        logoutButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
        contentStack.addArrangedSubview(policyButton)
    }

    private func configureFooterButtons() {
        logoutButton.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        logoutButton.layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        logoutButton.setTitleColor(.black, for: .normal)
        logoutButton.titleLabel?.font = nativeDemoFont("e-Ukraine-Medium", size: 16, fallback: .semibold)
        logoutButton.titleLabel?.adjustsFontForContentSizeCategory = true
        logoutButton.accessibilityIdentifier = "nativeDemo.menu.logout"
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)

        policyButton.setTitleColor(.black, for: .normal)
        policyButton.titleLabel?.font = nativeDemoFont("e-Ukraine-Regular", size: 12, fallback: .regular)
        policyButton.titleLabel?.adjustsFontForContentSizeCategory = true
        policyButton.titleLabel?.numberOfLines = 0
        policyButton.titleLabel?.textAlignment = .center
        policyButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12)
        policyButton.accessibilityIdentifier = "nativeDemo.menu.policy"
        policyButton.addTarget(self, action: #selector(policyTapped), for: .touchUpInside)
    }

    @objc private func logoutTapped() {
        presenter.select(routeString: logoutRoute)
    }

    @objc private func policyTapped() {
        presenter.showPersonalDataMessage()
    }

    private func makeNavigationController(root: UIViewController) -> UINavigationController {
        let navigationController = UINavigationController(rootViewController: root)
        navigationController.overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        navigationController.modalPresentationStyle = .fullScreen
        return navigationController
    }

    private func presentMessage(_ message: NativeDemoMenuMessage) {
        let alert = UIAlertController(title: message.title, message: message.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Гаразд", style: .default))
        present(alert, animated: true)
    }

    private func presentUpdateConfirmation(_ confirmation: NativeDemoMenuUpdateConfirmation) {
        let alert = UIAlertController(title: confirmation.title, message: confirmation.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: confirmation.cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmation.confirmTitle, style: .default) { [weak self] _ in
            self?.presenter.confirmUpdate(confirmation)
        })
        present(alert, animated: true)
    }

    private func presentLogoutConfirmation(_ confirmation: NativeDemoMenuLogoutAlert) {
        let alert = UIAlertController(title: confirmation.title, message: confirmation.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: confirmation.cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmation.confirmTitle, style: .destructive) { [weak self] _ in
            self?.presenter.logout()
        })
        present(alert, animated: true)
    }
}

extension NativeDemoMenuViewController: NativeDemoMenuView {
    func renderDemoMenu(sections: [NativeDemoMenuSection], footer: NativeDemoMenuFooter) {
        sectionViews.forEach { sectionView in
            sectionsStack.removeArrangedSubview(sectionView)
            sectionView.removeFromSuperview()
        }

        displayedVersion = presenter.demoVersion
        displayedSectionIDs = sections.map(\.id)
        displayedRowIDs = sections.flatMap { $0.items.map(\.id) }
        versionLabel.text = "Версія Дії: \(displayedVersion)"

        sectionViews = sections.map { section in
            NativeDemoMenuSectionView(section: section) { [weak self] route in
                self?.presenter.select(routeString: route)
            }
        }
        sectionViews.forEach(sectionsStack.addArrangedSubview)

        logoutRoute = footer.logout.route
        logoutButton.setTitle(footer.logout.title, for: .normal)
        logoutButton.accessibilityLabel = footer.logout.title
        let policyTitle = NSAttributedString(
            string: footer.policy.title,
            attributes: [
                .font: nativeDemoFont("e-Ukraine-Regular", size: 12, fallback: .regular),
                .foregroundColor: UIColor.black,
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ]
        )
        policyButton.setAttributedTitle(policyTitle, for: .normal)
        policyButton.accessibilityLabel = footer.policy.title
    }

    func presentDemoMenu(action: NativeDemoMenuAction) {
        switch action {
        case .stub(let descriptor):
            present(makeNavigationController(root: NativeDemoStubViewController(descriptor: descriptor)), animated: true)
        case .message(let message):
            presentMessage(message)
        case .settings:
            present(makeNavigationController(root: NativeDemoSettingsViewController(presenter: presenter)), animated: true)
        case .updateConfirmation(let confirmation):
            presentUpdateConfirmation(confirmation)
        case .reloadMenu:
            break
        case .logoutConfirmation(let confirmation):
            presentLogoutConfirmation(confirmation)
        }
    }
}

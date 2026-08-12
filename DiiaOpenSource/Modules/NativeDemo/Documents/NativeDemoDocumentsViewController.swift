import UIKit

final class NativeDemoDocumentsViewController: UIViewController {
    private enum Page {
        case document(NativeDemoDocument)
        case management
    }

    private let repository: NativeDemoRepositoryProtocol
    private let stateStore: NativeDemoStateStoreProtocol
    private let qrService: NativeDemoQRService
    private let gradientView = NativeDemoGradientView()
    lazy var secretModeController = NativeDemoSecretModeController(stateStore: stateStore)
    private lazy var collectionView: UICollectionView = {
        UICollectionView(
            frame: .zero,
            collectionViewLayout: Self.makeLayout { [weak self] page in
                self?.updateVisiblePage(to: page)
            }
        )
    }()
    private let pageControl = UIPageControl()
    private var pageControlTopConstraint: NSLayoutConstraint?
    private var pageControlHeightConstraint: NSLayoutConstraint?
    private var pages: [Page] = []

    private(set) var documentPages: [NativeDemoDocument] = []
    private(set) var currentPage = 0
    var pageCount: Int { pages.count }
    var hasManagementPage: Bool { pages.contains { if case .management = $0 { return true }; return false } }

    init(
        repository: NativeDemoRepositoryProtocol,
        stateStore: NativeDemoStateStoreProtocol,
        qrService: NativeDemoQRService = NativeDemoQRService()
    ) {
        self.repository = repository
        self.stateStore = stateStore
        self.qrService = qrService
        super.init(nibName: nil, bundle: nil)
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        refreshPages()
        title = "Documents"
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        secretModeController.setPresenter(self)
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureCollectionView()
        configurePageControl()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let layout = visualLayout
        pageControlTopConstraint?.constant = layout.pageControlTop
        pageControlHeightConstraint?.constant = layout.pageControlHeight
    }

    func refreshPages() {
        documentPages = Self.normalizedDocuments(
            repository.documents,
            requestedOrder: stateStore.snapshot.documentOrder
        )
        pages = documentPages.map(Page.document) + [.management]
        updateVisiblePage(to: currentPage)
        if isViewLoaded {
            collectionView.reloadData()
        }
        secretModeController.refreshRegisteredFaces()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshPages()
        refreshSecretModeAppearance()
    }

    func refreshSecretModeAppearance() {
        secretModeController.refreshRegisteredFaces()
        collectionView.visibleCells.compactMap { ($0 as? NativeDemoDocumentCell)?.faceView }.forEach { $0.refreshSecretState() }
    }

    func updateVisiblePage(to page: Int) {
        currentPage = min(max(page, 0), max(pages.count - 1, 0))
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = currentPage
    }

    static func normalizedDocuments(
        _ documents: [NativeDemoDocument],
        requestedOrder: [String]
    ) -> [NativeDemoDocument] {
        let documentsByID = Dictionary(uniqueKeysWithValues: documents.map { ($0.id, $0) })
        var seen = Set<String>()
        let requested = requestedOrder.compactMap { id -> NativeDemoDocument? in
            guard seen.insert(id).inserted else { return nil }
            return documentsByID[id]
        }
        return requested + documents.filter { seen.insert($0.id).inserted }
    }

    private var visualLayout: NativeDemoDocumentVisualLayout {
        NativeDemoDocumentVisualLayout(canvasWidth: view.bounds.width)
    }

    private static func makeLayout(onVisiblePageChanged: @escaping (Int) -> Void) -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let layout = NativeDemoDocumentVisualLayout(
                canvasWidth: environment.container.effectiveContentSize.width
            )
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .fractionalHeight(1)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .absolute(layout.cardSize.width),
                heightDimension: .absolute(layout.cardSize.height)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.orthogonalScrollingBehavior = .groupPagingCentered
            section.interGroupSpacing = layout.carouselInterCardSpacing
            section.contentInsets = NSDirectionalEdgeInsets(
                top: layout.carouselTopInset,
                leading: layout.carouselHorizontalMargin,
                bottom: 0,
                trailing: layout.carouselHorizontalMargin
            )
            section.visibleItemsInvalidationHandler = { visibleItems, offset, environment in
                let centerX = offset.x + environment.container.effectiveContentSize.width / 2
                guard let closest = visibleItems.min(by: {
                    abs($0.frame.midX - centerX) < abs($1.frame.midX - centerX)
                }) else { return }
                onVisiblePageChanged(closest.indexPath.item)
            }
            return section
        }
    }

    private func configureGradient() {
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gradientView)
        NSLayoutConstraint.activate([
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureCollectionView() {
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.accessibilityIdentifier = "nativeDemo.documents.collection"
        collectionView.register(NativeDemoDocumentCell.self, forCellWithReuseIdentifier: NativeDemoDocumentCell.reuseIdentifier)
        collectionView.register(NativeDemoDocumentManagementCell.self, forCellWithReuseIdentifier: NativeDemoDocumentManagementCell.reuseIdentifier)
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configurePageControl() {
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        updateVisiblePage(to: currentPage)
        pageControl.currentPageIndicatorTintColor = .black
        pageControl.pageIndicatorTintColor = UIColor.white.withAlphaComponent(0.65)
        pageControl.isUserInteractionEnabled = false
        view.addSubview(pageControl)
        let topConstraint = pageControl.topAnchor.constraint(equalTo: view.topAnchor, constant: visualLayout.pageControlTop)
        let heightConstraint = pageControl.heightAnchor.constraint(equalToConstant: visualLayout.pageControlHeight)
        pageControlTopConstraint = topConstraint
        pageControlHeightConstraint = heightConstraint
        NSLayoutConstraint.activate([
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            topConstraint,
            heightConstraint
        ])
    }

    private func showEmptyAddSheet() {
        let emptySheet = UIViewController()
        emptySheet.overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        emptySheet.view.backgroundColor = NativeDemoVisualStyle.paleCard
        emptySheet.modalPresentationStyle = .pageSheet
        present(emptySheet, animated: true)
    }

    private func showDocumentOrder() {
        let navigationController = UINavigationController(rootViewController: makeDocumentOrderController())
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: true)
    }

    private func showEmptyDocumentActions(for document: NativeDemoDocument) {
        let controller = NativeDemoDocumentActionsViewController(documentTitle: document.title)
        controller.modalPresentationStyle = .pageSheet
        present(controller, animated: true)
    }

    func makeDocumentOrderController() -> NativeDemoDocumentOrderViewController {
        NativeDemoDocumentOrderViewController(documents: documentPages) { [weak self] documents in
            guard let self else { return }
            self.stateStore.setDocumentOrder(documents.map(\.id))
            self.refreshPages()
        }
    }
}

extension NativeDemoDocumentsViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_: UICollectionView, numberOfItemsInSection _: Int) -> Int {
        pages.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch pages[indexPath.item] {
        case .document(let document):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: NativeDemoDocumentCell.reuseIdentifier,
                for: indexPath
            ) as! NativeDemoDocumentCell
            cell.apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: collectionView.bounds.width))
            cell.configure(
                document: document,
                qrService: qrService,
                stateStore: stateStore,
                secretController: secretModeController,
                onStackAction: {},
                onDocumentMenuAction: { [weak self] in self?.showEmptyDocumentActions(for: document) }
            )
            return cell
        case .management:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: NativeDemoDocumentManagementCell.reuseIdentifier,
                for: indexPath
            ) as! NativeDemoDocumentManagementCell
            cell.apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: collectionView.bounds.width))
            cell.onAdd = { [weak self] in self?.showEmptyAddSheet() }
            cell.onReorder = { [weak self] in self?.showDocumentOrder() }
            return cell
        }
    }
}

final class NativeDemoDocumentActionsViewController: UIViewController {
    private let documentTitle: String

    init(documentTitle: String) {
        self.documentTitle = documentTitle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        view.backgroundColor = NativeDemoVisualStyle.paleCard
        let layout = NativeDemoDocumentVisualLayout(canvasWidth: view.bounds.width)
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = documentTitle.replacingOccurrences(of: "\n", with: " ")
        titleLabel.font = nativeDemoFont(
            "e-UkraineHead-Regular",
            size: layout.actionSheetTitleFontSize,
            fallback: .semibold
        )
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.accessibilityIdentifier = "nativeDemo.document.actions.empty"
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: layout.actionSheetHorizontalInset),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -layout.actionSheetHorizontalInset),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: layout.actionSheetTopInset)
        ])
    }
}

import UIKit

final class NativeDemoDocumentOrderViewController: UIViewController {
    private let onSave: ([NativeDemoDocument]) -> Void
    private let gradientView = NativeDemoGradientView()
    private var savedDocumentIDs: [String]
    private var isObservingApplicationLifecycle = false
    private var isPerformingInteractiveMovement = false
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let visualLayout = NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width)
        layout.minimumLineSpacing = visualLayout.orderRowSpacing
        layout.sectionInset = UIEdgeInsets(
            top: visualLayout.orderTopInset,
            left: visualLayout.orderHorizontalInset,
            bottom: visualLayout.orderBottomInset,
            right: visualLayout.orderHorizontalInset
        )
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }()
    private lazy var reorderGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleReorderGesture(_:)))

    private(set) var documents: [NativeDemoDocument]

    init(documents: [NativeDemoDocument], onSave: @escaping ([NativeDemoDocument]) -> Void) {
        self.documents = documents
        savedDocumentIDs = documents.map(\.id)
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        title = "Змінити порядок"
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureNavigationAppearance()
        let closeButton = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(close)
        )
        closeButton.accessibilityLabel = "Закрити"
        navigationItem.leftBarButtonItem = closeButton
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.dragInteractionEnabled = false
        collectionView.register(
            NativeDemoDocumentOrderCell.self,
            forCellWithReuseIdentifier: NativeDemoDocumentOrderCell.reuseIdentifier
        )
        collectionView.addGestureRecognizer(reorderGesture)
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let flowLayout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }
        let layout = visualLayout
        flowLayout.minimumLineSpacing = layout.orderRowSpacing
        flowLayout.sectionInset = UIEdgeInsets(
            top: layout.orderTopInset,
            left: layout.orderHorizontalInset,
            bottom: layout.orderBottomInset,
            right: layout.orderHorizontalInset
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard !isObservingApplicationLifecycle else { return }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
        isObservingApplicationLifecycle = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        saveCurrentOrderIfNeeded()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isObservingApplicationLifecycle {
            NotificationCenter.default.removeObserver(self, name: UIApplication.willResignActiveNotification, object: nil)
            isObservingApplicationLifecycle = false
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private var visualLayout: NativeDemoDocumentVisualLayout {
        NativeDemoDocumentVisualLayout(canvasWidth: view.bounds.width)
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

    private func configureNavigationAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor.black]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
    }

    func moveDocument(from sourceIndex: Int, to destinationIndex: Int) {
        guard documents.indices.contains(sourceIndex), documents.indices.contains(destinationIndex), sourceIndex != destinationIndex else {
            return
        }
        let document = documents.remove(at: sourceIndex)
        documents.insert(document, at: destinationIndex)
    }

    @discardableResult
    func moveDocumentUp(at index: Int) -> Bool {
        guard index > 0, documents.indices.contains(index) else { return false }
        moveDocument(from: index, to: index - 1)
        refreshAfterAccessibilityMove(focusedIndex: index - 1)
        return true
    }

    @discardableResult
    func moveDocumentDown(at index: Int) -> Bool {
        guard documents.indices.contains(index), index < documents.count - 1 else { return false }
        moveDocument(from: index, to: index + 1)
        refreshAfterAccessibilityMove(focusedIndex: index + 1)
        return true
    }

    @objc func applicationWillResignActive() {
        saveCurrentOrderIfNeeded()
    }

    func saveCurrentOrderIfNeeded() {
        let currentIDs = documents.map(\.id)
        guard currentIDs != savedDocumentIDs else { return }
        savedDocumentIDs = currentIDs
        onSave(documents)
    }

    @objc private func close() {
        saveCurrentOrderIfNeeded()
        dismiss(animated: true)
    }

    @objc private func handleReorderGesture(_ gesture: UILongPressGestureRecognizer) {
        let location = gesture.location(in: collectionView)
        let indexPath = collectionView.indexPathForItem(at: location)
        let isGripHit: Bool
        if let indexPath,
           let cell = collectionView.cellForItem(at: indexPath) as? NativeDemoDocumentOrderCell {
            isGripHit = cell.isGripHit(at: collectionView.convert(location, to: cell))
        } else {
            isGripHit = false
        }
        processReorderGesture(
            state: gesture.state,
            location: location,
            indexPath: indexPath,
            isGripHit: isGripHit,
            beginInteractiveMovement: { [self] in self.collectionView.beginInteractiveMovementForItem(at: $0) },
            updateInteractiveMovement: { [self] in self.collectionView.updateInteractiveMovementTargetPosition($0) },
            endInteractiveMovement: { [self] in self.collectionView.endInteractiveMovement() },
            cancelInteractiveMovement: { [self] in self.collectionView.cancelInteractiveMovement() }
        )
    }

    func processReorderGesture(
        state: UIGestureRecognizer.State,
        location: CGPoint,
        indexPath: IndexPath?,
        isGripHit: Bool,
        beginInteractiveMovement: (IndexPath) -> Bool,
        updateInteractiveMovement: (CGPoint) -> Void,
        endInteractiveMovement: () -> Void,
        cancelInteractiveMovement: () -> Void
    ) {
        switch state {
        case .began:
            guard let indexPath, isGripHit else { return }
            isPerformingInteractiveMovement = beginInteractiveMovement(indexPath)
        case .changed:
            guard isPerformingInteractiveMovement else { return }
            updateInteractiveMovement(location)
        case .ended:
            guard isPerformingInteractiveMovement else { return }
            endInteractiveMovement()
            isPerformingInteractiveMovement = false
        default:
            guard isPerformingInteractiveMovement else { return }
            cancelInteractiveMovement()
            isPerformingInteractiveMovement = false
        }
    }

    private func refreshAfterAccessibilityMove(focusedIndex: Int) {
        guard isViewLoaded else { return }
        collectionView.reloadData()
        guard documents.indices.contains(focusedIndex) else { return }
        let focusedPath = IndexPath(item: focusedIndex, section: 0)
        collectionView.layoutIfNeeded()
        UIAccessibility.post(
            notification: .layoutChanged,
            argument: collectionView.cellForItem(at: focusedPath)
        )
    }
}

extension NativeDemoDocumentOrderViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_: UICollectionView, numberOfItemsInSection _: Int) -> Int {
        documents.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: NativeDemoDocumentOrderCell.reuseIdentifier,
            for: indexPath
        ) as! NativeDemoDocumentOrderCell
        cell.apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: collectionView.bounds.width))
        cell.configure(
            document: documents[indexPath.item],
            index: indexPath.item,
            count: documents.count,
            onMoveUp: { [weak self] index in _ = self?.moveDocumentUp(at: index) },
            onMoveDown: { [weak self] index in _ = self?.moveDocumentDown(at: index) }
        )
        return cell
    }

    func collectionView(_: UICollectionView, canMoveItemAt _: IndexPath) -> Bool {
        true
    }

    func collectionView(_: UICollectionView, layout _: UICollectionViewLayout, sizeForItemAt _: IndexPath) -> CGSize {
        let layout = visualLayout
        return CGSize(
            width: view.bounds.width - 2 * layout.orderHorizontalInset,
            height: layout.orderRowHeight
        )
    }

    func collectionView(_: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        moveDocument(from: sourceIndexPath.item, to: destinationIndexPath.item)
    }
}

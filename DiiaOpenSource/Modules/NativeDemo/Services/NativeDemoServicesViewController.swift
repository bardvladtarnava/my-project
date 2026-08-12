import UIKit

private enum NativeDemoMinimumHitArea {
    static let size = CGSize(width: 44, height: 44)

    static func bounds(for bounds: CGRect) -> CGRect {
        let width = max(bounds.width, size.width)
        let height = max(bounds.height, size.height)
        return CGRect(
            x: bounds.midX - width / 2,
            y: bounds.midY - height / 2,
            width: width,
            height: height
        )
    }
}

final class NativeDemoMinimumHitButton: UIButton {
    var minimumHitBounds: CGRect { NativeDemoMinimumHitArea.bounds(for: bounds) }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard !isHidden, isUserInteractionEnabled, alpha > 0.01 else { return false }
        return minimumHitBounds.contains(point)
    }

    override var accessibilityFrame: CGRect {
        get { UIAccessibility.convertToScreenCoordinates(minimumHitBounds, in: self) }
        set { super.accessibilityFrame = newValue }
    }
}

final class NativeDemoMinimumHitSearchTextField: UISearchTextField {
    var minimumHitBounds: CGRect { NativeDemoMinimumHitArea.bounds(for: bounds) }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard !isHidden, isUserInteractionEnabled, alpha > 0.01 else { return false }
        return minimumHitBounds.contains(point)
    }

    override var accessibilityFrame: CGRect {
        get { UIAccessibility.convertToScreenCoordinates(minimumHitBounds, in: self) }
        set { super.accessibilityFrame = newValue }
    }
}

struct NativeDemoServicesVisualLayout: Equatable {
    let canvasWidth: CGFloat

    var scale: CGFloat { max(canvasWidth, 1) / NativeDemoVisualStyle.referenceCanvas.width }
    var sideMargin: CGFloat { 24 * scale }
    var titleTop: CGFloat { 50 * scale }
    var titleFontSize: CGFloat { 32 * scale }
    var titleHeight: CGFloat { 39 * scale }
    var titleToSearchSpacing: CGFloat { 15 * scale }
    var searchSize: CGSize { CGSize(width: 342 * scale, height: 42 * scale) }
    var searchCornerRadius: CGFloat { 18 * scale }
    var searchToGridSpacing: CGFloat { 19 * scale }
    var columnGap: CGFloat { 8 * scale }
    var rowGap: CGFloat { 8 * scale }
    var cardSize: CGSize { CGSize(width: 167 * scale, height: 113 * scale) }
    var cardCornerRadius: CGFloat { 20 * scale }
    var iconChipFrame: CGRect { CGRect(x: 16 * scale, y: 16 * scale, width: 33 * scale, height: 33 * scale) }
    var iconInset: CGFloat { 7 * scale }
    var cardTitleLeading: CGFloat { 16 * scale }
    var cardTitleTrailing: CGFloat { 12 * scale }
    var cardTitleBottom: CGFloat { 16 * scale }
    var cardTitleFontSize: CGFloat { 15 * scale }
    var gridTop: CGFloat { titleTop + titleHeight + titleToSearchSpacing + searchSize.height + searchToGridSpacing }
}

final class NativeDemoServicesViewController: UIViewController {
    private let categories: [NativeDemoServiceCategory]
    private let gradientView = NativeDemoGradientView()
    let servicesTitleLabel = UILabel()
    let searchButton = NativeDemoMinimumHitButton(type: .system)
    private let collectionView: UICollectionView
    private(set) var activeSearchController: NativeDemoServiceSearchViewController?

    var categoryIDs: [String] { categories.map(\.id) }
    var tabTitles: [String] { ["Усі послуги"] }
    var isTabControlHidden: Bool { true }
    var servicesCollectionView: UICollectionView { collectionView }

    init(repository: NativeDemoRepositoryProtocol) {
        categories = repository.serviceCategories.sorted { $0.sortOrder < $1.sortOrder }
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
        super.init(nibName: nil, bundle: nil)
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
        title = "Сервіси"
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureTitle()
        configureSearchButton()
        configureCollectionView()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let layout = NativeDemoServicesVisualLayout(canvasWidth: view.bounds.width)
        servicesTitleLabel.font = nativeDemoFont(
            "e-UkraineHead-Regular",
            size: layout.titleFontSize,
            fallback: .regular
        )
        searchButton.layer.cornerRadius = layout.searchCornerRadius
    }

    func makeSearchViewController() -> NativeDemoServiceSearchViewController {
        NativeDemoServiceSearchViewController(categories: categories)
    }

    @discardableResult
    func selectCategory(at index: Int) -> Bool {
        guard categories.indices.contains(index) else { return false }
        return false
    }

    @objc func showSearch() {
        let search = makeSearchViewController()
        search.modalPresentationStyle = .fullScreen
        activeSearchController = search
        present(search, animated: true)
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

    private func configureTitle() {
        servicesTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        servicesTitleLabel.text = "Сервіси"
        servicesTitleLabel.textColor = .black
        servicesTitleLabel.font = nativeDemoFont("e-UkraineHead-Regular", size: 32, fallback: .regular)
        servicesTitleLabel.adjustsFontForContentSizeCategory = true
        servicesTitleLabel.accessibilityTraits = .header
        view.addSubview(servicesTitleLabel)
        NSLayoutConstraint.activate([
            servicesTitleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 50),
            servicesTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            servicesTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
            servicesTitleLabel.heightAnchor.constraint(equalToConstant: 39)
        ])
    }

    private func configureSearchButton() {
        searchButton.translatesAutoresizingMaskIntoConstraints = false
        searchButton.accessibilityIdentifier = "nativeDemo.services.search"
        searchButton.accessibilityLabel = "Пошук послуг"
        searchButton.setTitle("Пошук", for: .normal)
        searchButton.setTitleColor(UIColor.black.withAlphaComponent(0.38), for: .normal)
        searchButton.titleLabel?.font = nativeDemoFont("e-Ukraine-Regular", size: 14, fallback: .regular)
        searchButton.contentHorizontalAlignment = .left
        searchButton.backgroundColor = .white
        searchButton.layer.cornerRadius = 18
        searchButton.clipsToBounds = true
        let searchImage = UIImage(systemName: "magnifyingglass")?.withConfiguration(
            UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
        )
        searchButton.setImage(searchImage, for: .normal)
        searchButton.tintColor = UIColor.black.withAlphaComponent(0.38)
        searchButton.semanticContentAttribute = .forceLeftToRight
        searchButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: -12)
        searchButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: -20)
        searchButton.addTarget(self, action: #selector(showSearch), for: .touchUpInside)
        view.addSubview(searchButton)
        NSLayoutConstraint.activate([
            searchButton.topAnchor.constraint(equalTo: servicesTitleLabel.bottomAnchor, constant: 15),
            searchButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            searchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            searchButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    private func configureCollectionView() {
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.accessibilityIdentifier = "nativeDemo.services.collection"
        collectionView.register(
            NativeDemoServiceCategoryCell.self,
            forCellWithReuseIdentifier: NativeDemoServiceCategoryCell.reuseIdentifier
        )
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: searchButton.bottomAnchor, constant: 19),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private static func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let visualLayout = NativeDemoServicesVisualLayout(
                canvasWidth: environment.container.effectiveContentSize.width
            )
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .absolute(visualLayout.cardSize.width),
                heightDimension: .absolute(visualLayout.cardSize.height)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .absolute(visualLayout.searchSize.width),
                heightDimension: .absolute(visualLayout.cardSize.height)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])
            group.interItemSpacing = .fixed(visualLayout.columnGap)
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = visualLayout.rowGap
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 0,
                leading: visualLayout.sideMargin,
                bottom: 24 * visualLayout.scale,
                trailing: visualLayout.sideMargin
            )
            return section
        }
    }
}

extension NativeDemoServicesViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_: UICollectionView, numberOfItemsInSection _: Int) -> Int {
        categories.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: NativeDemoServiceCategoryCell.reuseIdentifier,
            for: indexPath
        ) as! NativeDemoServiceCategoryCell
        cell.configure(category: categories[indexPath.item])
        return cell
    }

    func collectionView(_: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        _ = selectCategory(at: indexPath.item)
    }
}

final class NativeDemoServiceCategoryCell: UICollectionViewCell {
    static let reuseIdentifier = "NativeDemoServiceCategoryCell"
    private let iconChip = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private(set) var categoryID: String?
    private(set) var resolvedIcon: UIImage?

    var iconChipFrame: CGRect {
        layoutIfNeeded()
        return iconChip.frame
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        contentView.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        contentView.layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        contentView.clipsToBounds = true
        isAccessibilityElement = true

        iconChip.translatesAutoresizingMaskIntoConstraints = false
        iconChip.backgroundColor = .black
        iconChip.layer.cornerRadius = 16.5
        iconChip.clipsToBounds = true
        iconChip.isAccessibilityElement = false

        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.isAccessibilityElement = false

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = nativeDemoFont("e-Ukraine-Regular", size: 15, fallback: .regular)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 3
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.isAccessibilityElement = false

        contentView.addSubview(iconChip)
        iconChip.addSubview(iconView)
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            iconChip.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            iconChip.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconChip.widthAnchor.constraint(equalToConstant: 33),
            iconChip.heightAnchor.constraint(equalToConstant: 33),
            iconView.topAnchor.constraint(equalTo: iconChip.topAnchor, constant: 7),
            iconView.leadingAnchor.constraint(equalTo: iconChip.leadingAnchor, constant: 7),
            iconView.trailingAnchor.constraint(equalTo: iconChip.trailingAnchor, constant: -7),
            iconView.bottomAnchor.constraint(equalTo: iconChip.bottomAnchor, constant: -7),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let layout = NativeDemoServicesVisualLayout(canvasWidth: contentView.bounds.width * 390 / 167)
        contentView.layer.cornerRadius = layout.cardCornerRadius
        iconChip.layer.cornerRadius = layout.iconChipFrame.height / 2
        titleLabel.font = nativeDemoFont(
            "e-Ukraine-Regular",
            size: layout.cardTitleFontSize,
            fallback: .regular
        )
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        categoryID = nil
        resolvedIcon = nil
        iconView.image = nil
        titleLabel.text = nil
        accessibilityIdentifier = nil
        accessibilityLabel = nil
    }

    func configure(category: NativeDemoServiceCategory) {
        categoryID = category.id
        titleLabel.text = category.title
        accessibilityIdentifier = "nativeDemo.services.category.\(category.id)"
        accessibilityLabel = category.title
        accessibilityTraits = .button
        resolvedIcon = NativeDemoServiceIconRenderer.image(for: category.id)
        iconView.image = resolvedIcon
    }
}

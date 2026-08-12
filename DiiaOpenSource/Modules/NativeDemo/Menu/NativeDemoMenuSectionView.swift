import UIKit

final class NativeDemoMenuSectionView: UIView {
    let sectionID: String
    private(set) var rowIDs: [String]
    private(set) var accessibleRows: [UIButton] = []

    var separatorCount: Int { separators.count }

    private let routes: [String]
    private let onSelect: (String) -> Void
    private var separators: [UIView] = []

    init(section: NativeDemoMenuSection, onSelect: @escaping (String) -> Void) {
        sectionID = section.id
        rowIDs = section.items.map(\.id)
        routes = section.items.map(\.route)
        self.onSelect = onSelect
        super.init(frame: .zero)
        configure(items: section.items)
    }

    required init?(coder: NSCoder) {
        nil
    }

    @discardableResult
    func selectRow(withID id: String) -> Bool {
        guard let index = rowIDs.firstIndex(of: id), routes.indices.contains(index) else { return false }
        onSelect(routes[index])
        return true
    }

    private func configure(items: [NativeDemoMenuItem]) {
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        clipsToBounds = true
        accessibilityIdentifier = "nativeDemo.menu.section.\(sectionID)"

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        items.enumerated().forEach { index, item in
            let button = makeButton(item: item, index: index)
            accessibleRows.append(button)
            stack.addArrangedSubview(button)
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true

            guard index < items.count - 1 else { return }
            let separatorContainer = UIView()
            separatorContainer.isAccessibilityElement = false
            let separator = UIView()
            separator.translatesAutoresizingMaskIntoConstraints = false
            separator.backgroundColor = UIColor.black.withAlphaComponent(0.10)
            separator.isAccessibilityElement = false
            separatorContainer.addSubview(separator)
            NSLayoutConstraint.activate([
                separator.leadingAnchor.constraint(equalTo: separatorContainer.leadingAnchor, constant: 16),
                separator.trailingAnchor.constraint(equalTo: separatorContainer.trailingAnchor, constant: -16),
                separator.topAnchor.constraint(equalTo: separatorContainer.topAnchor),
                separator.bottomAnchor.constraint(equalTo: separatorContainer.bottomAnchor)
            ])
            separators.append(separator)
            stack.addArrangedSubview(separatorContainer)
            separatorContainer.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale).isActive = true
        }
    }

    private func makeButton(item: NativeDemoMenuItem, index: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.tag = index
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        button.setTitle(item.title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = nativeDemoFont("e-Ukraine-Regular", size: 16, fallback: .regular)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.titleLabel?.numberOfLines = 0
        button.accessibilityIdentifier = "nativeDemo.menu.row.\(item.id)"
        button.accessibilityLabel = item.title
        button.accessibilityTraits = .button
        button.addTarget(self, action: #selector(rowTapped(_:)), for: .touchUpInside)
        return button
    }

    @objc private func rowTapped(_ sender: UIButton) {
        guard routes.indices.contains(sender.tag) else { return }
        onSelect(routes[sender.tag])
    }
}

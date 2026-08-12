import UIKit

final class NativeDemoDocumentManagementCell: UICollectionViewCell {
    static let reuseIdentifier = "NativeDemoDocumentManagementCell"

    var onAdd: (() -> Void)?
    var onReorder: (() -> Void)?
    let addButton = UIButton(type: .system)
    let reorderButton = UIButton(type: .system)

    private var addTopConstraint: NSLayoutConstraint!
    private var addHeightConstraint: NSLayoutConstraint!
    private var reorderTopConstraint: NSLayoutConstraint!
    private var reorderHeightConstraint: NSLayoutConstraint!

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .clear
        configureButton(
            addButton,
            title: "Додати документ",
            imageName: "plus.circle",
            accessibilityIdentifier: "nativeDemo.documents.add",
            action: #selector(addTapped)
        )
        configureButton(
            reorderButton,
            title: "Змінити порядок\nдокументів",
            imageName: "arrow.left.arrow.right",
            accessibilityIdentifier: "nativeDemo.documents.reorder",
            action: #selector(reorderTapped)
        )
        [addButton, reorderButton].forEach { contentView.addSubview($0) }

        addTopConstraint = addButton.topAnchor.constraint(equalTo: contentView.topAnchor)
        addHeightConstraint = addButton.heightAnchor.constraint(equalToConstant: 0)
        reorderTopConstraint = reorderButton.topAnchor.constraint(equalTo: addButton.bottomAnchor)
        reorderHeightConstraint = reorderButton.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            addButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            addButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            addTopConstraint,
            addHeightConstraint,
            reorderButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            reorderButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            reorderTopConstraint,
            reorderHeightConstraint
        ])
        apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width))
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onAdd = nil
        onReorder = nil
    }

    func apply(layout: NativeDemoDocumentVisualLayout) {
        addTopConstraint.constant = layout.managementTopInset
        addHeightConstraint.constant = layout.managementTopCardSize.height
        reorderTopConstraint.constant = layout.managementCardSpacing
        reorderHeightConstraint.constant = layout.managementBottomCardSize.height
        [addButton, reorderButton].forEach {
            $0.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
            $0.layer.cornerRadius = layout.cardCornerRadius
            $0.layer.cornerCurve = .continuous
            var configuration = $0.configuration
            configuration?.imagePadding = layout.managementImagePadding
            configuration?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = nativeDemoFont(
                    "e-UkraineHead-Regular",
                    size: layout.managementFontSize,
                    fallback: .medium
                )
                return outgoing
            }
            let imageName = $0 === addButton ? "plus.circle" : "arrow.left.arrow.right"
            configuration?.image = UIImage(
                systemName: imageName,
                withConfiguration: UIImage.SymbolConfiguration(
                    pointSize: layout.managementIconPointSize,
                    weight: .regular
                )
            )
            $0.configuration = configuration
        }
        setNeedsLayout()
    }

    private func configureButton(
        _ button: UIButton,
        title: String,
        imageName: String,
        accessibilityIdentifier: String,
        action: Selector
    ) {
        button.translatesAutoresizingMaskIntoConstraints = false
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        configuration.image = UIImage(systemName: imageName)
        configuration.imagePlacement = .top
        configuration.titleAlignment = .center
        configuration.baseForegroundColor = .black
        configuration.contentInsets = .zero
        button.configuration = configuration
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        button.accessibilityIdentifier = accessibilityIdentifier
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    @objc private func addTapped() {
        onAdd?()
    }

    @objc private func reorderTapped() {
        onReorder?()
    }
}

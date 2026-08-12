import UIKit

final class NativeDemoDocumentOrderCell: UICollectionViewCell {
    static let reuseIdentifier = "NativeDemoDocumentOrderCell"

    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let gripView = UIImageView(image: UIImage(systemName: "line.3.horizontal"))
    private var itemIndex = 0
    private var itemCount = 0
    private var onMoveUp: ((Int) -> Void)?
    private var onMoveDown: ((Int) -> Void)?
    private var titleLeadingConstraint: NSLayoutConstraint!
    private var titleTopConstraint: NSLayoutConstraint!
    private var titleTrailingConstraint: NSLayoutConstraint!
    private var detailTopConstraint: NSLayoutConstraint!
    private var detailBottomConstraint: NSLayoutConstraint!
    private var detailTrailingConstraint: NSLayoutConstraint!
    private var gripTrailingConstraint: NSLayoutConstraint!
    private var gripWidthConstraint: NSLayoutConstraint!
    private var gripHeightConstraint: NSLayoutConstraint!

    var gripCenter: CGPoint { gripView.center }
    var gripFrame: CGRect { gripView.frame }

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        contentView.layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        contentView.layer.cornerCurve = .continuous
        contentView.isAccessibilityElement = false
        isAccessibilityElement = true
        accessibilityTraits = .button

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 2

        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        detailLabel.textColor = UIColor.black.withAlphaComponent(0.62)
        detailLabel.numberOfLines = 1

        gripView.translatesAutoresizingMaskIntoConstraints = false
        gripView.tintColor = .black
        gripView.contentMode = .scaleAspectFit
        gripView.isAccessibilityElement = false

        contentView.addSubview(titleLabel)
        contentView.addSubview(detailLabel)
        contentView.addSubview(gripView)
        titleLeadingConstraint = titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor)
        titleTopConstraint = titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor)
        titleTrailingConstraint = titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: gripView.leadingAnchor)
        detailTopConstraint = detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor)
        detailBottomConstraint = detailLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        detailTrailingConstraint = detailLabel.trailingAnchor.constraint(lessThanOrEqualTo: gripView.leadingAnchor)
        gripTrailingConstraint = gripView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        gripWidthConstraint = gripView.widthAnchor.constraint(equalToConstant: 0)
        gripHeightConstraint = gripView.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            titleLeadingConstraint,
            titleTopConstraint,
            titleTrailingConstraint,
            detailLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            detailTopConstraint,
            detailBottomConstraint,
            detailTrailingConstraint,
            gripTrailingConstraint,
            gripView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            gripWidthConstraint,
            gripHeightConstraint
        ])
        apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width))
    }

    required init?(coder: NSCoder) {
        nil
    }

    func apply(layout: NativeDemoDocumentVisualLayout) {
        contentView.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        contentView.layer.cornerRadius = layout.cardCornerRadius
        titleLeadingConstraint.constant = layout.orderCellInset
        titleTopConstraint.constant = layout.orderCellInset
        titleTrailingConstraint.constant = -layout.orderCellInset
        detailTopConstraint.constant = layout.orderTextSpacing
        detailBottomConstraint.constant = -layout.orderCellInset
        detailTrailingConstraint.constant = -layout.orderCellInset
        gripTrailingConstraint.constant = -layout.orderCellInset
        gripWidthConstraint.constant = layout.orderGripSize
        gripHeightConstraint.constant = layout.orderGripSize
        titleLabel.font = nativeDemoFont("e-Ukraine-Medium", size: layout.orderTitleFontSize, fallback: .semibold)
        detailLabel.font = nativeDemoFont("e-Ukraine-Regular", size: layout.orderDetailFontSize, fallback: .regular)
        setNeedsLayout()
    }

    func configure(
        document: NativeDemoDocument,
        index: Int,
        count: Int,
        onMoveUp: @escaping (Int) -> Void,
        onMoveDown: @escaping (Int) -> Void
    ) {
        titleLabel.text = document.title
        detailLabel.text = document.number
        accessibilityLabel = [document.title, document.number].joined(separator: ", ")
        itemIndex = index
        itemCount = count
        self.onMoveUp = onMoveUp
        self.onMoveDown = onMoveDown
        accessibilityCustomActions = makeAccessibilityActions()
    }

    func isGripHit(at point: CGPoint) -> Bool {
        gripView.frame.contains(point)
    }

    private func makeAccessibilityActions() -> [UIAccessibilityCustomAction] {
        var actions: [UIAccessibilityCustomAction] = []
        if itemIndex > 0 {
            actions.append(UIAccessibilityCustomAction(name: "Перемістити вгору", target: self, selector: #selector(moveUp(_:))))
        }
        if itemIndex < itemCount - 1 {
            actions.append(UIAccessibilityCustomAction(name: "Перемістити вниз", target: self, selector: #selector(moveDown(_:))))
        }
        return actions
    }

    @objc private func moveUp(_: UIAccessibilityCustomAction) -> Bool {
        guard itemIndex > 0 else { return false }
        onMoveUp?(itemIndex)
        return true
    }

    @objc private func moveDown(_: UIAccessibilityCustomAction) -> Bool {
        guard itemIndex < itemCount - 1 else { return false }
        onMoveDown?(itemIndex)
        return true
    }
}

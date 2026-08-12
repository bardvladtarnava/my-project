import UIKit

final class NativeDemoTabBarItemView: UIControl {
    static let iconSize: CGFloat = 24

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let inactiveImage: UIImage?
    private let activeImage: UIImage?

    init(title: String, inactiveImage: UIImage?, activeImage: UIImage?) {
        self.inactiveImage = inactiveImage
        self.activeImage = activeImage
        super.init(frame: .zero)

        accessibilityLabel = title
        accessibilityTraits = .button
        isAccessibilityElement = true

        iconView.contentMode = .scaleAspectFit
        titleLabel.text = title
        titleLabel.font = nativeDemoFont("e-Ukraine-Medium", size: 10, fallback: .medium)
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontForContentSizeCategory = true

        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 4
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -4),
            iconView.widthAnchor.constraint(equalToConstant: Self.iconSize),
            iconView.heightAnchor.constraint(equalToConstant: Self.iconSize)
        ])

        setSelected(false)
    }

    required init?(coder: NSCoder) {
        nil
    }

    func setSelected(_ selected: Bool) {
        iconView.image = selected ? activeImage : inactiveImage
        iconView.tintColor = .white
        titleLabel.textColor = .white
        accessibilityTraits = selected ? [.button, .selected] : .button
        accessibilityValue = selected ? "Обрано" : nil
    }
}

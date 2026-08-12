import UIKit

final class NativeDemoStubViewController: UIViewController {
    let descriptor: NativeDemoMenuStub
    private let onDismiss: (() -> Void)?
    private let gradientView = NativeDemoGradientView()

    var message: String? { descriptor.message }

    init(descriptor: NativeDemoMenuStub, onDismiss: (() -> Void)? = nil) {
        self.descriptor = descriptor
        self.onDismiss = onDismiss
        super.init(nibName: nil, bundle: nil)
        title = descriptor.title
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureNavigationAppearance()
        configureCloseButton()
        guard let message = descriptor.message else { return }

        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        card.layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        card.clipsToBounds = true
        card.accessibilityIdentifier = "nativeDemo.stub.messageCard"

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = nativeDemoFont("e-Ukraine-Regular", size: 16, fallback: .regular)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = message
        label.accessibilityIdentifier = "nativeDemo.stub.message"
        view.addSubview(card)
        card.addSubview(label)
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            card.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            label.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24)
        ])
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

    private func configureCloseButton() {
        let closeButton = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(close)
        )
        closeButton.accessibilityLabel = "Закрити"
        navigationItem.leftBarButtonItem = closeButton
    }

    @objc private func close() {
        if let onDismiss {
            onDismiss()
        } else {
            dismiss(animated: true)
        }
    }
}

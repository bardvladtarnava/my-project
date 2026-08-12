import UIKit

final class NativeDemoEditableTextView: UILabel {
    private var originalText = ""
    private var storageKey = ""
    private weak var secretController: NativeDemoSecretModeController?
    private weak var stateStore: NativeDemoStateStoreProtocol?
    private let tap = UITapGestureRecognizer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = true
        isAccessibilityElement = true
        accessibilityTraits = .button
        tap.addTarget(self, action: #selector(didTap))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { nil }

    func configure(originalText: String, key: String, stateStore: NativeDemoStateStoreProtocol, controller: NativeDemoSecretModeController?) {
        self.originalText = originalText
        storageKey = key
        accessibilityIdentifier = key
        self.stateStore = stateStore
        secretController = controller
        refresh()
    }

    func refresh() {
        text = stateStore?.snapshot.texts[storageKey] ?? originalText
        let enabled = stateStore?.snapshot.isSecretModeEnabled == true
        tap.isEnabled = enabled
        isUserInteractionEnabled = enabled
        layer.borderWidth = enabled ? 1 : 0
        layer.borderColor = enabled ? UIColor(red: 1, green: 0.353, blue: 0.353, alpha: 0.7).cgColor : nil
        layer.cornerRadius = 6
    }

    @objc private func didTap() {
        guard stateStore?.snapshot.isSecretModeEnabled == true else { return }
        secretController?.requestTextEditing(for: storageKey, current: text ?? originalText, from: self)
    }

    override func accessibilityActivate() -> Bool {
        guard stateStore?.snapshot.isSecretModeEnabled == true else { return false }
        didTap()
        return true
    }

    var isEditGestureEnabled: Bool { tap.isEnabled }
}

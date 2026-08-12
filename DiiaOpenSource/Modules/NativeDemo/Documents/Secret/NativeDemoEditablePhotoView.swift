import UIKit

final class NativeDemoEditablePhotoView: UIImageView {
    private var storageKey: String?
    private weak var secretController: NativeDemoSecretModeController?
    private weak var stateStore: NativeDemoStateStoreProtocol?
    private let tap = UITapGestureRecognizer()
    private let longPress = UILongPressGestureRecognizer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = true
        tap.addTarget(self, action: #selector(didTap))
        longPress.addTarget(self, action: #selector(didLongPress))
        addGestureRecognizer(tap)
        addGestureRecognizer(longPress)
    }

    convenience init() {
        self.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }

    func configure(key: String?, fallback: UIImage?, stateStore: NativeDemoStateStoreProtocol, controller: NativeDemoSecretModeController?) {
        storageKey = key
        accessibilityIdentifier = key
        isAccessibilityElement = key != nil
        accessibilityTraits = .button
        self.stateStore = stateStore
        secretController = controller
        image = key.flatMap { stateStore.snapshot.photos[$0] }.flatMap(Self.decode) ?? fallback
        refresh()
    }

    func refresh() {
        let enabled = storageKey != nil && stateStore?.snapshot.isSecretModeEnabled == true
        tap.isEnabled = enabled
        longPress.isEnabled = enabled
        isUserInteractionEnabled = enabled
        layer.borderWidth = enabled ? 1 : 0
        layer.borderColor = enabled ? UIColor(red: 1, green: 0.353, blue: 0.353, alpha: 0.7).cgColor : nil
        layer.cornerRadius = 6
    }

    @objc private func didTap() {
        guard let storageKey, stateStore?.snapshot.isSecretModeEnabled == true else { return }
        secretController?.requestPhotoPicking(for: storageKey, from: self)
    }

    @objc private func didLongPress() {
        guard longPress.state == .began, let storageKey, stateStore?.snapshot.isSecretModeEnabled == true else { return }
        secretController?.resetPhoto(for: storageKey)
    }

    override func accessibilityActivate() -> Bool {
        guard storageKey != nil, stateStore?.snapshot.isSecretModeEnabled == true else { return false }
        didTap()
        return true
    }

    private static func decode(_ encoded: String) -> UIImage? {
        Data(base64Encoded: encoded).flatMap(UIImage.init(data:))
    }

    var isEditTapGestureEnabled: Bool { tap.isEnabled }
    var isResetLongPressGestureEnabled: Bool { longPress.isEnabled }
}

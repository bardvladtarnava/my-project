import UIKit

final class NativeDemoEditableOffsetBehavior: NSObject {
    private weak var view: UIView?
    private let key: String
    private let stateStore: NativeDemoStateStoreProtocol
    private var currentOffset = NativeDemoOffset(x: 0, y: 0)
    private var startingOffset = NativeDemoOffset(x: 0, y: 0)
    private let pan: UIPanGestureRecognizer

    init(view: UIView, key: String, stateStore: NativeDemoStateStoreProtocol) {
        self.view = view
        self.key = key
        self.stateStore = stateStore
        pan = UIPanGestureRecognizer()
        super.init()
        pan.addTarget(self, action: #selector(handlePan))
        view.isUserInteractionEnabled = true
        view.addGestureRecognizer(pan)
        refresh()
    }

    func refresh() {
        currentOffset = stateStore.snapshot.offsets[key] ?? NativeDemoOffset(x: 0, y: 0)
        applyCurrentOffset()
        let enabled = stateStore.snapshot.isSecretModeEnabled
        pan.isEnabled = enabled
        // Keep hosted controls inside movable Android groups tappable while the
        // offset gesture and its border remain secret-mode-only.
        view?.isUserInteractionEnabled = true
        view?.layer.borderWidth = enabled ? 1 : 0
        view?.layer.borderColor = enabled ? UIColor(red: 1, green: 0.353, blue: 0.353, alpha: 0.7).cgColor : nil
        view?.layer.cornerRadius = 6
    }

    @discardableResult
    func drag(by delta: CGPoint) -> Bool {
        guard stateStore.snapshot.isSecretModeEnabled else { return false }
        currentOffset = NativeDemoOffset(x: currentOffset.x + Double(delta.x), y: currentOffset.y + Double(delta.y))
        applyCurrentOffset()
        return true
    }

    func persistCurrentOffset() {
        stateStore.setOffset(currentOffset, for: key)
    }

    func invalidate() {
        view?.removeGestureRecognizer(pan)
    }

    var isPanGestureEnabled: Bool { pan.isEnabled }

    @objc private func handlePan() {
        guard let panView = view, stateStore.snapshot.isSecretModeEnabled else { return }
        switch pan.state {
        case .began:
            startingOffset = currentOffset
        case .changed:
            let translation = pan.translation(in: panView.superview)
            currentOffset = NativeDemoOffset(x: startingOffset.x + Double(translation.x), y: startingOffset.y + Double(translation.y))
            applyCurrentOffset()
        case .ended, .cancelled, .failed:
            persistCurrentOffset()
        default:
            break
        }
    }

    private func applyCurrentOffset() {
        view?.transform = CGAffineTransform(translationX: CGFloat(currentOffset.x), y: CGFloat(currentOffset.y))
    }
}

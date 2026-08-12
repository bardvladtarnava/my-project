import UIKit

private final class NativeDemoDocumentFlipAccessibilityView: UIView {
    var onActivate: (() -> Bool)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityIdentifier = "nativeDemo.document.flip"
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func accessibilityActivate() -> Bool {
        onActivate?() ?? false
    }
}

final class NativeDemoDocumentCell: UICollectionViewCell, UIGestureRecognizerDelegate {
    static let reuseIdentifier = "NativeDemoDocumentCell"

    let faceView = NativeDemoDocumentFaceView()
    let codeView = NativeDemoDocumentCodeView()
    private let accessibilityFlipView = NativeDemoDocumentFlipAccessibilityView()
    private(set) var isShowingCode = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .clear
        isAccessibilityElement = false
        contentView.isAccessibilityElement = false
        contentView.shouldGroupAccessibilityChildren = false
        accessibilityFlipView.translatesAutoresizingMaskIntoConstraints = false
        accessibilityFlipView.onActivate = { [weak self] in
            guard let self else { return false }
            self.flip()
            return true
        }
        contentView.addSubview(accessibilityFlipView)
        NSLayoutConstraint.activate([
            accessibilityFlipView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            accessibilityFlipView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            accessibilityFlipView.topAnchor.constraint(equalTo: contentView.topAnchor),
            accessibilityFlipView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        [faceView, codeView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
            NSLayoutConstraint.activate([
                $0.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                $0.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
                $0.topAnchor.constraint(equalTo: contentView.topAnchor),
                $0.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
            ])
        }
        codeView.isHidden = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(toggleFace))
        tap.delegate = self
        contentView.addGestureRecognizer(tap)
        apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width))
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        faceView.onStackAction = nil
        faceView.onDocumentMenuAction = nil
        isShowingCode = false
        faceView.isHidden = false
        codeView.isHidden = true
        accessibilityFlipView.accessibilityLabel = nil
        updateFlipAccessibilityState()
    }

    func apply(layout: NativeDemoDocumentVisualLayout) {
        faceView.apply(layout: layout)
        codeView.apply(layout: layout)
    }

    func configure(
        document: NativeDemoDocument,
        qrService: NativeDemoQRService,
        stateStore: NativeDemoStateStoreProtocol? = nil,
        secretController: NativeDemoSecretModeController? = nil,
        onStackAction: (() -> Void)? = nil,
        onDocumentMenuAction: (() -> Void)? = nil
    ) {
        faceView.configure(document: document, stateStore: stateStore, secretController: secretController)
        faceView.onStackAction = onStackAction
        faceView.onDocumentMenuAction = onDocumentMenuAction
        codeView.configure(document: document, qrService: qrService)
        accessibilityFlipView.accessibilityLabel = document.title.replacingOccurrences(of: "\n", with: " ")
        isShowingCode = false
        faceView.isHidden = false
        codeView.isHidden = true
        updateFlipAccessibilityState()
    }

    func showCode() {
        guard !isShowingCode else { return }
        flip()
    }

    @objc private func toggleFace() {
        flip()
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard gestureRecognizer.view === contentView else { return true }
        guard let touchedView = touch.view else { return true }
        return cardFlipShouldReceiveTouch(in: touchedView)
    }

    func cardFlipShouldReceiveTouch(in touchedView: UIView) -> Bool {
        if touchedView.hasAncestor(of: UIControl.self, stoppingAt: contentView) { return false }
        return !faceView.shouldConsumeEditGesture(from: touchedView)
    }

    private func flip() {
        UIView.transition(
            with: contentView,
            duration: 0.45,
            options: [.transitionFlipFromRight, .showHideTransitionViews, .beginFromCurrentState]
        ) { [weak self] in
            guard let self else { return }
            isShowingCode.toggle()
            if isShowingCode {
                codeView.presentQRCode()
            }
            faceView.isHidden = isShowingCode
            codeView.isHidden = !isShowingCode
            updateFlipAccessibilityState()
        }
    }

    private func updateFlipAccessibilityState() {
        accessibilityFlipView.accessibilityValue = isShowingCode ? "QR-код" : "Документ"
        accessibilityFlipView.accessibilityHint = isShowingCode ? "Показати документ" : "Показати QR-код"
    }
}

import UIKit

final class NativeDemoDocumentCodeView: UIView {
    private let imageView = UIImageView()
    private let captionLabel = UILabel()
    private let errorLabel = UILabel()
    let retryButton = UIButton(type: .system)
    private var payload: String?
    private var document: NativeDemoDocument?
    private var qrService: NativeDemoQRService?
    private var visualLayout = NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width)
    private var imageCenterYConstraint: NSLayoutConstraint!
    private var imageWidthConstraint: NSLayoutConstraint!
    private var imageHeightConstraint: NSLayoutConstraint!
    private var captionTopConstraint: NSLayoutConstraint!
    private var captionLeadingConstraint: NSLayoutConstraint!
    private var captionTrailingConstraint: NSLayoutConstraint!
    private var errorCenterYConstraint: NSLayoutConstraint!
    private var errorLeadingConstraint: NSLayoutConstraint!
    private var errorTrailingConstraint: NSLayoutConstraint!
    private var retryTopConstraint: NSLayoutConstraint!
    private(set) var hasEANToggle = false
    private(set) var showsTimer = false
    private(set) var isShowingRenderError = false
    var renderErrorText: String? { errorLabel.text }
    var renderedImage: UIImage? { imageView.image }
    var visibleQRCodeFrame: CGRect { imageView.frame }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        layer.cornerCurve = .continuous
        clipsToBounds = true
        configureViews()
        apply(layout: visualLayout)
    }

    required init?(coder: NSCoder) {
        nil
    }

    func apply(layout: NativeDemoDocumentVisualLayout) {
        visualLayout = layout
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = layout.cardCornerRadius
        imageCenterYConstraint.constant = layout.qrImageCenterYOffset
        imageWidthConstraint.constant = layout.qrImageSize
        imageHeightConstraint.constant = layout.qrImageSize
        captionTopConstraint.constant = layout.qrCaptionSpacing
        captionLeadingConstraint.constant = layout.qrCaptionHorizontalInset
        captionTrailingConstraint.constant = -layout.qrCaptionHorizontalInset
        errorCenterYConstraint.constant = layout.qrErrorCenterYOffset
        errorLeadingConstraint.constant = layout.qrErrorHorizontalInset
        errorTrailingConstraint.constant = -layout.qrErrorHorizontalInset
        retryTopConstraint.constant = layout.qrRetrySpacing
        captionLabel.font = nativeDemoFont("e-Ukraine-Regular", size: layout.qrCaptionFontSize, fallback: .regular)
        errorLabel.font = nativeDemoFont("e-Ukraine-Regular", size: layout.qrErrorFontSize, fallback: .regular)
        setNeedsLayout()
    }

    func configure(document: NativeDemoDocument, qrService: NativeDemoQRService) {
        self.document = document
        self.qrService = qrService
        payload = nil
        captionLabel.text = "QR-код документа"
        hasEANToggle = false
        showsTimer = false
        resetPresentation()
    }

    func presentQRCode() {
        guard let document, let qrService else { return }
        payload = qrService.makePayload(for: document)
        renderCode()
    }

    private func configureViews() {
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .center
        imageView.accessibilityIdentifier = "nativeDemoQRCode"
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.textColor = .black
        captionLabel.textAlignment = .center
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.text = "Не вдалося створити QR-код"
        errorLabel.textColor = UIColor.black.withAlphaComponent(0.65)
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.accessibilityIdentifier = "nativeDemo.qr.error"
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        retryButton.setTitle("Спробувати ще раз", for: .normal)
        retryButton.setTitleColor(.black, for: .normal)
        retryButton.accessibilityIdentifier = "nativeDemo.qr.retry"
        retryButton.addTarget(self, action: #selector(retryRendering), for: .touchUpInside)
        addSubview(imageView)
        addSubview(captionLabel)
        addSubview(errorLabel)
        addSubview(retryButton)
        imageCenterYConstraint = imageView.centerYAnchor.constraint(equalTo: centerYAnchor)
        imageWidthConstraint = imageView.widthAnchor.constraint(equalToConstant: 0)
        imageHeightConstraint = imageView.heightAnchor.constraint(equalToConstant: 0)
        captionTopConstraint = captionLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor)
        captionLeadingConstraint = captionLabel.leadingAnchor.constraint(equalTo: leadingAnchor)
        captionTrailingConstraint = captionLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        errorCenterYConstraint = errorLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        errorLeadingConstraint = errorLabel.leadingAnchor.constraint(equalTo: leadingAnchor)
        errorTrailingConstraint = errorLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        retryTopConstraint = retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor)
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageCenterYConstraint,
            imageWidthConstraint,
            imageHeightConstraint,
            captionTopConstraint,
            captionLeadingConstraint,
            captionTrailingConstraint,
            errorCenterYConstraint,
            errorLeadingConstraint,
            errorTrailingConstraint,
            retryTopConstraint,
            retryButton.centerXAnchor.constraint(equalTo: centerXAnchor)
        ])
        errorLabel.isHidden = true
        retryButton.isHidden = true
    }

    @objc private func retryRendering() {
        renderCode()
    }

    private func resetPresentation() {
        imageView.image = nil
        isShowingRenderError = false
        imageView.isHidden = false
        captionLabel.isHidden = false
        errorLabel.isHidden = true
        retryButton.isHidden = true
    }

    private func renderCode() {
        guard let payload, let qrService else { return }
        let image = qrService.makeImage(
            payload: payload,
            size: CGSize(width: visualLayout.qrImageSize, height: visualLayout.qrImageSize)
        )
        imageView.image = image
        isShowingRenderError = image == nil
        imageView.isHidden = isShowingRenderError
        captionLabel.isHidden = isShowingRenderError
        errorLabel.isHidden = !isShowingRenderError
        retryButton.isHidden = !isShowingRenderError
    }
}

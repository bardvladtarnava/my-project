import UIKit

final class NativeDemoDocumentFaceView: UIView {
    private class OffsetGroupView: UIView {}

    private final class TickerOffsetGroupView: OffsetGroupView {
        override class var layerClass: AnyClass { CAGradientLayer.self }

        override init(frame: CGRect) {
            super.init(frame: frame)
            configureGradient()
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
            configureGradient()
        }

        private func configureGradient() {
            guard let gradient = layer as? CAGradientLayer else { return }
            gradient.colors = [
                NativeDemoVisualStyle.bottomMint.cgColor,
                NativeDemoVisualStyle.cyan.cgColor
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)
        }
    }

    private let headingGroup = OffsetGroupView()
    private let tableGroup = OffsetGroupView()
    private let tickerGroup = TickerOffsetGroupView()
    private let bottomButtonGroup = OffsetGroupView()
    private let titleView = NativeDemoEditableTextView()
    private let ownerView = NativeDemoEditableTextView()
    private let birthTitleView = NativeDemoEditableTextView()
    private let birthValueView = NativeDemoEditableTextView()
    private let numberTitleView = NativeDemoEditableTextView()
    private let numberValueView = NativeDemoEditableTextView()
    private let categoryTitleView = NativeDemoEditableTextView()
    private let categoryValueView = NativeDemoEditableTextView()
    private let portraitView = NativeDemoEditablePhotoView()
    private let tickerLabel = UILabel()
    private let stackVisualView = UIView()
    private let stackVisualLabel = UILabel()
    private let menuBackgroundView = UIView()

    private var headingTopConstraint: NSLayoutConstraint!
    private var headingLeadingConstraint: NSLayoutConstraint!
    private var headingTrailingConstraint: NSLayoutConstraint!
    private var headingHeightConstraint: NSLayoutConstraint!
    private var portraitTopConstraint: NSLayoutConstraint!
    private var portraitLeadingConstraint: NSLayoutConstraint!
    private var portraitWidthConstraint: NSLayoutConstraint!
    private var portraitHeightConstraint: NSLayoutConstraint!
    private var tableTopConstraint: NSLayoutConstraint!
    private var tableLeadingConstraint: NSLayoutConstraint!
    private var tableWidthConstraint: NSLayoutConstraint!
    private var tableHeightConstraint: NSLayoutConstraint!
    private var tickerTopConstraint: NSLayoutConstraint!
    private var tickerHeightConstraint: NSLayoutConstraint!
    private var bottomTopConstraint: NSLayoutConstraint!
    private var bottomLeadingConstraint: NSLayoutConstraint!
    private var bottomTrailingConstraint: NSLayoutConstraint!
    private var bottomHeightConstraint: NSLayoutConstraint!
    private var ownerTopConstraint: NSLayoutConstraint!
    private var ownerMenuSpacingConstraint: NSLayoutConstraint!
    private var stackVisualTopConstraint: NSLayoutConstraint!
    private var stackWidthConstraint: NSLayoutConstraint!
    private var stackHeightConstraint: NSLayoutConstraint!
    private var stackVisualWidthConstraint: NSLayoutConstraint!
    private var stackVisualHeightConstraint: NSLayoutConstraint!
    private var menuWidthConstraint: NSLayoutConstraint!
    private var menuHeightConstraint: NSLayoutConstraint!
    private var menuBackgroundWidthConstraint: NSLayoutConstraint!
    private var menuBackgroundHeightConstraint: NSLayoutConstraint!
    private var birthTitleHeightConstraint: NSLayoutConstraint!
    private var birthValueTopConstraint: NSLayoutConstraint!
    private var birthValueHeightConstraint: NSLayoutConstraint!
    private var numberTitleTopConstraint: NSLayoutConstraint!
    private var numberTitleHeightConstraint: NSLayoutConstraint!
    private var numberValueTopConstraint: NSLayoutConstraint!
    private var numberValueHeightConstraint: NSLayoutConstraint!
    private var categoryTitleTopConstraint: NSLayoutConstraint!
    private var categoryTitleHeightConstraint: NSLayoutConstraint!
    private var categoryValueTopConstraint: NSLayoutConstraint!
    private var categoryValueHeightConstraint: NSLayoutConstraint!

    let stackButton = UIButton(type: .system)
    let documentMenuButton = UIButton(type: .system)
    var onStackAction: (() -> Void)?
    var onDocumentMenuAction: (() -> Void)?

    private var document: NativeDemoDocument?
    private weak var stateStore: NativeDemoStateStoreProtocol?
    private weak var secretController: NativeDemoSecretModeController?
    private var offsetBehaviors: [NativeDemoEditableOffsetBehavior] = []

    private(set) var stackBadgeText: String?
    private(set) var renderedStatus: String?
    let stackInteractionLeavesPersistentSheet = false

    var visiblePortraitFrame: CGRect { portraitView.frame }
    var visibleTickerFrame: CGRect { tickerGroup.frame }
    var visibleOwnerFrame: CGRect { ownerView.convert(ownerView.bounds, to: self) }
    var visibleStackHitTargetFrame: CGRect { stackButton.convert(stackButton.bounds, to: self) }
    var visibleStackVisualFrame: CGRect { stackVisualView.convert(stackVisualView.bounds, to: self) }
    var visibleMenuFrame: CGRect { documentMenuButton.convert(documentMenuButton.bounds, to: self) }
    var visibleMenuVisualFrame: CGRect { menuBackgroundView.convert(menuBackgroundView.bounds, to: self) }

    var editableTextFields: [NativeDemoEditableTextField] {
        guard let document else { return [] }
        var fields: [NativeDemoEditableTextField] = [.title, .owner, .birthLabel, .birthValue, .numberLabel, .numberValue]
        if document.id == "driver-license" { fields += [.categoryLabel, .categoryValue] }
        return fields
    }

    var hasEditablePhoto: Bool {
        guard let document, let stateStore else { return false }
        return stateStore.photoKey(document: document, slot: .portrait) != nil
    }

    init(
        document: NativeDemoDocument? = nil,
        stateStore: NativeDemoStateStoreProtocol? = nil,
        secretController: NativeDemoSecretModeController? = nil
    ) {
        self.stateStore = stateStore
        self.secretController = secretController
        super.init(frame: .zero)
        configureViews()
        apply(layout: NativeDemoDocumentVisualLayout(canvasWidth: NativeDemoVisualStyle.referenceCanvas.width))
        if let document {
            configure(document: document, stateStore: stateStore, secretController: secretController)
        }
    }

    required init?(coder: NSCoder) { nil }

    deinit { secretController?.unregister(self) }

    func apply(layout: NativeDemoDocumentVisualLayout) {
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = layout.cardCornerRadius

        headingTopConstraint.constant = layout.faceTitleTop
        headingLeadingConstraint.constant = layout.faceHorizontalInset
        headingTrailingConstraint.constant = -layout.faceHorizontalInset
        headingHeightConstraint.constant = layout.faceTitleHeight

        portraitTopConstraint.constant = layout.portraitTop
        portraitLeadingConstraint.constant = layout.faceHorizontalInset
        portraitWidthConstraint.constant = layout.portraitSize.width
        portraitHeightConstraint.constant = layout.portraitSize.height

        tableTopConstraint.constant = layout.portraitTop
        tableLeadingConstraint.constant = layout.detailsLeading
        tableWidthConstraint.constant = layout.detailsSize.width
        tableHeightConstraint.constant = layout.detailsSize.height
        birthTitleHeightConstraint.constant = layout.detailLabelHeight
        birthValueTopConstraint.constant = layout.birthValueTop
        birthValueHeightConstraint.constant = layout.detailValueHeight
        numberTitleTopConstraint.constant = layout.numberLabelTop
        numberTitleHeightConstraint.constant = layout.detailValueHeight
        numberValueTopConstraint.constant = layout.numberValueTop
        numberValueHeightConstraint.constant = layout.detailValueHeight
        categoryTitleTopConstraint.constant = layout.categoryLabelTop
        categoryTitleHeightConstraint.constant = layout.detailValueHeight
        categoryValueTopConstraint.constant = layout.categoryValueTop
        categoryValueHeightConstraint.constant = layout.detailValueHeight

        tickerTopConstraint.constant = layout.tickerTop
        tickerHeightConstraint.constant = layout.tickerHeight

        bottomTopConstraint.constant = layout.hittableHolderTop
        bottomLeadingConstraint.constant = layout.faceHorizontalInset
        bottomTrailingConstraint.constant = -layout.faceHorizontalInset
        bottomHeightConstraint.constant = layout.hittableHolderHeight
        ownerTopConstraint.constant = layout.stackHitTargetOverflow
        ownerMenuSpacingConstraint.constant = -layout.holderControlSpacing
        stackVisualTopConstraint.constant = layout.stackHitTargetOverflow
        stackWidthConstraint.constant = layout.stackHitTarget
        stackHeightConstraint.constant = layout.stackHitTarget
        stackVisualWidthConstraint.constant = layout.stackButtonSize
        stackVisualHeightConstraint.constant = layout.stackButtonSize
        menuWidthConstraint.constant = layout.menuHitTarget
        menuHeightConstraint.constant = layout.menuHitTarget
        menuBackgroundWidthConstraint.constant = layout.menuVisualSize
        menuBackgroundHeightConstraint.constant = layout.menuVisualSize

        titleView.font = nativeDemoFont("e-UkraineHead-Regular", size: layout.titleFontSize, fallback: .semibold)
        ownerView.font = nativeDemoFont("e-UkraineHead-Regular", size: layout.ownerFontSize, fallback: .medium)
        [birthTitleView, birthValueView, numberTitleView, numberValueView, categoryTitleView, categoryValueView].forEach {
            $0.font = nativeDemoFont("e-Ukraine-Regular", size: layout.detailFontSize, fallback: .regular)
        }
        tickerLabel.font = nativeDemoFont("e-Ukraine-Regular", size: layout.tickerFontSize, fallback: .regular)
        stackVisualLabel.font = nativeDemoFont("e-Ukraine-Bold", size: layout.stackFontSize, fallback: .bold)
        documentMenuButton.titleLabel?.font = nativeDemoFont("e-Ukraine-Bold", size: layout.menuFontSize, fallback: .bold)
        stackVisualView.layer.cornerRadius = layout.stackButtonSize / 2
        menuBackgroundView.layer.cornerRadius = layout.menuVisualSize / 2
        setNeedsLayout()
    }

    func configure(
        document: NativeDemoDocument,
        stateStore: NativeDemoStateStoreProtocol? = nil,
        secretController: NativeDemoSecretModeController? = nil
    ) {
        self.document = document
        if let stateStore { self.stateStore = stateStore }
        if let secretController { self.secretController = secretController }
        configureDocumentControls(document)
        guard let stateStore = self.stateStore else {
            configureReadOnly(document: document)
            return
        }
        self.secretController?.register(self)

        configure(textView: titleView, original: document.title, key: stateStore.textKey(document: document, field: .title), stateStore: stateStore)
        configure(textView: ownerView, original: document.owner, key: stateStore.textKey(document: document, field: .owner), stateStore: stateStore)
        configure(textView: birthTitleView, original: "Дата\nнародження:", key: stateStore.textKey(originalText: "Дата\nнародження:"), stateStore: stateStore)
        configure(textView: birthValueView, original: document.birthDate, key: stateStore.textKey(document: document, field: .birthDate), stateStore: stateStore)
        configure(textView: numberTitleView, original: document.numberLabel, key: stateStore.textKey(originalText: document.numberLabel), stateStore: stateStore)
        configure(textView: numberValueView, original: document.number, key: stateStore.textKey(document: document, field: .number), stateStore: stateStore)
        configure(textView: categoryTitleView, original: "Категорія", key: stateStore.textKey(originalText: "Категорія"), stateStore: stateStore)
        configure(textView: categoryValueView, original: document.category ?? "", key: stateStore.textKey(document: document, field: .category), stateStore: stateStore)
        categoryTitleView.isHidden = document.category == nil
        categoryValueView.isHidden = document.category == nil
        configurePortrait(document: document, stateStore: stateStore)
        renderedStatus = nil
        configureOffsetBehaviors(document: document, stateStore: stateStore)
    }

    func refreshSecretState() {
        [titleView, ownerView, birthTitleView, birthValueView, numberTitleView, numberValueView, categoryTitleView, categoryValueView]
            .forEach { $0.refresh() }
        guard let document, let stateStore else { return }
        configurePortrait(document: document, stateStore: stateStore)
        offsetBehaviors.forEach { $0.refresh() }
    }

    func renderedText(for field: NativeDemoDocumentField) -> String? {
        switch field {
        case .title: return titleView.text
        case .owner: return ownerView.text
        case .birthDate: return birthValueView.text
        case .number: return numberValueView.text
        case .category: return categoryValueView.text
        case .status: return renderedStatus
        }
    }

    func shouldConsumeEditGesture(from interactionView: UIView?) -> Bool {
        guard let interactionView, interactionView.isDescendant(of: self) else { return false }
        if interactionView.hasAncestor(of: UIControl.self, stoppingAt: self) { return true }
        guard stateStore?.snapshot.isSecretModeEnabled == true else { return false }
        return isEditableInteractionView(interactionView)
    }

    private func isEditableInteractionView(_ view: UIView) -> Bool {
        var current: UIView? = view
        while let temp = current {
            if temp is NativeDemoEditableTextView ||
                temp is NativeDemoEditablePhotoView ||
                temp is OffsetGroupView {
                return true
            }
            if temp === self { break }
            current = temp.superview
        }
        return false
    }

    private func configure(
        textView: NativeDemoEditableTextView,
        original: String,
        key: String,
        stateStore: NativeDemoStateStoreProtocol
    ) {
        textView.configure(originalText: original, key: key, stateStore: stateStore, controller: secretController)
    }

    private func configurePortrait(document: NativeDemoDocument, stateStore: NativeDemoStateStoreProtocol) {
        portraitView.configure(
            key: stateStore.photoKey(document: document, slot: .portrait),
            fallback: defaultPortrait(for: document),
            stateStore: stateStore,
            controller: secretController
        )
        portraitView.isHidden = document.photoAssetName == nil && stateStore.photoKey(document: document, slot: .portrait) == nil
    }

    private func defaultPortrait(for document: NativeDemoDocument) -> UIImage? {
        document.photoAssetName.flatMap { NativeDemoDocumentAssetLoader.image(named: $0) } ??
            UIImage(systemName: "person.crop.circle.fill")
    }

    private func configureReadOnly(document: NativeDemoDocument) {
        titleView.text = document.title
        ownerView.text = document.owner
        birthTitleView.text = "Дата\nнародження:"
        birthValueView.text = document.birthDate
        numberTitleView.text = document.numberLabel
        numberValueView.text = document.number
        categoryTitleView.text = "Категорія"
        categoryValueView.text = document.category
        categoryTitleView.isHidden = document.category == nil
        categoryValueView.isHidden = document.category == nil
        [titleView, ownerView, birthTitleView, birthValueView, numberTitleView, numberValueView, categoryTitleView, categoryValueView]
            .forEach { $0.isUserInteractionEnabled = false }
        portraitView.image = defaultPortrait(for: document)
        portraitView.isUserInteractionEnabled = false
        portraitView.isHidden = document.photoAssetName == nil
        renderedStatus = nil
        resetOffsetPresentation()
    }

    private func configureDocumentControls(_ document: NativeDemoDocument) {
        stackBadgeText = document.stackCount > 1 ? String(document.stackCount) : nil
        stackVisualLabel.text = stackBadgeText
        stackButton.isHidden = stackBadgeText == nil
        stackVisualView.isHidden = stackBadgeText == nil
        documentMenuButton.isHidden = false
    }

    private func configureOffsetBehaviors(document: NativeDemoDocument, stateStore: NativeDemoStateStoreProtocol) {
        resetOffsetPresentation()
        if document.id == "driver-license" {
            let groups: [(UIView, String)] = [
                (headingGroup, "flip/driver-license/heading"),
                (tableGroup, "flip/driver-license/table2col"),
                (tickerGroup, "flip/driver-license/ticker"),
                (bottomButtonGroup, "flip/driver-license/button")
            ]
            offsetBehaviors = groups.map { view, key in
                view.accessibilityIdentifier = key
                return NativeDemoEditableOffsetBehavior(view: view, key: key, stateStore: stateStore)
            }
            return
        }

        let template: String
        switch document.id {
        case "id-card": template = "PassportCitizen"
        case "foreign-passport": template = "ForeignPassport"
        case "taxpayer": template = "TaxpayerCard"
        case "e-document": template = "EDocument"
        default: template = document.visualTemplateKey
        }
        let prefix = "flip/\(document.documentType)/tmpl/\(template)"
        offsetBehaviors = [
            NativeDemoEditableOffsetBehavior(view: titleView, key: "\(prefix)/title", stateStore: stateStore),
            NativeDemoEditableOffsetBehavior(view: birthTitleView, key: "\(prefix)/birthTitle", stateStore: stateStore),
            NativeDemoEditableOffsetBehavior(view: birthValueView, key: "\(prefix)/birthValue", stateStore: stateStore),
            NativeDemoEditableOffsetBehavior(view: numberTitleView, key: "\(prefix)/numberTitle", stateStore: stateStore),
            NativeDemoEditableOffsetBehavior(view: numberValueView, key: "\(prefix)/numberValue", stateStore: stateStore),
            NativeDemoEditableOffsetBehavior(view: ownerView, key: "\(prefix)/fullName", stateStore: stateStore)
        ]
        if document.photoAssetName != nil {
            offsetBehaviors.append(
                NativeDemoEditableOffsetBehavior(view: portraitView, key: "\(prefix)/photo", stateStore: stateStore)
            )
        }
    }

    private func resetOffsetPresentation() {
        offsetBehaviors.forEach { $0.invalidate() }
        offsetBehaviors = []
        let movableViews: [UIView] = [
            headingGroup, tableGroup, tickerGroup, bottomButtonGroup,
            titleView, ownerView, birthTitleView, birthValueView,
            numberTitleView, numberValueView, categoryTitleView, categoryValueView,
            portraitView
        ]
        movableViews.forEach {
            $0.transform = .identity
            $0.layer.borderWidth = 0
            $0.layer.borderColor = nil
        }
        [headingGroup, tableGroup, tickerGroup, bottomButtonGroup].forEach {
            $0.accessibilityIdentifier = nil
        }
    }

    private func configureViews() {
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        layer.cornerCurve = .continuous
        clipsToBounds = true

        [headingGroup, tableGroup, tickerGroup, bottomButtonGroup, portraitView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        headingGroup.addPinnedSubview(titleView)
        [birthTitleView, birthValueView, numberTitleView, numberValueView, categoryTitleView, categoryValueView]
            .forEach { tableGroup.addPreparedSubview($0) }
        tickerGroup.addPinnedSubview(tickerLabel)
        [ownerView, stackVisualView, stackButton, menuBackgroundView, documentMenuButton]
            .forEach { bottomButtonGroup.addPreparedSubview($0) }
        stackVisualView.addPinnedSubview(stackVisualLabel)

        titleView.textColor = .black
        titleView.numberOfLines = 2
        ownerView.textColor = .black
        ownerView.numberOfLines = 3
        [birthTitleView, birthValueView, numberTitleView, numberValueView, categoryTitleView, categoryValueView].forEach {
            $0.textColor = .black
            $0.numberOfLines = 2
        }
        portraitView.tintColor = UIColor.black.withAlphaComponent(0.55)
        portraitView.contentMode = .scaleAspectFill
        portraitView.clipsToBounds = true
        tickerLabel.text = "Документ оновлено о 19:45 | 14.05.2026 • Документ оновлено о 19:45"
        tickerLabel.textColor = .black
        tickerLabel.lineBreakMode = .byClipping
        tickerLabel.numberOfLines = 1

        configureStackButton()
        configureDocumentMenuButton()
        configureConstraints()
    }

    private func configureStackButton() {
        stackButton.backgroundColor = .clear
        stackVisualView.backgroundColor = .black
        stackVisualView.isUserInteractionEnabled = false
        stackVisualView.clipsToBounds = true
        stackVisualLabel.textColor = .white
        stackVisualLabel.textAlignment = .center
        stackButton.accessibilityIdentifier = "nativeDemo.document.stack"
        stackButton.accessibilityLabel = "Документи у стеку"
        stackButton.addTarget(self, action: #selector(didTapStack), for: .touchUpInside)
    }

    private func configureDocumentMenuButton() {
        documentMenuButton.setTitle("•••", for: .normal)
        documentMenuButton.setTitleColor(.white, for: .normal)
        documentMenuButton.backgroundColor = .clear
        menuBackgroundView.backgroundColor = .black
        menuBackgroundView.isUserInteractionEnabled = false
        menuBackgroundView.layer.cornerCurve = .continuous
        menuBackgroundView.clipsToBounds = true
        documentMenuButton.accessibilityIdentifier = "nativeDemo.document.menu"
        documentMenuButton.accessibilityLabel = "Дії з документом"
        documentMenuButton.addTarget(self, action: #selector(didTapDocumentMenu), for: .touchUpInside)
    }

    private func configureConstraints() {
        headingTopConstraint = headingGroup.topAnchor.constraint(equalTo: topAnchor)
        headingLeadingConstraint = headingGroup.leadingAnchor.constraint(equalTo: leadingAnchor)
        headingTrailingConstraint = headingGroup.trailingAnchor.constraint(equalTo: trailingAnchor)
        headingHeightConstraint = headingGroup.heightAnchor.constraint(equalToConstant: 0)

        portraitTopConstraint = portraitView.topAnchor.constraint(equalTo: topAnchor)
        portraitLeadingConstraint = portraitView.leadingAnchor.constraint(equalTo: leadingAnchor)
        portraitWidthConstraint = portraitView.widthAnchor.constraint(equalToConstant: 0)
        portraitHeightConstraint = portraitView.heightAnchor.constraint(equalToConstant: 0)

        tableTopConstraint = tableGroup.topAnchor.constraint(equalTo: topAnchor)
        tableLeadingConstraint = tableGroup.leadingAnchor.constraint(equalTo: leadingAnchor)
        tableWidthConstraint = tableGroup.widthAnchor.constraint(equalToConstant: 0)
        tableHeightConstraint = tableGroup.heightAnchor.constraint(equalToConstant: 0)

        tickerTopConstraint = tickerGroup.topAnchor.constraint(equalTo: topAnchor)
        tickerHeightConstraint = tickerGroup.heightAnchor.constraint(equalToConstant: 0)

        bottomTopConstraint = bottomButtonGroup.topAnchor.constraint(equalTo: topAnchor)
        bottomLeadingConstraint = bottomButtonGroup.leadingAnchor.constraint(equalTo: leadingAnchor)
        bottomTrailingConstraint = bottomButtonGroup.trailingAnchor.constraint(equalTo: trailingAnchor)
        bottomHeightConstraint = bottomButtonGroup.heightAnchor.constraint(equalToConstant: 0)

        ownerTopConstraint = ownerView.topAnchor.constraint(equalTo: bottomButtonGroup.topAnchor)
        ownerMenuSpacingConstraint = ownerView.trailingAnchor.constraint(equalTo: documentMenuButton.leadingAnchor)
        stackVisualTopConstraint = stackVisualView.topAnchor.constraint(equalTo: bottomButtonGroup.topAnchor)
        stackWidthConstraint = stackButton.widthAnchor.constraint(equalToConstant: 0)
        stackHeightConstraint = stackButton.heightAnchor.constraint(equalToConstant: 0)
        stackVisualWidthConstraint = stackVisualView.widthAnchor.constraint(equalToConstant: 0)
        stackVisualHeightConstraint = stackVisualView.heightAnchor.constraint(equalToConstant: 0)
        menuWidthConstraint = documentMenuButton.widthAnchor.constraint(equalToConstant: 0)
        menuHeightConstraint = documentMenuButton.heightAnchor.constraint(equalToConstant: 0)
        menuBackgroundWidthConstraint = menuBackgroundView.widthAnchor.constraint(equalToConstant: 0)
        menuBackgroundHeightConstraint = menuBackgroundView.heightAnchor.constraint(equalToConstant: 0)

        birthTitleHeightConstraint = birthTitleView.heightAnchor.constraint(equalToConstant: 0)
        birthValueTopConstraint = birthValueView.topAnchor.constraint(equalTo: tableGroup.topAnchor)
        birthValueHeightConstraint = birthValueView.heightAnchor.constraint(equalToConstant: 0)
        numberTitleTopConstraint = numberTitleView.topAnchor.constraint(equalTo: tableGroup.topAnchor)
        numberTitleHeightConstraint = numberTitleView.heightAnchor.constraint(equalToConstant: 0)
        numberValueTopConstraint = numberValueView.topAnchor.constraint(equalTo: tableGroup.topAnchor)
        numberValueHeightConstraint = numberValueView.heightAnchor.constraint(equalToConstant: 0)
        categoryTitleTopConstraint = categoryTitleView.topAnchor.constraint(equalTo: tableGroup.topAnchor)
        categoryTitleHeightConstraint = categoryTitleView.heightAnchor.constraint(equalToConstant: 0)
        categoryValueTopConstraint = categoryValueView.topAnchor.constraint(equalTo: tableGroup.topAnchor)
        categoryValueHeightConstraint = categoryValueView.heightAnchor.constraint(equalToConstant: 0)

        NSLayoutConstraint.activate([
            headingTopConstraint,
            headingLeadingConstraint,
            headingTrailingConstraint,
            headingHeightConstraint,

            portraitTopConstraint,
            portraitLeadingConstraint,
            portraitWidthConstraint,
            portraitHeightConstraint,

            tableTopConstraint,
            tableLeadingConstraint,
            tableWidthConstraint,
            tableHeightConstraint,

            tickerTopConstraint,
            tickerGroup.leadingAnchor.constraint(equalTo: leadingAnchor),
            tickerGroup.trailingAnchor.constraint(equalTo: trailingAnchor),
            tickerHeightConstraint,

            bottomTopConstraint,
            bottomLeadingConstraint,
            bottomTrailingConstraint,
            bottomHeightConstraint,

            ownerTopConstraint,
            ownerView.leadingAnchor.constraint(equalTo: bottomButtonGroup.leadingAnchor),
            ownerMenuSpacingConstraint,
            ownerView.bottomAnchor.constraint(equalTo: bottomButtonGroup.bottomAnchor),
            stackButton.topAnchor.constraint(equalTo: bottomButtonGroup.topAnchor),
            stackButton.trailingAnchor.constraint(equalTo: bottomButtonGroup.trailingAnchor),
            stackWidthConstraint,
            stackHeightConstraint,
            stackVisualTopConstraint,
            stackVisualView.trailingAnchor.constraint(equalTo: bottomButtonGroup.trailingAnchor),
            stackVisualWidthConstraint,
            stackVisualHeightConstraint,
            documentMenuButton.bottomAnchor.constraint(equalTo: bottomButtonGroup.bottomAnchor),
            documentMenuButton.trailingAnchor.constraint(equalTo: bottomButtonGroup.trailingAnchor),
            menuWidthConstraint,
            menuHeightConstraint,
            menuBackgroundView.centerXAnchor.constraint(equalTo: documentMenuButton.centerXAnchor),
            menuBackgroundView.centerYAnchor.constraint(equalTo: documentMenuButton.centerYAnchor),
            menuBackgroundWidthConstraint,
            menuBackgroundHeightConstraint,

            birthTitleView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            birthTitleView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            birthTitleView.topAnchor.constraint(equalTo: tableGroup.topAnchor),
            birthTitleHeightConstraint,
            birthValueView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            birthValueView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            birthValueTopConstraint,
            birthValueHeightConstraint,

            numberTitleView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            numberTitleView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            numberTitleTopConstraint,
            numberTitleHeightConstraint,
            numberValueView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            numberValueView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            numberValueTopConstraint,
            numberValueHeightConstraint,

            categoryTitleView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            categoryTitleView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            categoryTitleTopConstraint,
            categoryTitleHeightConstraint,
            categoryValueView.leadingAnchor.constraint(equalTo: tableGroup.leadingAnchor),
            categoryValueView.trailingAnchor.constraint(equalTo: tableGroup.trailingAnchor),
            categoryValueTopConstraint,
            categoryValueHeightConstraint
        ])
    }

    @objc private func didTapStack() {
        onStackAction?()
    }

    @objc private func didTapDocumentMenu() {
        onDocumentMenuAction?()
    }
}

enum NativeDemoDocumentAssetLoader {
    static func url(named name: String, bundle: Bundle = Bundle(for: NativeDemoDocumentFaceView.self)) -> URL? {
        bundle.url(forResource: name, withExtension: nil, subdirectory: "NativeDemoDocuments") ??
            bundle.url(forResource: name, withExtension: nil)
    }

    static func image(named name: String, bundle: Bundle = Bundle(for: NativeDemoDocumentFaceView.self)) -> UIImage? {
        url(named: name, bundle: bundle).flatMap { UIImage(contentsOfFile: $0.path) }
    }
}

private extension UIView {
    func addPreparedSubview(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        addSubview(view)
    }

    func addPinnedSubview(_ view: UIView) {
        addPreparedSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: leadingAnchor),
            view.trailingAnchor.constraint(equalTo: trailingAnchor),
            view.topAnchor.constraint(equalTo: topAnchor),
            view.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

extension UIView {
    func hasAncestor<View: UIView>(of type: View.Type, stoppingAt stopView: UIView) -> Bool {
        var current: UIView? = self
        while let temp = current, temp !== stopView {
            if temp is View { return true }
            current = temp.superview
        }
        return false
    }
}

func nativeDemoFont(_ name: String, size: CGFloat, fallback: UIFont.Weight) -> UIFont {
    UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size, weight: fallback)
}

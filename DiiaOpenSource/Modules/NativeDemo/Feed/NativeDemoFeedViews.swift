import UIKit
import DiiaUIComponents

enum NativeDemoFeedImageResolver {
    static func url(named name: String?) -> URL? {
        guard let name else { return nil }
        let fileURL = URL(fileURLWithPath: name)
        return Bundle(for: NativeDemoFeedViewController.self).url(
            forResource: fileURL.deletingPathExtension().lastPathComponent,
            withExtension: fileURL.pathExtension,
            subdirectory: "NativeDemoFeed"
        )
    }

    static func image(named name: String?) -> UIImage {
        guard let url = url(named: name), let image = UIImage(contentsOfFile: url.path) else {
            return placeholder
        }
        return image
    }

    static func knownQuickActionArtwork(for itemID: String) -> NativeDemoFeedArtworkKind? {
        switch itemID {
        case "scanner": return .scanner
        case "military-bonds": return .militaryBonds
        case "offline": return .offline
        default: return nil
        }
    }

    static func quickActionImage(id itemID: String, named name: String?) -> UIImage {
        if let artwork = knownQuickActionArtwork(for: itemID) {
            return NativeDemoFeedArtworkRenderer.image(kind: artwork, size: CGSize(width: 32, height: 32))
        }
        guard let name else { return placeholder }
        if let image = UIImage(named: name, in: Bundle(for: NativeDemoFeedViewController.self), compatibleWith: nil) {
            return image
        }
        return DSImageNameResolver.instance.imageForCode(imageCode: name, placeholder: nil) ?? placeholder
    }

    private static let placeholder = NativeDemoFeedArtworkRenderer.image(
        kind: .placeholder,
        size: CGSize(width: 32, height: 32)
    )
}

enum NativeDemoFeedArtworkKind: Hashable {
    case scanner
    case militaryBonds
    case offline
    case invincibilityMotifs
    case placeholder
}

enum NativeDemoFeedArtworkPalette {
    static let white = UIColor(red: 1, green: 1, blue: 1, alpha: 1)
    static let blue = UIColor(red: 42.0 / 255.0, green: 109.0 / 255.0, blue: 232.0 / 255.0, alpha: 1)
    static let yellow = UIColor(red: 248.0 / 255.0, green: 218.0 / 255.0, blue: 55.0 / 255.0, alpha: 1)
    static let green = UIColor(red: 47.0 / 255.0, green: 139.0 / 255.0, blue: 92.0 / 255.0, alpha: 1)
    static let fixedColors = [white, blue, yellow, green]
}

final class NativeDemoFeedArtworkView: UIView {
    let kind: NativeDemoFeedArtworkKind

    init(kind: NativeDemoFeedArtworkKind) {
        self.kind = kind
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        NativeDemoFeedArtworkRenderer.draw(kind: kind, in: bounds, context: context)
    }
}

enum NativeDemoFeedArtworkRenderer {
    static func image(kind: NativeDemoFeedArtworkKind, size: CGSize) -> UIImage {
        guard size.width > 0, size.height > 0 else { return UIImage() }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            draw(kind: kind, in: CGRect(origin: .zero, size: size), context: renderer.cgContext)
        }.withRenderingMode(.alwaysOriginal)
    }

    static func draw(kind: NativeDemoFeedArtworkKind, in rect: CGRect, context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        context.setLineCap(.round)
        context.setLineJoin(.round)

        switch kind {
        case .scanner:
            drawScanner(in: rect, context: context)
        case .militaryBonds:
            drawTrident(in: rect, context: context)
        case .offline:
            drawOffline(in: rect, context: context)
        case .invincibilityMotifs:
            drawInvincibilityMotifs(in: rect, context: context)
        case .placeholder:
            drawPlaceholder(in: rect, context: context)
        }
    }

    private static func drawScanner(in rect: CGRect, context: CGContext) {
        let side = min(rect.width, rect.height)
        let origin = CGPoint(x: rect.midX - side / 2, y: rect.midY - side / 2)
        let inset = side * 0.18
        let arm = side * 0.22
        let minX = origin.x + inset
        let maxX = origin.x + side - inset
        let minY = origin.y + inset
        let maxY = origin.y + side - inset
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1.5, side * 0.075))
        context.beginPath()
        context.move(to: CGPoint(x: minX + arm, y: minY))
        context.addLine(to: CGPoint(x: minX, y: minY))
        context.addLine(to: CGPoint(x: minX, y: minY + arm))
        context.move(to: CGPoint(x: maxX - arm, y: minY))
        context.addLine(to: CGPoint(x: maxX, y: minY))
        context.addLine(to: CGPoint(x: maxX, y: minY + arm))
        context.move(to: CGPoint(x: minX, y: maxY - arm))
        context.addLine(to: CGPoint(x: minX, y: maxY))
        context.addLine(to: CGPoint(x: minX + arm, y: maxY))
        context.move(to: CGPoint(x: maxX, y: maxY - arm))
        context.addLine(to: CGPoint(x: maxX, y: maxY))
        context.addLine(to: CGPoint(x: maxX - arm, y: maxY))
        context.strokePath()
    }

    private static func drawTrident(in rect: CGRect, context: CGContext) {
        let side = min(rect.width, rect.height)
        let x = rect.midX - side / 2
        let y = rect.midY - side / 2
        func point(_ px: CGFloat, _ py: CGFloat) -> CGPoint {
            CGPoint(x: x + px * side, y: y + py * side)
        }
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1.4, side * 0.065))
        context.beginPath()
        context.move(to: point(0.5, 0.82))
        context.addLine(to: point(0.5, 0.20))
        context.move(to: point(0.5, 0.48))
        context.addLine(to: point(0.30, 0.33))
        context.addLine(to: point(0.30, 0.15))
        context.addLine(to: point(0.40, 0.29))
        context.addLine(to: point(0.5, 0.15))
        context.addLine(to: point(0.60, 0.29))
        context.addLine(to: point(0.70, 0.15))
        context.addLine(to: point(0.70, 0.33))
        context.addLine(to: point(0.5, 0.48))
        context.move(to: point(0.31, 0.54))
        context.addLine(to: point(0.5, 0.76))
        context.addLine(to: point(0.69, 0.54))
        context.strokePath()
    }

    private static func drawOffline(in rect: CGRect, context: CGContext) {
        let side = min(rect.width, rect.height)
        let x = rect.midX - side / 2
        let y = rect.midY - side / 2
        func point(_ px: CGFloat, _ py: CGFloat) -> CGPoint {
            CGPoint(x: x + px * side, y: y + py * side)
        }
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1.35, side * 0.06))
        context.beginPath()
        context.move(to: point(0.5, 0.28))
        context.addLine(to: point(0.5, 0.77))
        context.move(to: point(0.39, 0.77))
        context.addLine(to: point(0.61, 0.77))
        context.move(to: point(0.43, 0.64))
        context.addLine(to: point(0.57, 0.64))
        context.move(to: point(0.33, 0.53))
        context.addLine(to: point(0.23, 0.43))
        context.addLine(to: point(0.23, 0.33))
        context.move(to: point(0.67, 0.53))
        context.addLine(to: point(0.77, 0.43))
        context.addLine(to: point(0.77, 0.33))
        context.strokePath()
        context.setLineWidth(max(1.8, side * 0.085))
        context.beginPath()
        context.move(to: point(0.19, 0.17))
        context.addLine(to: point(0.81, 0.83))
        context.strokePath()
    }

    private static func drawInvincibilityMotifs(in rect: CGRect, context: CGContext) {
        let diameter = min(rect.height, rect.width / 3.4)
        let gap = diameter * 0.16
        let totalWidth = diameter * 3 + gap * 2
        let startX = rect.minX + (rect.width - totalWidth) / 2
        let y = rect.midY - diameter / 2
        let colors = [
            NativeDemoFeedArtworkPalette.blue,
            NativeDemoFeedArtworkPalette.yellow,
            NativeDemoFeedArtworkPalette.green
        ]
        for index in 0..<3 {
            let circle = CGRect(x: startX + CGFloat(index) * (diameter + gap), y: y, width: diameter, height: diameter)
            context.setFillColor(colors[index].cgColor)
            context.fillEllipse(in: circle)
            switch index {
            case 0: drawShelterGlyph(in: circle, context: context)
            case 1: drawLightningGlyph(in: circle, context: context)
            default: drawBankGlyph(in: circle, context: context)
            }
        }
    }

    private static func drawShelterGlyph(in circle: CGRect, context: CGContext) {
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1, circle.width * 0.10))
        context.strokeEllipse(in: circle.insetBy(dx: circle.width * 0.28, dy: circle.height * 0.24))
    }

    private static func drawLightningGlyph(in circle: CGRect, context: CGContext) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: circle.minX + circle.width * 0.54, y: circle.minY + circle.height * 0.16))
        path.addLine(to: CGPoint(x: circle.minX + circle.width * 0.30, y: circle.midY + circle.height * 0.04))
        path.addLine(to: CGPoint(x: circle.minX + circle.width * 0.49, y: circle.midY + circle.height * 0.04))
        path.addLine(to: CGPoint(x: circle.minX + circle.width * 0.43, y: circle.maxY - circle.height * 0.14))
        path.addLine(to: CGPoint(x: circle.minX + circle.width * 0.72, y: circle.midY - circle.height * 0.05))
        path.addLine(to: CGPoint(x: circle.minX + circle.width * 0.54, y: circle.midY - circle.height * 0.05))
        path.closeSubpath()
        context.addPath(path)
        context.setFillColor(UIColor.black.cgColor)
        context.fillPath()
    }

    private static func drawBankGlyph(in circle: CGRect, context: CGContext) {
        let inset = circle.width * 0.22
        let bounds = circle.insetBy(dx: inset, dy: inset)
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1, circle.width * 0.075))
        context.beginPath()
        context.move(to: CGPoint(x: bounds.minX, y: bounds.minY + bounds.height * 0.28))
        context.addLine(to: CGPoint(x: bounds.midX, y: bounds.minY))
        context.addLine(to: CGPoint(x: bounds.maxX, y: bounds.minY + bounds.height * 0.28))
        context.move(to: CGPoint(x: bounds.minX, y: bounds.maxY))
        context.addLine(to: CGPoint(x: bounds.maxX, y: bounds.maxY))
        for fraction in [CGFloat(0.18), 0.5, 0.82] {
            let columnX = bounds.minX + bounds.width * fraction
            context.move(to: CGPoint(x: columnX, y: bounds.minY + bounds.height * 0.34))
            context.addLine(to: CGPoint(x: columnX, y: bounds.maxY - bounds.height * 0.08))
        }
        context.strokePath()
    }

    private static func drawPlaceholder(in rect: CGRect, context: CGContext) {
        let box = rect.insetBy(dx: rect.width * 0.18, dy: rect.height * 0.22)
        context.setStrokeColor(NativeDemoFeedArtworkPalette.white.cgColor)
        context.setLineWidth(max(1.2, min(rect.width, rect.height) * 0.06))
        context.stroke(box)
        context.beginPath()
        context.move(to: CGPoint(x: box.minX + box.width * 0.12, y: box.maxY - box.height * 0.16))
        context.addLine(to: CGPoint(x: box.midX, y: box.midY))
        context.addLine(to: CGPoint(x: box.maxX - box.width * 0.10, y: box.maxY - box.height * 0.18))
        context.strokePath()
    }
}

final class NativeDemoFeedGreetingView: UIView {
    init(text: String) {
        super.init(frame: .zero)
        accessibilityIdentifier = "nativeDemo.feed.greeting"
        let label = NativeDemoFeedViewFactory.label(text: text, font: .systemFont(ofSize: 29, weight: .regular), lines: 1)
        addPinned(label)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedInvincibilityCardView: UIControl {
    init(item: NativeDemoFeedItem, action: @escaping () -> Void) {
        super.init(frame: .zero)
        accessibilityIdentifier = "nativeDemo.feed.invincibility"
        accessibilityLabel = item.label
        accessibilityTraits = .button
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        let title = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 24, weight: .regular), lines: 1)
        let body = NativeDemoFeedViewFactory.label(text: item.title ?? "", font: .systemFont(ofSize: 15, weight: .regular), lines: 3)
        let motifs = NativeDemoFeedArtworkView(kind: .invincibilityMotifs)
        motifs.translatesAutoresizingMaskIntoConstraints = false
        let arrow = NativeDemoFeedViewFactory.circleArrow()
        [title, body, motifs, arrow].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            title.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            title.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            body.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            body.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            motifs.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            motifs.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            motifs.widthAnchor.constraint(equalToConstant: 72),
            motifs.heightAnchor.constraint(equalToConstant: 24),
            arrow.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            arrow.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
        addAction(UIAction { _ in action() }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedQuickActionsView: UIView {
    init(items: [NativeDemoFeedItem], action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        accessibilityIdentifier = "nativeDemo.feed.quickActions"
        let row = UIStackView()
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor), row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.topAnchor.constraint(equalTo: topAnchor), row.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        items.forEach { row.addArrangedSubview(NativeDemoFeedQuickActionView(item: $0, action: action)) }
    }

    required init?(coder: NSCoder) { nil }
}

private final class NativeDemoFeedQuickActionView: UIControl {
    init(item: NativeDemoFeedItem, action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        accessibilityLabel = item.label
        accessibilityTraits = .button
        let tile = UIView()
        tile.translatesAutoresizingMaskIntoConstraints = false
        tile.backgroundColor = .black
        tile.layer.cornerRadius = 17
        let icon: UIView
        if let artwork = NativeDemoFeedImageResolver.knownQuickActionArtwork(for: item.id) {
            icon = NativeDemoFeedArtworkView(kind: artwork)
        } else {
            let imageView = UIImageView(image: NativeDemoFeedImageResolver.quickActionImage(id: item.id, named: item.imageName))
            imageView.contentMode = .scaleAspectFit
            icon = imageView
        }
        icon.translatesAutoresizingMaskIntoConstraints = false
        let label = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 14, weight: .regular), lines: 2)
        label.textAlignment = .center
        [tile, icon, label].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            tile.topAnchor.constraint(equalTo: topAnchor), tile.centerXAnchor.constraint(equalTo: centerXAnchor),
            tile.widthAnchor.constraint(equalToConstant: 53), tile.heightAnchor.constraint(equalToConstant: 53),
            icon.centerXAnchor.constraint(equalTo: tile.centerXAnchor), icon.centerYAnchor.constraint(equalTo: tile.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 27), icon.heightAnchor.constraint(equalToConstant: 27),
            label.topAnchor.constraint(equalTo: tile.bottomAnchor, constant: 7),
            label.leadingAnchor.constraint(equalTo: leadingAnchor), label.trailingAnchor.constraint(equalTo: trailingAnchor),
            label.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor)
        ])
        addAction(UIAction { _ in action(item.id) }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedDroneBannerView: UIControl {
    init(item: NativeDemoFeedItem, imageURL: URL?, action: @escaping () -> Void) {
        super.init(frame: .zero)
        accessibilityIdentifier = "nativeDemo.feed.droneBanner"
        accessibilityLabel = item.title ?? item.label
        accessibilityTraits = .button
        layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        clipsToBounds = true
        let image = UIImageView(image: imageURL.flatMap { UIImage(contentsOfFile: $0.path) } ?? NativeDemoFeedImageResolver.image(named: nil))
        image.translatesAutoresizingMaskIntoConstraints = false
        image.contentMode = .scaleAspectFill
        let strip = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        strip.translatesAutoresizingMaskIntoConstraints = false
        let label = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 16, weight: .medium), lines: 1)
        label.textColor = .white
        let arrow = NativeDemoFeedViewFactory.circleArrow()
        [image, strip].forEach { addSubview($0) }
        strip.contentView.addSubview(label)
        strip.contentView.addSubview(arrow)
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: leadingAnchor), image.trailingAnchor.constraint(equalTo: trailingAnchor),
            image.topAnchor.constraint(equalTo: topAnchor), image.bottomAnchor.constraint(equalTo: bottomAnchor),
            strip.leadingAnchor.constraint(equalTo: leadingAnchor), strip.trailingAnchor.constraint(equalTo: trailingAnchor),
            strip.bottomAnchor.constraint(equalTo: bottomAnchor), strip.heightAnchor.constraint(equalToConstant: 52),
            label.leadingAnchor.constraint(equalTo: strip.contentView.leadingAnchor, constant: 16), label.centerYAnchor.constraint(equalTo: strip.contentView.centerYAnchor),
            arrow.trailingAnchor.constraint(equalTo: strip.contentView.trailingAnchor, constant: -16), arrow.centerYAnchor.constraint(equalTo: strip.contentView.centerYAnchor)
        ])
        addAction(UIAction { _ in action() }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedHeadingView: UIView {
    init(text: String) {
        super.init(frame: .zero)
        let label = NativeDemoFeedViewFactory.label(text: text, font: .systemFont(ofSize: 17, weight: .regular), lines: 1)
        addPinned(label)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedNewsCarouselView: UIView {
    init(items: [NativeDemoFeedItem], imageURLs: [URL?], action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        accessibilityIdentifier = "nativeDemo.feed.news"
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsHorizontalScrollIndicator = false
        scroll.alwaysBounceHorizontal = true
        let cards = UIStackView()
        cards.axis = .horizontal
        cards.spacing = 12
        cards.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scroll)
        scroll.addSubview(cards)
        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: leadingAnchor), scroll.trailingAnchor.constraint(equalTo: trailingAnchor),
            scroll.topAnchor.constraint(equalTo: topAnchor), scroll.bottomAnchor.constraint(equalTo: bottomAnchor),
            cards.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor), cards.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            cards.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor), cards.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            cards.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor)
        ])
        zip(items, imageURLs).forEach { item, url in
            let card = NativeDemoFeedNewsCardView(item: item, imageURL: url, action: action)
            card.widthAnchor.constraint(equalToConstant: 258).isActive = true
            cards.addArrangedSubview(card)
        }
    }

    required init?(coder: NSCoder) { nil }
}

private final class NativeDemoFeedNewsCardView: UIControl {
    init(item: NativeDemoFeedItem, imageURL: URL?, action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(0.9)
        layer.cornerRadius = 18
        clipsToBounds = true
        accessibilityLabel = item.title
        accessibilityTraits = .button
        let image = UIImageView(image: imageURL.flatMap { UIImage(contentsOfFile: $0.path) } ?? NativeDemoFeedImageResolver.image(named: nil))
        image.translatesAutoresizingMaskIntoConstraints = false
        image.contentMode = .scaleAspectFill
        let date = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 12, weight: .regular), lines: 1)
        date.textColor = UIColor.black.withAlphaComponent(0.6)
        let title = NativeDemoFeedViewFactory.label(text: item.title ?? "", font: .systemFont(ofSize: 15, weight: .medium), lines: 3)
        [image, date, title].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: leadingAnchor), image.trailingAnchor.constraint(equalTo: trailingAnchor), image.topAnchor.constraint(equalTo: topAnchor), image.heightAnchor.constraint(equalToConstant: 104),
            date.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 10), date.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12), date.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            title.topAnchor.constraint(equalTo: date.bottomAnchor, constant: 5), title.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12), title.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12), title.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -10)
        ])
        addAction(UIAction { _ in action(item.id) }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedServicesView: UIView {
    init(items: [NativeDemoFeedItem], action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        let rows = UIStackView()
        rows.axis = .vertical
        rows.distribution = .fillEqually
        rows.translatesAutoresizingMaskIntoConstraints = false
        addPinned(rows)
        items.forEach { rows.addArrangedSubview(NativeDemoFeedServiceRow(item: $0, action: action)) }
    }

    required init?(coder: NSCoder) { nil }
}

private final class NativeDemoFeedServiceRow: UIControl {
    init(item: NativeDemoFeedItem, action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        accessibilityLabel = item.label
        accessibilityTraits = .button
        let title = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 16, weight: .regular), lines: 2)
        let arrow = NativeDemoFeedViewFactory.circleArrow()
        let divider = UIView()
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.12)
        [title, arrow, divider].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: leadingAnchor), title.centerYAnchor.constraint(equalTo: centerYAnchor), title.trailingAnchor.constraint(equalTo: arrow.leadingAnchor, constant: -12),
            arrow.trailingAnchor.constraint(equalTo: trailingAnchor), arrow.centerYAnchor.constraint(equalTo: centerYAnchor),
            divider.leadingAnchor.constraint(equalTo: leadingAnchor), divider.trailingAnchor.constraint(equalTo: trailingAnchor), divider.bottomAnchor.constraint(equalTo: bottomAnchor), divider.heightAnchor.constraint(equalToConstant: 1)
        ])
        addAction(UIAction { _ in action(item.id) }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

final class NativeDemoFeedNotificationsView: UIView {
    init(items: [NativeDemoFeedItem], action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        let rows = UIStackView()
        rows.axis = .vertical
        rows.spacing = 10
        rows.translatesAutoresizingMaskIntoConstraints = false
        addPinned(rows)
        items.forEach { rows.addArrangedSubview(NativeDemoFeedNotificationRow(item: $0, action: action)) }
    }

    required init?(coder: NSCoder) { nil }
}

private final class NativeDemoFeedNotificationRow: UIControl {
    init(item: NativeDemoFeedItem, action: @escaping (String) -> Void) {
        super.init(frame: .zero)
        accessibilityLabel = item.title ?? item.label
        accessibilityTraits = .button
        backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(0.78)
        layer.cornerRadius = 16
        let label = NativeDemoFeedViewFactory.label(text: item.label, font: .systemFont(ofSize: 15, weight: .medium), lines: 1)
        let body = NativeDemoFeedViewFactory.label(text: item.title ?? "", font: .systemFont(ofSize: 13, weight: .regular), lines: 2)
        [label, body].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 12), label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14), label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            body.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4), body.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14), body.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14), body.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -12)
        ])
        addAction(UIAction { _ in action(item.id) }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }
}

private enum NativeDemoFeedViewFactory {
    static func label(text: String, font: UIFont, lines: Int) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = font
        label.textColor = .black
        label.numberOfLines = lines
        label.lineBreakMode = .byTruncatingTail
        return label
    }

    static func circleArrow() -> UIImageView {
        let image = UIImageView(image: UIImage(systemName: "arrow.right"))
        image.translatesAutoresizingMaskIntoConstraints = false
        image.backgroundColor = .black
        image.tintColor = .white
        image.contentMode = .center
        image.layer.cornerRadius = 13
        image.clipsToBounds = true
        NSLayoutConstraint.activate([
            image.widthAnchor.constraint(equalToConstant: 26), image.heightAnchor.constraint(equalToConstant: 26)
        ])
        return image
    }
}

private extension UIView {
    func addPinned(_ child: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        addSubview(child)
        NSLayoutConstraint.activate([
            child.leadingAnchor.constraint(equalTo: leadingAnchor), child.trailingAnchor.constraint(equalTo: trailingAnchor),
            child.topAnchor.constraint(equalTo: topAnchor), child.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

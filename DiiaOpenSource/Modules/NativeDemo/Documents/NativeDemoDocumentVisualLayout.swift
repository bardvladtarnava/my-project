import UIKit

/// Width-scaled geometry shared by every native-demo document surface.
struct NativeDemoDocumentVisualLayout {
    let canvasWidth: CGFloat

    init(canvasWidth: CGFloat) {
        self.canvasWidth = canvasWidth > 0 ? canvasWidth : NativeDemoVisualStyle.referenceCanvas.width
    }

    private func scaled(_ value: CGFloat) -> CGFloat {
        NativeDemoVisualStyle.scale(value, for: canvasWidth)
    }

    // MARK: - Carousel and paging

    var cardSize: CGSize { CGSize(width: scaled(326), height: scaled(464)) }
    var cardCornerRadius: CGFloat { scaled(20) }
    var carouselHorizontalMargin: CGFloat { scaled(32) }
    var carouselInterCardSpacing: CGFloat { scaled(14) }
    var carouselTopInset: CGFloat { scaled(119) }
    var pageControlTop: CGFloat { scaled(595) }
    var pageControlHeight: CGFloat { scaled(32) }

    func carouselCardFrame(at index: Int) -> CGRect {
        CGRect(
            x: carouselHorizontalMargin + CGFloat(index) * (cardSize.width + carouselInterCardSpacing),
            y: carouselTopInset,
            width: cardSize.width,
            height: cardSize.height
        )
    }

    var carouselVisiblePeek: CGFloat {
        max(0, canvasWidth - carouselCardFrame(at: 1).minX)
    }

    // MARK: - Document face

    var faceHorizontalInset: CGFloat { scaled(18) }
    var faceTitleTop: CGFloat { scaled(26) }
    var faceTitleHeight: CGFloat { scaled(58) }
    var portraitTop: CGFloat { scaled(96) }
    var portraitSize: CGSize { CGSize(width: scaled(139), height: scaled(185)) }
    var detailsLeading: CGFloat { scaled(181) }
    var detailsSize: CGSize { CGSize(width: scaled(127), height: scaled(185)) }
    var detailLabelHeight: CGFloat { scaled(40) }
    var detailValueHeight: CGFloat { scaled(24) }
    var birthValueTop: CGFloat { scaled(42) }
    var numberLabelTop: CGFloat { scaled(78) }
    var numberValueTop: CGFloat { scaled(102) }
    var categoryLabelTop: CGFloat { scaled(136) }
    var categoryValueTop: CGFloat { scaled(160) }
    var tickerTop: CGFloat { scaled(305) }
    var tickerHeight: CGFloat { scaled(32) }
    var holderTop: CGFloat { scaled(363) }
    var holderHeight: CGFloat { scaled(77) }
    var holderControlSpacing: CGFloat { scaled(12) }
    var stackButtonSize: CGFloat { scaled(32) }
    var stackHitTarget: CGFloat { max(44, scaled(44)) }
    var stackHitTargetOverflow: CGFloat { max(0, stackHitTarget - stackButtonSize) }
    var hittableHolderTop: CGFloat { holderTop - stackHitTargetOverflow }
    var hittableHolderHeight: CGFloat { holderHeight + stackHitTargetOverflow }
    var menuHitTarget: CGFloat { max(44, scaled(44)) }
    var menuVisualSize: CGFloat { scaled(32) }

    var titleFontSize: CGFloat { scaled(20) }
    var ownerFontSize: CGFloat { scaled(19) }
    var detailFontSize: CGFloat { scaled(14) }
    var tickerFontSize: CGFloat { scaled(13) }
    var stackFontSize: CGFloat { scaled(14) }
    var menuFontSize: CGFloat { scaled(18) }

    // MARK: - QR reverse face

    var qrImageSize: CGFloat { scaled(224) }
    var qrImageCenterYOffset: CGFloat { scaled(-14) }
    var qrCaptionSpacing: CGFloat { scaled(16) }
    var qrCaptionHorizontalInset: CGFloat { scaled(20) }
    var qrErrorCenterYOffset: CGFloat { scaled(-18) }
    var qrErrorHorizontalInset: CGFloat { scaled(32) }
    var qrRetrySpacing: CGFloat { scaled(16) }
    var qrCaptionFontSize: CGFloat { scaled(14) }
    var qrErrorFontSize: CGFloat { scaled(16) }

    // MARK: - Management page

    var managementTopInset: CGFloat { scaled(10) }
    var managementTopCardSize: CGSize { CGSize(width: scaled(326), height: scaled(206)) }
    var managementBottomCardSize: CGSize { CGSize(width: scaled(326), height: scaled(228)) }
    var managementCardSpacing: CGFloat { scaled(10) }
    var managementIconPointSize: CGFloat { scaled(32) }
    var managementImagePadding: CGFloat { scaled(14) }
    var managementFontSize: CGFloat { scaled(18) }
    var actionSheetHorizontalInset: CGFloat { scaled(24) }
    var actionSheetTopInset: CGFloat { scaled(32) }
    var actionSheetTitleFontSize: CGFloat { scaled(20) }

    var managementTopCardFrame: CGRect {
        CGRect(origin: CGPoint(x: 0, y: managementTopInset), size: managementTopCardSize)
    }

    var managementBottomCardFrame: CGRect {
        CGRect(
            x: 0,
            y: managementTopCardFrame.maxY + managementCardSpacing,
            width: managementBottomCardSize.width,
            height: managementBottomCardSize.height
        )
    }

    // MARK: - Reorder screen

    var orderHorizontalInset: CGFloat { scaled(16) }
    var orderTopInset: CGFloat { scaled(8) }
    var orderBottomInset: CGFloat { scaled(24) }
    var orderRowSpacing: CGFloat { scaled(8) }
    var orderRowHeight: CGFloat { scaled(88) }
    var orderCellInset: CGFloat { scaled(16) }
    var orderTextSpacing: CGFloat { scaled(4) }
    var orderGripSize: CGFloat { scaled(24) }
    var orderTitleFontSize: CGFloat { scaled(17) }
    var orderDetailFontSize: CGFloat { scaled(14) }
}

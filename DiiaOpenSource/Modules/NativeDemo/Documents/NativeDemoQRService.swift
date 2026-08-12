import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

final class NativeDemoQRService {
    typealias ImageRenderer = (String, CGSize) -> UIImage?

    private let context = CIContext()
    private let imageRenderer: ImageRenderer?

    init(imageRenderer: ImageRenderer? = nil) {
        self.imageRenderer = imageRenderer
    }

    func makePayload(for document: NativeDemoDocument) -> String {
        let type = document.id == "driver-license" ? "driver-license" : ""
        return "https://diia.app/documents/\(type)/\(document.documentId)/share/\(makeToken())"
    }

    func makeImage(payload: String, size: CGSize) -> UIImage? {
        if let imageRenderer {
            return imageRenderer(payload, size)
        }
        return renderImage(payload: payload, size: size)
    }

    private func renderImage(payload: String, size: CGSize) -> UIImage? {
        guard size.width > 0, size.height > 0 else { return nil }

        let filter = CIFilter.qrCodeGenerator()
        filter.correctionLevel = "H"
        filter.message = Data(payload.utf8)
        guard let output = filter.outputImage else { return nil }

        guard let cgImage = context.createCGImage(output, from: output.extent.integral) else { return nil }
        let moduleScale = max(1, floor(min(size.width / output.extent.width, size.height / output.extent.height)))
        let renderedSize = CGSize(width: floor(size.width), height: floor(size.height))
        let codeSize = CGSize(width: output.extent.width * moduleScale, height: output.extent.height * moduleScale)
        let origin = CGPoint(
            x: floor((renderedSize.width - codeSize.width) / 2),
            y: floor((renderedSize.height - codeSize.height) / 2)
        )
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: renderedSize, format: format).image { rendererContext in
            rendererContext.cgContext.setFillColor(UIColor.white.cgColor)
            rendererContext.cgContext.fill(CGRect(origin: .zero, size: renderedSize))
            rendererContext.cgContext.interpolationQuality = .none
            rendererContext.cgContext.draw(cgImage, in: CGRect(origin: origin, size: codeSize))
        }
    }

    private func makeToken() -> String {
        UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased() +
            UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }
}

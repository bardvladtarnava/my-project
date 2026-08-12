import CoreGraphics
import CoreImage
import Foundation
import UIKit

struct NativeDemoPixelDimensions: Codable, Equatable, CustomStringConvertible {
    let width: Int
    let height: Int

    var description: String { "\(width)x\(height)" }
}

struct NativeDemoPixelRect: Codable, Equatable {
    let x: Int
    let y: Int
    let width: Int
    let height: Int

    var cgRect: CGRect {
        CGRect(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height))
    }
}

struct NativeDemoReferenceManifest: Codable, Equatable {
    let schemaVersion: Int
    let referenceCanvas: NativeDemoPixelDimensions
    let comparisonContentSize: NativeDemoPixelDimensions
    let references: [NativeDemoReferenceSpec]
}

struct NativeDemoReferenceSpec: Codable, Equatable {
    let id: String
    let baselinePath: String
    let maskPath: String
    let referenceContentRect: NativeDemoPixelRect
}

struct NativeDemoSnapshotTransform: Equatable {
    let sourceRect: NativeDemoPixelRect
    let outputSize: NativeDemoPixelDimensions

    static func actual(
        sourceBounds: CGRect,
        safeAreaInsets: UIEdgeInsets,
        outputSize: NativeDemoPixelDimensions
    ) -> NativeDemoSnapshotTransform? {
        let sourceWidth = Int(sourceBounds.width.rounded(.down))
        let sourceHeight = Int(sourceBounds.height.rounded(.down))
        let safeAreaTop = Int(max(0, safeAreaInsets.top).rounded(.up))
        guard sourceWidth > 0,
              sourceHeight > safeAreaTop,
              outputSize.width > 0,
              outputSize.height > 0 else {
            return nil
        }
        return NativeDemoSnapshotTransform(
            sourceRect: NativeDemoPixelRect(
                x: 0,
                y: safeAreaTop,
                width: sourceWidth,
                height: sourceHeight - safeAreaTop
            ),
            outputSize: outputSize
        )
    }

    static func reference(
        spec: NativeDemoReferenceSpec,
        sourceSize: NativeDemoPixelDimensions,
        outputSize: NativeDemoPixelDimensions
    ) -> NativeDemoSnapshotTransform? {
        let rect = spec.referenceContentRect
        guard rect.x >= 0,
              rect.y >= 0,
              rect.width > 0,
              rect.height > 0,
              rect.x + rect.width <= sourceSize.width,
              rect.y + rect.height <= sourceSize.height,
              outputSize.width > 0,
              outputSize.height > 0 else {
            return nil
        }
        return NativeDemoSnapshotTransform(sourceRect: rect, outputSize: outputSize)
    }
}

enum NativeDemoPixelDiffError: Error, Equatable, CustomStringConvertible {
    case actualNormalizationFailed
    case referenceNormalizationFailed
    case maskNormalizationFailed
    case dimensionMismatch(
        actual: NativeDemoPixelDimensions,
        reference: NativeDemoPixelDimensions,
        mask: NativeDemoPixelDimensions
    )
    case maskExcludesAllPixels

    var description: String {
        switch self {
        case .actualNormalizationFailed:
            return "actual image could not be normalized to sRGB RGBA8"
        case .referenceNormalizationFailed:
            return "reference image could not be normalized to sRGB RGBA8"
        case .maskNormalizationFailed:
            return "mask image could not be normalized to sRGB RGBA8"
        case let .dimensionMismatch(actual, reference, mask):
            return "dimension mismatch (actual: \(actual), reference: \(reference), mask: \(mask))"
        case .maskExcludesAllPixels:
            return "mask excludes every pixel"
        }
    }
}

struct NativeDemoPixelDiffResult {
    let changedPixelCount: Int
    let comparedPixelCount: Int
    let changedFraction: Double
    let heatmap: UIImage?
    let error: NativeDemoPixelDiffError?
}

enum NativeDemoPixelDiff {
    /// A normalized pixel changes when any sRGB RGBA8 channel differs by more than 3/255.
    static let defaultPerChannelTolerance: UInt8 = 3

    /// Mask pixels with at least 50% alpha and 50% sRGB luminance participate; black/transparent pixels do not.
    private static let maskParticipationThreshold = 128
    private static let rgbaBytesPerPixel = 4
    private static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    fileprivate static let ciContext = CIContext(options: nil)
    private static let bitmapInfo = CGBitmapInfo(rawValue:
        CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
    )

    static func prepareForComparison(
        _ image: UIImage,
        crop: NativeDemoPixelRect,
        outputSize: NativeDemoPixelDimensions,
        interpolationQuality: CGInterpolationQuality = .high
    ) -> UIImage? {
        guard crop.x >= 0,
              crop.y >= 0,
              crop.width > 0,
              crop.height > 0,
              outputSize.width > 0,
              outputSize.height > 0,
              let source = NativeDemoPixelImage.normalizedCGImage(for: image),
              crop.x + crop.width <= source.width,
              crop.y + crop.height <= source.height,
              let cropped = source.cropping(to: crop.cgRect) else {
            return nil
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(
            size: CGSize(width: CGFloat(outputSize.width), height: CGFloat(outputSize.height)),
            format: format
        ).image { renderer in
            renderer.cgContext.interpolationQuality = interpolationQuality
            UIImage(cgImage: cropped, scale: 1, orientation: .up).draw(in: CGRect(
                x: 0,
                y: 0,
                width: CGFloat(outputSize.width),
                height: CGFloat(outputSize.height)
            ))
        }
    }

    static func compare(
        actual: UIImage,
        reference: UIImage,
        mask: UIImage,
        perChannelTolerance: UInt8 = defaultPerChannelTolerance
    ) -> NativeDemoPixelDiffResult {
        guard let actualPixels = normalize(actual) else {
            return failure(.actualNormalizationFailed)
        }
        guard let referencePixels = normalize(reference) else {
            return failure(.referenceNormalizationFailed)
        }
        guard let maskPixels = normalize(mask) else {
            return failure(.maskNormalizationFailed)
        }

        guard actualPixels.dimensions == referencePixels.dimensions,
              actualPixels.dimensions == maskPixels.dimensions else {
            return failure(.dimensionMismatch(
                actual: actualPixels.dimensions,
                reference: referencePixels.dimensions,
                mask: maskPixels.dimensions
            ))
        }

        var changedPixelCount = 0
        var comparedPixelCount = 0
        var heatmapBytes = [UInt8](
            repeating: 0,
            count: actualPixels.dimensions.width * actualPixels.dimensions.height * rgbaBytesPerPixel
        )
        let tolerance = Int(perChannelTolerance)

        for offset in stride(from: 0, to: actualPixels.bytes.count, by: rgbaBytesPerPixel) {
            let maskAlpha = Int(maskPixels.bytes[offset + 3])
            let maskLuminance = luminance(
                red: maskPixels.bytes[offset],
                green: maskPixels.bytes[offset + 1],
                blue: maskPixels.bytes[offset + 2]
            )
            guard maskAlpha >= maskParticipationThreshold,
                  maskLuminance >= maskParticipationThreshold else {
                writeHeatmapPixel(red: 0, green: 0, blue: 0, at: offset, into: &heatmapBytes)
                continue
            }

            comparedPixelCount += 1
            let isChanged = (0..<rgbaBytesPerPixel).contains { channel in
                abs(Int(actualPixels.bytes[offset + channel]) - Int(referencePixels.bytes[offset + channel])) > tolerance
            }
            if isChanged {
                changedPixelCount += 1
                writeHeatmapPixel(red: 255, green: 0, blue: 0, at: offset, into: &heatmapBytes)
            } else {
                let context = UInt8(luminance(
                    red: referencePixels.bytes[offset],
                    green: referencePixels.bytes[offset + 1],
                    blue: referencePixels.bytes[offset + 2]
                ) / 3)
                writeHeatmapPixel(red: context, green: context, blue: context, at: offset, into: &heatmapBytes)
            }
        }

        guard comparedPixelCount > 0 else {
            return failure(.maskExcludesAllPixels)
        }

        return NativeDemoPixelDiffResult(
            changedPixelCount: changedPixelCount,
            comparedPixelCount: comparedPixelCount,
            changedFraction: Double(changedPixelCount) / Double(comparedPixelCount),
            heatmap: image(bytes: heatmapBytes, dimensions: actualPixels.dimensions),
            error: nil
        )
    }

    private static func failure(_ error: NativeDemoPixelDiffError) -> NativeDemoPixelDiffResult {
        NativeDemoPixelDiffResult(
            changedPixelCount: 0,
            comparedPixelCount: 0,
            changedFraction: 1,
            heatmap: nil,
            error: error
        )
    }

    private static func normalize(_ image: UIImage) -> PixelBuffer? {
        guard let source = NativeDemoPixelImage.normalizedCGImage(for: image),
              source.width > 0,
              source.height > 0 else {
            return nil
        }
        let dimensions = NativeDemoPixelDimensions(width: source.width, height: source.height)
        var bytes = [UInt8](
            repeating: 0,
            count: dimensions.width * dimensions.height * rgbaBytesPerPixel
        )
        let didDraw = bytes.withUnsafeMutableBytes { storage -> Bool in
            guard let context = CGContext(
                data: storage.baseAddress,
                width: dimensions.width,
                height: dimensions.height,
                bitsPerComponent: 8,
                bytesPerRow: dimensions.width * rgbaBytesPerPixel,
                space: colorSpace,
                bitmapInfo: bitmapInfo.rawValue
            ) else {
                return false
            }
            context.setBlendMode(.copy)
            context.interpolationQuality = .none
            context.draw(source, in: CGRect(
                x: 0,
                y: 0,
                width: CGFloat(dimensions.width),
                height: CGFloat(dimensions.height)
            ))
            return true
        }
        return didDraw ? PixelBuffer(dimensions: dimensions, bytes: bytes) : nil
    }

}

private enum NativeDemoPixelImage {
    static func normalizedCGImage(for image: UIImage) -> CGImage? {
        let underlyingImage: CGImage?
        if let cgImage = image.cgImage {
            underlyingImage = cgImage
        } else if let ciImage = image.ciImage {
            underlyingImage = NativeDemoPixelDiff.ciContext.createCGImage(ciImage, from: ciImage.extent)
        } else {
            underlyingImage = nil
        }
        guard let underlyingImage else { return nil }
        guard image.imageOrientation != .up else { return underlyingImage }

        let swapsAxes: Bool
        switch image.imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            swapsAxes = true
        default:
            swapsAxes = false
        }
        let pixelSize = CGSize(
            width: CGFloat(swapsAxes ? underlyingImage.height : underlyingImage.width),
            height: CGFloat(swapsAxes ? underlyingImage.width : underlyingImage.height)
        )
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: pixelSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: pixelSize))
        }.cgImage
    }

}

private extension NativeDemoPixelDiff {
    static func image(bytes: [UInt8], dimensions: NativeDemoPixelDimensions) -> UIImage? {
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let cgImage = CGImage(
                width: dimensions.width,
                height: dimensions.height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: dimensions.width * rgbaBytesPerPixel,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
              ) else {
            return nil
        }
        return UIImage(cgImage: cgImage, scale: 1, orientation: .up)
    }

    static func luminance(red: UInt8, green: UInt8, blue: UInt8) -> Int {
        // Integer sRGB luma weights sum to 256, avoiding floating-point/platform drift.
        (54 * Int(red) + 183 * Int(green) + 19 * Int(blue)) / 256
    }

    static func writeHeatmapPixel(
        red: UInt8,
        green: UInt8,
        blue: UInt8,
        at offset: Int,
        into bytes: inout [UInt8]
    ) {
        bytes[offset] = red
        bytes[offset + 1] = green
        bytes[offset + 2] = blue
        bytes[offset + 3] = 255
    }
}

private struct PixelBuffer {
    let dimensions: NativeDemoPixelDimensions
    let bytes: [UInt8]
}

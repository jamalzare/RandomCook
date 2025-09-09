//
//  ImageResize.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import UIKit
import ImageIO
import MobileCoreServices
import AVFoundation

enum ImageResize {
    /// Downscale & compress arbitrary image Data to a target max dimension and JPEG quality.
    /// - Parameters:
    ///   - data: source image data (any format)
    ///   - maxDimension: the maximum width/height of the output (keeping aspect ratio)
    ///   - quality: JPEG compression quality (0.0–1.0)
    /// - Returns: compressed JPEG data (or original data if downscale isn't needed)
    static func downscaleJPEG(
        _ data: Data,
        maxDimension: CGFloat = 1024,
        quality: CGFloat = 0.8
    ) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }

        // If already small enough, still compress to JPEG to keep size predictable
        let scale = min(1, maxDimension / max(size.width, size.height))
        let targetSize = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))

        // Draw into a new context to ensure orientation is normalized
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        format.scale = 1  // we want pixel-exact sizes, not multiplied by device scale

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let downscaled = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return downscaled.jpegData(compressionQuality: quality)
    }

    /// Optional: HEIC output (smaller than JPEG on most photos). iOS 11+.
    static func downscaleHEIC(
        _ data: Data,
        maxDimension: CGFloat = 1024,
        quality: CGFloat = 0.8
    ) -> Data? {
        guard let image = UIImage(data: data), let cgImage = image.cgImage else { return nil }

        // Compute target size
        let size = image.size
        let scale = min(1, maxDimension / max(size.width, size.height))
        let targetSize = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))

        // Build a context and draw to ensure orientation correct + scaling
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: Int(targetSize.width),
            height: Int(targetSize.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.interpolationQuality = .high
        ctx.draw(cgImage, in: CGRect(origin: .zero, size: targetSize))
        guard let scaledCG = ctx.makeImage() else { return nil }

        // Encode HEIC
        let dataOut = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(dataOut, AVFileType.heic as CFString, 1, nil) else {
            return nil
        }
        let props: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(dest, scaledCG, props as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return dataOut as Data
    }
}

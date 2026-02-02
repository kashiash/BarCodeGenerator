//
//  BarcodeImageGenerator.swift
//  BarCodeGenerator
//
//  Created by Jacek Kosiński on 02/02/2026.
//

import UIKit
import CoreImage

enum BarcodeImageGenerator {

    private static let scaleFactor: Int = 8
    /// Strefa spokoju (quiet zone) – biały margines wymagany przez skanery 2D (Aztec, QR).
    private static let quietZonePadding: CGFloat = 12

    static func image(for type: BarcodeType, payload: String) -> UIImage? {
        guard let data = payload.data(using: .utf8) else { return nil }
        let rawImage: CIImage?
        switch type {
        case .code128:
            rawImage = code128Image(data: data)
        case .qrCode:
            rawImage = qrCodeImage(data: data)
        case .aztec:
            rawImage = aztecImage(data: data)
        }
        guard let output = rawImage else { return nil }
        let withPadding = addWhitePadding(to: output, padding: quietZonePadding)
        return renderWithNearestNeighbor(withPadding, scale: scaleFactor)
    }

    /// Dodaje biały margines (quiet zone) wokół kodu – konieczny do poprawnego odczytu Aztec/QR.
    private static func addWhitePadding(to image: CIImage, padding: CGFloat) -> CIImage {
        let e = image.extent
        let paddedRect = CGRect(
            x: 0,
            y: 0,
            width: e.width + 2 * padding,
            height: e.height + 2 * padding
        )
        let white = CIImage(color: CIColor.white).cropped(to: paddedRect)
        let translated = image.transformed(by: CGAffineTransform(translationX: padding, y: padding))
        guard let composite = CIFilter(
            name: "CISourceOverCompositing",
            parameters: [
                "inputBackgroundImage": white,
                "inputImage": translated
            ]
        )?.outputImage else { return image }
        return composite.cropped(to: paddedRect)
    }

    /// Skaluje obraz całkowitoliczbowo z interpolacją nearest-neighbor (ostre krawędzie dla kodów).
    private static func renderWithNearestNeighbor(_ image: CIImage, scale: Int) -> UIImage? {
        let s = CGFloat(scale)
        let scaledExtent = image.extent.applying(CGAffineTransform(scaleX: s, y: s))
        let w = Int(scaledExtent.width)
        let h = Int(scaledExtent.height)
        guard w > 0, h > 0 else { return nil }
        let context = CIContext(options: [.useSoftwareRenderer: false])
        guard let small = context.createCGImage(image, from: image.extent) else { return nil }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        ctx.fill(CGRect(origin: .zero, size: CGSize(width: w, height: h)))
        ctx.interpolationQuality = .none
        ctx.draw(small, in: CGRect(origin: .zero, size: CGSize(width: w, height: h)))
        guard let scaledCG = ctx.makeImage() else { return nil }
        return UIImage(cgImage: scaledCG)
    }

    private static func code128Image(data: Data) -> CIImage? {
        guard let filter = CIFilter(name: "CICode128BarcodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        return filter.outputImage
    }

    private static func qrCodeImage(data: Data) -> CIImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        return filter.outputImage
    }

    private static func aztecImage(data: Data) -> CIImage? {
        guard let filter = CIFilter(name: "CIAztecCodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        return filter.outputImage
    }
}

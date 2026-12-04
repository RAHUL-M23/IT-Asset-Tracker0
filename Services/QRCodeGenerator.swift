import UIKit
import CoreImage.CIFilterBuiltins

/// Generates crisp QR code images using Core Image (cached per payload).
enum QRCodeGenerator {
    private static let cache = NSCache<NSString, UIImage>()
    private static let context = CIContext()

    static func image(for payload: String) -> UIImage? {
        let key = payload as NSString
        if let cached = cache.object(forKey: key) { return cached }

        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(payload.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }

        let scaled = output.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        let image = UIImage(cgImage: cgImage)
        cache.setObject(image, forKey: key)
        return image
    }
}

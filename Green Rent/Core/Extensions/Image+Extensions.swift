//
//  Image+Extensions.swift
//  GreenRent
//
//  Image extensions for loading, caching, and utilities
//

import SwiftUI
import UIKit

extension Image {
    
    // MARK: - System Icons
    
    /// Common system icons used throughout the app
    enum SystemIcon: String {
        // Navigation
        case home = "house.fill"
        case search = "magnifyingglass"
        case add = "plus.circle.fill"
        case messages = "message.fill"
        case profile = "person.fill"
        
        // Actions
        case edit = "pencil"
        case delete = "trash"
        case share = "square.and.arrow.up"
        case bookmark = "bookmark"
        case bookmarkFilled = "bookmark.fill"
        case heart = "heart"
        case heartFilled = "heart.fill"
        case camera = "camera.fill"
        case gallery = "photo.on.rectangle"
        case filter = "line.3.horizontal.decrease.circle"
        case sort = "arrow.up.arrow.down"
        
        // Status
        case checkmark = "checkmark.circle.fill"
        case error = "exclamationmark.triangle.fill"
        case warning = "exclamationmark.circle.fill"
        case info = "info.circle.fill"
        case verified = "checkmark.seal.fill"
        
        // Categories
        case electronics = "laptopcomputer"
        case furniture = "chair.fill"
        case tools = "hammer.fill"
        case sports = "sportscourt.fill"
        case books = "book.fill"
        case appliances = "washer.fill"
        case vehicles = "car.fill"
        case clothing = "tshirt.fill"
        case garden = "leaf.fill"
        case baby = "figure.and.child.holdinghands"
        
        // Location & Map
        case location = "location.fill"
        case mapPin = "mappin.circle.fill"
        case navigation = "location.north.line.fill"
        case distance = "ruler.fill"
        
        // Payment
        case wallet = "creditcard.fill"
        case upi = "qrcode"
        case cod = "banknote.fill"
        case rupee = "indianrupeesign.circle.fill"
        
        // Communication
        case call = "phone.fill"
        case chat = "bubble.left.and.bubble.right.fill"
        case notification = "bell.fill"
        
        // Rental
        case calendar = "calendar"
        case clock = "clock.fill"
        case delivery = "shippingbox.fill"
        case box = "cube.box.fill"
        
        // Settings
        case settings = "gearshape.fill"
        case logout = "arrow.right.square.fill"
        case privacy = "lock.shield.fill"
        case terms = "doc.text.fill"
        
        // Rating
        case star = "star"
        case starFilled = "star.fill"
        case starHalf = "star.leadinghalf.filled"
        
        // Misc
        case close = "xmark"
        case back = "chevron.left"
        case forward = "chevron.right"
        case menu = "line.3.horizontal"
        case more = "ellipsis"
        case refresh = "arrow.clockwise"
        case download = "arrow.down.circle.fill"
        case upload = "arrow.up.circle.fill"
        
        var image: Image {
            Image(systemName: self.rawValue)
        }
    }
    
    static func system(_ icon: SystemIcon) -> Image {
        icon.image
    }
    
    // MARK: - Asset Images
    
    /// Load image from Assets catalog
    static func asset(_ name: String) -> Image {
        Image(name)
    }
    
    // MARK: - Placeholder Images
    
    static var placeholder: Image {
        Image(systemName: "photo")
    }
    
    static var userPlaceholder: Image {
        Image(systemName: "person.crop.circle.fill")
    }
    
    static var itemPlaceholder: Image {
        Image(systemName: "cube.box.fill")
    }
    
    static var logoPlaceholder: Image {
        Image(systemName: "leaf.circle.fill")
    }
    
    // MARK: - Category Images
    
    static func categoryIcon(_ category: String) -> Image {
        switch category.lowercased() {
        case "electronics":
            return Image.system(.electronics)
        case "furniture":
            return Image.system(.furniture)
        case "tools":
            return Image.system(.tools)
        case "sports":
            return Image.system(.sports)
        case "books":
            return Image.system(.books)
        case "appliances":
            return Image.system(.appliances)
        case "vehicles":
            return Image.system(.vehicles)
        case "clothing":
            return Image.system(.clothing)
        case "garden":
            return Image.system(.garden)
        case "baby":
            return Image.system(.baby)
        default:
            return Image.system(.box)
        }
    }
    
    // MARK: - Payment Method Images
    
    static func paymentIcon(_ method: String) -> Image {
        switch method.lowercased() {
        case "upi":
            return Image.system(.upi)
        case "cod", "cash":
            return Image.system(.cod)
        case "wallet":
            return Image.system(.wallet)
        default:
            return Image.system(.wallet)
        }
    }
    
    // MARK: - Status Images
    
    static func statusIcon(_ status: String) -> Image {
        switch status.lowercased() {
        case "available":
            return Image.system(.checkmark)
        case "rented", "booked":
            return Image.system(.clock)
        case "unavailable":
            return Image.system(.error)
        case "pending":
            return Image.system(.warning)
        default:
            return Image.system(.info)
        }
    }
}

// MARK: - UIImage Extensions

extension UIImage {
    
    // MARK: - Resizing
    
    /// Resize image to specified size
    func resized(to size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    /// Resize image to fit within max dimensions while maintaining aspect ratio
    func resized(maxWidth: CGFloat, maxHeight: CGFloat) -> UIImage? {
        let widthRatio = maxWidth / size.width
        let heightRatio = maxHeight / size.height
        let ratio = min(widthRatio, heightRatio, 1.0)
        
        let newSize = CGSize(
            width: size.width * ratio,
            height: size.height * ratio
        )
        
        return resized(to: newSize)
    }
    
    /// Scale image by a factor
    func scaled(by scale: CGFloat) -> UIImage? {
        let newSize = CGSize(
            width: size.width * scale,
            height: size.height * scale
        )
        return resized(to: newSize)
    }
    
    // MARK: - Cropping
    
    /// Crop image to square
    func croppedToSquare() -> UIImage? {
        let sideLength = min(size.width, size.height)
        let sourceSize = size
        let xOffset = (sourceSize.width - sideLength) / 2.0
        let yOffset = (sourceSize.height - sideLength) / 2.0
        
        let cropRect = CGRect(
            x: xOffset,
            y: yOffset,
            width: sideLength,
            height: sideLength
        )
        
        guard let cgImage = cgImage?.cropping(to: cropRect) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
    }
    
    /// Crop image to specified rect
    func cropped(to rect: CGRect) -> UIImage? {
        let scaledRect = CGRect(
            x: rect.origin.x * scale,
            y: rect.origin.y * scale,
            width: rect.size.width * scale,
            height: rect.size.height * scale
        )
        
        guard let cgImage = cgImage?.cropping(to: scaledRect) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
    }
    
    // MARK: - Aspect Ratio
    
    /// Calculate aspect ratio
    var aspectRatio: CGFloat {
        size.width / size.height
    }
    
    /// Check if image is landscape
    var isLandscape: Bool {
        size.width > size.height
    }
    
    /// Check if image is portrait
    var isPortrait: Bool {
        size.height > size.width
    }
    
    /// Check if image is square
    var isSquare: Bool {
        size.width == size.height
    }
    
    // MARK: - Validation
    
    /// Check if image meets minimum size requirements
    func meetsMinimumSize(width: CGFloat, height: CGFloat) -> Bool {
        return size.width >= width && size.height >= height
    }
    
    /// Check if image is valid for listing (>= 600x400)
    var isValidListingImage: Bool {
        return meetsMinimumSize(width: 600, height: 400)
    }
    
    /// Get validation error message
    var validationError: String? {
        if size.width < 600 || size.height < 400 {
            return "Image must be at least 600×400 pixels. Current size: \(Int(size.width))×\(Int(size.height))"
        }
        return nil
    }
    
    // MARK: - File Size
    
    /// Get JPEG data size in bytes
    func jpegDataSize(compressionQuality: CGFloat = 0.8) -> Int? {
        return jpegData(compressionQuality: compressionQuality)?.count
    }
    
    /// Get JPEG data size in MB
    func jpegDataSizeMB(compressionQuality: CGFloat = 0.8) -> Double? {
        guard let bytes = jpegDataSize(compressionQuality: compressionQuality) else {
            return nil
        }
        return Double(bytes) / 1_048_576 // Convert to MB
    }
    
    /// Compress image to target file size
    func compressed(toMaxMB maxMB: Double) -> Data? {
        let maxBytes = Int(maxMB * 1_048_576)
        var compression: CGFloat = 0.9
        
        guard var data = jpegData(compressionQuality: compression) else {
            return nil
        }
        
        while data.count > maxBytes && compression > 0.1 {
            compression -= 0.1
            guard let newData = jpegData(compressionQuality: compression) else {
                break
            }
            data = newData
        }
        
        return data
    }
    
    // MARK: - Orientation
    
    /// Fix image orientation
    func fixedOrientation() -> UIImage? {
        if imageOrientation == .up {
            return self
        }
        
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - Filters
    
    /// Apply blur effect
    func blurred(radius: CGFloat = 10) -> UIImage? {
        guard let ciImage = CIImage(image: self) else { return nil }
        
        let filter = CIFilter(name: "CIGaussianBlur")
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        filter?.setValue(radius, forKey: kCIInputRadiusKey)
        
        guard let outputImage = filter?.outputImage,
              let cgImage = CIContext().createCGImage(outputImage, from: ciImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    /// Convert to grayscale
    func grayscale() -> UIImage? {
        guard let ciImage = CIImage(image: self) else { return nil }
        
        let filter = CIFilter(name: "CIPhotoEffectNoir")
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        
        guard let outputImage = filter?.outputImage,
              let cgImage = CIContext().createCGImage(outputImage, from: ciImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    /// Adjust brightness
    func adjustBrightness(_ value: CGFloat) -> UIImage? {
        guard let ciImage = CIImage(image: self) else { return nil }
        
        let filter = CIFilter(name: "CIColorControls")
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        filter?.setValue(value, forKey: kCIInputBrightnessKey)
        
        guard let outputImage = filter?.outputImage,
              let cgImage = CIContext().createCGImage(outputImage, from: ciImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    // MARK: - Thumbnail
    
    /// Generate thumbnail
    func thumbnail(size: CGSize) -> UIImage? {
        let rect = CGRect(origin: .zero, size: size)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        draw(in: rect)
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - Base64
    
    /// Convert to base64 string
    func toBase64(compressionQuality: CGFloat = 0.8) -> String? {
        return jpegData(compressionQuality: compressionQuality)?.base64EncodedString()
    }
    
    /// Create image from base64 string
    static func from(base64: String) -> UIImage? {
        guard let data = Data(base64Encoded: base64) else {
            return nil
        }
        return UIImage(data: data)
    }
    
    // MARK: - Color Extraction
    
    /// Get dominant color from image
    func dominantColor() -> UIColor? {
        guard let cgImage = cgImage else { return nil }
        
        let width = 1
        let height = 1
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var rawData = [UInt8](repeating: 0, count: width * height * 4)
        
        let context = CGContext(
            data: &rawData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 4 * width,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        
        context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        let red = CGFloat(rawData[0]) / 255.0
        let green = CGFloat(rawData[1]) / 255.0
        let blue = CGFloat(rawData[2]) / 255.0
        
        return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
    }
    
    // MARK: - Watermark
    
    /// Add text watermark
    func withWatermark(_ text: String, at position: WatermarkPosition = .bottomRight) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        
        draw(at: .zero)
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20, weight: .semibold),
            .foregroundColor: UIColor.white.withAlphaComponent(0.5)
        ]
        
        let textSize = (text as NSString).size(withAttributes: attributes)
        let textOrigin = position.origin(for: textSize, in: size)
        
        (text as NSString).draw(at: textOrigin, withAttributes: attributes)
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    enum WatermarkPosition {
        case topLeft, topRight, bottomLeft, bottomRight, center
        
        func origin(for textSize: CGSize, in imageSize: CGSize) -> CGPoint {
            let padding: CGFloat = 20
            
            switch self {
            case .topLeft:
                return CGPoint(x: padding, y: padding)
            case .topRight:
                return CGPoint(x: imageSize.width - textSize.width - padding, y: padding)
            case .bottomLeft:
                return CGPoint(x: padding, y: imageSize.height - textSize.height - padding)
            case .bottomRight:
                return CGPoint(
                    x: imageSize.width - textSize.width - padding,
                    y: imageSize.height - textSize.height - padding
                )
            case .center:
                return CGPoint(
                    x: (imageSize.width - textSize.width) / 2,
                    y: (imageSize.height - textSize.height) / 2
                )
            }
        }
    }
    
    // MARK: - Save to Files
    
    /// Save to temporary directory
    func saveToTemporary(filename: String = "temp_image.jpg", compressionQuality: CGFloat = 0.8) -> URL? {
        guard let data = jpegData(compressionQuality: compressionQuality) else {
            return nil
        }
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(filename)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("❌ Failed to save image to temporary directory: \(error)")
            return nil
        }
    }
}

// MARK: - Image Cache

class ImageCache {
    static let shared = ImageCache()
    
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }
    
    func get(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func set(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
    
    func remove(forKey key: String) {
        cache.removeObject(forKey: key as NSString)
    }
    
    func clear() {
        cache.removeAllObjects()
    }
}

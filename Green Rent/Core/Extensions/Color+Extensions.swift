//
//  Color+Extensions.swift
//  GreenRent
//
//  Color extensions for theme colors and utilities
//

import SwiftUI

extension Color {
    
    // MARK: - Theme Colors
    
    /// Primary brand color - Green for sustainability
    static let grPrimary = Color("Primary")
    
    /// Secondary/Accent color
    static let grAccent = Color("Accent")
    
    /// Background colors
    static let grBackground = Color("Background")
    static let grSurface = Color("Surface")
    static let grSurfaceSecondary = Color("SurfaceSecondary")
    
    /// Text colors
    static let grText = Color("Text")
    static let grTextSecondary = Color("TextSecondary")
    static let grTextTertiary = Color("TextTertiary")
    
    /// Status colors
    static let grSuccess = Color("Success")
    static let grWarning = Color("Warning")
    static let grError = Color("Error")
    static let grInfo = Color("Info")
    
    /// Border and divider colors
    static let grBorder = Color("Border")
    static let grDivider = Color("Divider")
    
    /// Special colors
    static let grShadow = Color("Shadow")
    static let grOverlay = Color("Overlay")
    
    // MARK: - Hex Initializer
    
    /// Initialize Color from hex string
    /// - Parameter hex: Hex color string (e.g., "#34C759" or "34C759")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // MARK: - RGB Initializer
    
    /// Initialize Color from RGB values (0-255)
    init(r: Double, g: Double, b: Double, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: r / 255,
            green: g / 255,
            blue: b / 255,
            opacity: opacity
        )
    }
    
    // MARK: - Color Manipulation
    
    /// Lighten color by percentage
    func lighter(by percentage: Double = 0.2) -> Color {
        return adjust(by: abs(percentage))
    }
    
    /// Darken color by percentage
    func darker(by percentage: Double = 0.2) -> Color {
        return adjust(by: -abs(percentage))
    }
    
    /// Adjust color brightness
    private func adjust(by percentage: Double) -> Color {
        let uiColor = UIColor(self)
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if uiColor.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            let newBrightness = max(min(brightness + CGFloat(percentage), 1.0), 0.0)
            return Color(
                hue: Double(hue),
                saturation: Double(saturation),
                brightness: Double(newBrightness),
                opacity: Double(alpha)
            )
        }
        return self
    }
    
    /// Returns a color with adjusted opacity
    func withOpacity(_ opacity: Double) -> Color {
        return self.opacity(opacity)
    }
    
    // MARK: - Gradient Helpers
    
    /// Create gradient from current color
    var gradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [self, self.darker(by: 0.15)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Create radial gradient from current color
    var radialGradient: RadialGradient {
        RadialGradient(
            gradient: Gradient(colors: [self.lighter(by: 0.1), self]),
            center: .center,
            startRadius: 0,
            endRadius: 200
        )
    }
    
    // MARK: - Semantic Colors (Context-Aware)
    
    /// Adaptive color for card backgrounds (works in light/dark mode)
    static var cardBackground: Color {
        Color(UIColor.secondarySystemGroupedBackground)
    }
    
    /// Adaptive color for grouped backgrounds
    static var groupedBackground: Color {
        Color(UIColor.systemGroupedBackground)
    }
    
    /// Adaptive fill color
    static var fillPrimary: Color {
        Color(UIColor.systemFill)
    }
    
    /// Adaptive secondary fill color
    static var fillSecondary: Color {
        Color(UIColor.secondarySystemFill)
    }
    
    /// Adaptive tertiary fill color
    static var fillTertiary: Color {
        Color(UIColor.tertiarySystemFill)
    }
    
    // MARK: - Status Colors with Semantic Meaning
    
    /// Color for available/active status
    static var statusAvailable: Color {
        Color.grSuccess
    }
    
    /// Color for rented/in-use status
    static var statusRented: Color {
        Color.grWarning
    }
    
    /// Color for unavailable/inactive status
    static var statusUnavailable: Color {
        Color.grError
    }
    
    /// Color for pending status
    static var statusPending: Color {
        Color.grInfo
    }
    
    // MARK: - Rating Colors
    
    /// Color for filled star rating
    static var ratingFilled: Color {
        Color(hex: "#FFB800")
    }
    
    /// Color for empty star rating
    static var ratingEmpty: Color {
        Color.gray.opacity(0.3)
    }
    
    // MARK: - Category Colors
    
    static func categoryColor(for category: String) -> Color {
        switch category.lowercased() {
        case "electronics":
            return Color(hex: "#007AFF")
        case "furniture":
            return Color(hex: "#FF9500")
        case "tools":
            return Color(hex: "#FF3B30")
        case "sports":
            return Color(hex: "#34C759")
        case "books":
            return Color(hex: "#AF52DE")
        case "appliances":
            return Color(hex: "#5856D6")
        case "vehicles":
            return Color(hex: "#FF2D55")
        case "clothing":
            return Color(hex: "#FF6482")
        case "garden":
            return Color(hex: "#30D158")
        case "baby":
            return Color(hex: "#FFD60A")
        default:
            return Color.grPrimary
        }
    }
    
    // MARK: - iOS 26 Liquid Glass Effect Colors
    
    /// Glassmorphic overlay with blur
    static var glassOverlay: Color {
        Color.white.opacity(0.1)
    }
    
    /// Glassmorphic border
    static var glassBorder: Color {
        Color.white.opacity(0.2)
    }
    
    /// Translucent background for cards
    static var translucentCard: Color {
        Color.white.opacity(0.05)
    }
    
    // MARK: - Payment Method Colors
    
    static var paymentUPI: Color {
        Color(hex: "#6C3FB5")
    }
    
    static var paymentCOD: Color {
        Color(hex: "#FF9500")
    }
    
    static var paymentWallet: Color {
        Color(hex: "#34C759")
    }
    
    // MARK: - Verification Badge Colors
    
    static var verifiedBadge: Color {
        Color(hex: "#0A84FF")
    }
    
    static var premiumBadge: Color {
        Color(hex: "#FFD700")
    }
    
    // MARK: - Chart Colors
    
    static let chartColors: [Color] = [
        Color(hex: "#34C759"),
        Color(hex: "#007AFF"),
        Color(hex: "#FF9500"),
        Color(hex: "#AF52DE"),
        Color(hex: "#FF2D55"),
        Color(hex: "#5856D6"),
        Color(hex: "#FFD60A"),
        Color(hex: "#30D158")
    ]
    
    // MARK: - Accessibility
    
    /// Check if color meets WCAG contrast requirements
    func meetsContrastRequirements(with background: Color, level: ContrastLevel = .aa) -> Bool {
        let ratio = contrastRatio(with: background)
        switch level {
        case .aa:
            return ratio >= 4.5
        case .aaa:
            return ratio >= 7.0
        }
    }
    
    /// Calculate contrast ratio between two colors
    func contrastRatio(with color: Color) -> Double {
        let luminance1 = relativeLuminance()
        let luminance2 = color.relativeLuminance()
        
        let lighter = max(luminance1, luminance2)
        let darker = min(luminance1, luminance2)
        
        return (lighter + 0.05) / (darker + 0.05)
    }
    
    /// Calculate relative luminance
    private func relativeLuminance() -> Double {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        func adjust(_ component: CGFloat) -> Double {
            let c = Double(component)
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        
        let r = adjust(red)
        let g = adjust(green)
        let b = adjust(blue)
        
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    
    enum ContrastLevel {
        case aa  // WCAG AA (4.5:1)
        case aaa // WCAG AAA (7:1)
    }
    
    // MARK: - Debug Helpers
    
    /// Convert color to hex string
    var hexString: String {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        return String(
            format: "#%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }
    
    /// Get RGB components
    var rgbComponents: (red: Double, green: Double, blue: Double, alpha: Double) {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        return (Double(red), Double(green), Double(blue), Double(alpha))
    }
}

// MARK: - Color Scheme Helpers

extension ColorScheme {
    var isDark: Bool {
        self == .dark
    }
    
    var isLight: Bool {
        self == .light
    }
}

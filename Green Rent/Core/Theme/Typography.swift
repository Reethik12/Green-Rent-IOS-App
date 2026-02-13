//
//  Typography.swift
//  GreenRent
//
//  Typography system for consistent text styling throughout the app
//

import SwiftUI

extension Theme {
    struct Typography {
        
        // MARK: - Font Family
        
        /// System font (SF Pro for iOS)
        static let fontFamily = "System"
        
        /// Rounded font family
        static let fontFamilyRounded = "SF Pro Rounded"
        
        // MARK: - Font Sizes
        
        /// Extra small font size
        static let fontSizeXS: CGFloat = 10
        
        /// Small font size
        static let fontSizeSM: CGFloat = 12
        
        /// Medium font size
        static let fontSizeMD: CGFloat = 14
        
        /// Base/Body font size
        static let fontSizeBase: CGFloat = 16
        
        /// Large font size
        static let fontSizeLG: CGFloat = 18
        
        /// Extra large font size
        static let fontSizeXL: CGFloat = 20
        
        /// Extra extra large font size
        static let fontSizeXXL: CGFloat = 24
        
        /// Huge font size
        static let fontSizeHuge: CGFloat = 28
        
        /// Display font size
        static let fontSizeDisplay: CGFloat = 34
        
        // MARK: - Font Weights
        
        static let weightUltraLight: Font.Weight = .ultraLight
        static let weightThin: Font.Weight = .thin
        static let weightLight: Font.Weight = .light
        static let weightRegular: Font.Weight = .regular
        static let weightMedium: Font.Weight = .medium
        static let weightSemibold: Font.Weight = .semibold
        static let weightBold: Font.Weight = .bold
        static let weightHeavy: Font.Weight = .heavy
        static let weightBlack: Font.Weight = .black
        
        // MARK: - Line Heights
        
        /// Tight line height multiplier
        static let lineHeightTight: CGFloat = 1.2
        
        /// Normal line height multiplier
        static let lineHeightNormal: CGFloat = 1.4
        
        /// Relaxed line height multiplier
        static let lineHeightRelaxed: CGFloat = 1.6
        
        /// Loose line height multiplier
        static let lineHeightLoose: CGFloat = 1.8
        
        // MARK: - Letter Spacing
        
        /// Tight letter spacing
        static let letterSpacingTight: CGFloat = -0.5
        
        /// Normal letter spacing
        static let letterSpacingNormal: CGFloat = 0
        
        /// Wide letter spacing
        static let letterSpacingWide: CGFloat = 0.5
        
        /// Extra wide letter spacing
        static let letterSpacingExtraWide: CGFloat = 1.0
        
        // MARK: - Standard Text Styles
        
        /// Large title (iOS native style)
        static let largeTitle = Font.largeTitle
        
        /// Title 1
        static let title = Font.title
        
        /// Title 2
        static let title2 = Font.title2
        
        /// Title 3
        static let title3 = Font.title3
        
        /// Headline
        static let headline = Font.headline
        
        /// Subheadline
        static let subheadline = Font.subheadline
        
        /// Body
        static let body = Font.body
        
        /// Callout
        static let callout = Font.callout
        
        /// Footnote
        static let footnote = Font.footnote
        
        /// Caption 1
        static let caption = Font.caption
        
        /// Caption 2
        static let caption2 = Font.caption2
        
        // MARK: - Custom Text Styles
        
        /// Display text (for hero sections)
        static let display = Font.system(size: fontSizeDisplay, weight: .bold)
        
        /// Display large (for splash screens)
        static let displayLarge = Font.system(size: 40, weight: .bold)
        
        /// Hero text
        static let hero = Font.system(size: 32, weight: .bold)
        
        /// Price text (emphasized)
        static let price = Font.system(size: 24, weight: .bold)
        
        /// Price small
        static let priceSmall = Font.system(size: 18, weight: .semibold)
        
        /// Button text
        static let button = Font.system(size: fontSizeBase, weight: .semibold)
        
        /// Button large
        static let buttonLarge = Font.system(size: fontSizeLG, weight: .semibold)
        
        /// Button small
        static let buttonSmall = Font.system(size: fontSizeSM, weight: .semibold)
        
        /// Label
        static let label = Font.system(size: fontSizeSM, weight: .medium)
        
        /// Overline (small caps)
        static let overline = Font.system(size: fontSizeXS, weight: .semibold)
        
        /// Badge text
        static let badge = Font.system(size: fontSizeXS, weight: .bold)
        
        /// Chip text
        static let chip = Font.system(size: fontSizeSM, weight: .medium)
        
        /// Navigation title
        static let navTitle = Font.system(size: fontSizeLG, weight: .semibold)
        
        /// Tab bar text
        static let tabBar = Font.system(size: fontSizeXS, weight: .medium)
        
        /// Input text (text fields)
        static let input = Font.system(size: fontSizeBase, weight: .regular)
        
        /// Placeholder text
        static let placeholder = Font.system(size: fontSizeBase, weight: .regular)
        
        /// Error message text
        static let error = Font.system(size: fontSizeSM, weight: .medium)
        
        /// Success message text
        static let success = Font.system(size: fontSizeSM, weight: .medium)
        
        /// List title
        static let listTitle = Font.system(size: fontSizeBase, weight: .semibold)
        
        /// List subtitle
        static let listSubtitle = Font.system(size: fontSizeSM, weight: .regular)
        
        /// Card title
        static let cardTitle = Font.system(size: fontSizeLG, weight: .semibold)
        
        /// Card subtitle
        static let cardSubtitle = Font.system(size: fontSizeSM, weight: .regular)
        
        /// Section header
        static let sectionHeader = Font.system(size: fontSizeLG, weight: .bold)
        
        /// Section subheader
        static let sectionSubheader = Font.system(size: fontSizeMD, weight: .medium)
        
        // MARK: - Monospaced Fonts
        
        /// Monospaced body
        static let mono = Font.system(size: fontSizeBase, design: .monospaced)
        
        /// Monospaced small
        static let monoSmall = Font.system(size: fontSizeSM, design: .monospaced)
        
        // MARK: - Rounded Fonts
        
        /// Rounded body
        static let rounded = Font.system(size: fontSizeBase, design: .rounded)
        
        /// Rounded headline
        static let roundedHeadline = Font.system(size: fontSizeLG, weight: .semibold, design: .rounded)
        
        // MARK: - Specific Use Cases
        
        /// Rating number
        static let rating = Font.system(size: fontSizeMD, weight: .semibold)
        
        /// Rating count
        static let ratingCount = Font.system(size: fontSizeXS, weight: .regular)
        
        /// Distance indicator
        static let distance = Font.system(size: fontSizeSM, weight: .medium)
        
        /// Timestamp
        static let timestamp = Font.system(size: fontSizeXS, weight: .regular)
        
        /// Chat message
        static let chatMessage = Font.system(size: fontSizeBase, weight: .regular)
        
        /// Chat timestamp
        static let chatTimestamp = Font.system(size: fontSizeXS, weight: .regular)
        
        /// Status badge
        static let statusBadge = Font.system(size: fontSizeXS, weight: .bold)
        
        /// Category chip
        static let categoryChip = Font.system(size: fontSizeSM, weight: .medium)
        
        /// Price per day
        static let pricePerDay = Font.system(size: fontSizeSM, weight: .regular)
        
        /// Rental duration
        static let rentalDuration = Font.system(size: fontSizeMD, weight: .medium)
        
        /// Empty state title
        static let emptyStateTitle = Font.system(size: fontSizeXL, weight: .semibold)
        
        /// Empty state message
        static let emptyStateMessage = Font.system(size: fontSizeMD, weight: .regular)
        
        /// Loading text
        static let loading = Font.system(size: fontSizeMD, weight: .medium)
        
        /// Toast message
        static let toast = Font.system(size: fontSizeSM, weight: .medium)
        
        // MARK: - Helper Methods
        
        /// Get font with specific size and weight
        static func custom(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.system(size: size, weight: weight)
        }
        
        /// Get rounded font with specific size and weight
        static func customRounded(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.system(size: size, weight: weight, design: .rounded)
        }
        
        /// Get monospaced font with specific size and weight
        static func customMono(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.system(size: size, weight: weight, design: .monospaced)
        }
        
        /// Get font with dynamic type support
        static func scalable(_ textStyle: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
            Font.system(textStyle, design: .default).weight(weight)
        }
    }
}

// MARK: - Text Style Modifiers

extension View {
    
    /// Apply display text style
    func displayTextStyle(color: Color = Theme.Colors.text) -> some View {
        self
            .font(Theme.Typography.display)
            .foregroundColor(color)
    }
    
    /// Apply hero text style
    func heroTextStyle(color: Color = Theme.Colors.text) -> some View {
        self
            .font(Theme.Typography.hero)
            .foregroundColor(color)
    }
    
    /// Apply price text style
    func priceTextStyle(color: Color = Theme.Colors.primary) -> some View {
        self
            .font(Theme.Typography.price)
            .foregroundColor(color)
    }
    
    /// Apply section header style
    func sectionHeaderStyle(color: Color = Theme.Colors.text) -> some View {
        self
            .font(Theme.Typography.sectionHeader)
            .foregroundColor(color)
    }
    
    /// Apply caption style with secondary color
    func captionStyle() -> some View {
        self
            .font(Theme.Typography.caption)
            .foregroundColor(Theme.Colors.textSecondary)
    }
    
    /// Apply error text style
    func errorTextStyle() -> some View {
        self
            .font(Theme.Typography.error)
            .foregroundColor(Theme.Colors.error)
    }
    
    /// Apply success text style
    func successTextStyle() -> some View {
        self
            .font(Theme.Typography.success)
            .foregroundColor(Theme.Colors.success)
    }
    
    /// Apply line height
    func lineHeight(_ multiplier: CGFloat) -> some View {
        self.lineSpacing(multiplier - 1.0)
    }
    
    /// Apply letter spacing
    func letterSpacing(_ spacing: CGFloat) -> some View {
        self.tracking(spacing)
    }
    
    /// Apply text with line limit and truncation
    func limitedText(lines: Int = 2) -> some View {
        self
            .lineLimit(lines)
            .truncationMode(.tail)
    }
}

// MARK: - Text Component Styles

struct TextStyleConfig {
    let font: Font
    let color: Color
    let weight: Font.Weight
    let lineHeight: CGFloat
    let letterSpacing: CGFloat
    
    init(
        font: Font,
        color: Color = Theme.Colors.text,
        weight: Font.Weight = .regular,
        lineHeight: CGFloat = Theme.Typography.lineHeightNormal,
        letterSpacing: CGFloat = Theme.Typography.letterSpacingNormal
    ) {
        self.font = font
        self.color = color
        self.weight = weight
        self.lineHeight = lineHeight
        self.letterSpacing = letterSpacing
    }
}

// MARK: - Attributed String Helpers

extension Theme.Typography {
    
    /// Create attributed string with custom styling
    static func attributedString(
        _ text: String,
        font: Font,
        color: Color,
        lineHeight: CGFloat? = nil
    ) -> AttributedString {
        var attributed = AttributedString(text)
        
        if let lineHeight = lineHeight {
            attributed.font = font
            // Note: AttributedString doesn't directly support line height in SwiftUI
            // Use UIKit NSAttributedString for more control if needed
        }
        
        return attributed
    }
}

// MARK: - Dynamic Type Support

extension Theme.Typography {
    
    /// Check if dynamic type is enabled
    static var isDynamicTypeEnabled: Bool {
        UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory
    }
    
    /// Get scaled font size based on dynamic type
    static func scaledSize(for baseSize: CGFloat) -> CGFloat {
        let metrics = UIFontMetrics.default
        return metrics.scaledValue(for: baseSize)
    }
}

// MARK: - Accessibility

extension Theme.Typography {
    
    /// Minimum font size for accessibility
    static let minAccessibleSize: CGFloat = 14
    
    /// Maximum font size for accessibility
    static let maxAccessibleSize: CGFloat = 48
    
    /// Check if font size meets accessibility requirements
    static func isAccessible(size: CGFloat) -> Bool {
        return size >= minAccessibleSize
    }
}

// MARK: - Preview

#Preview("Typography") {
    ScrollView {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            // Display Styles
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Display Styles")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Display Large")
                    .font(Theme.Typography.displayLarge)
                
                Text("Display")
                    .font(Theme.Typography.display)
                
                Text("Hero")
                    .font(Theme.Typography.hero)
            }
            
            Divider()
            
            // Standard Styles
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Standard Styles")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Large Title")
                    .font(Theme.Typography.largeTitle)
                
                Text("Title")
                    .font(Theme.Typography.title)
                
                Text("Title 2")
                    .font(Theme.Typography.title2)
                
                Text("Title 3")
                    .font(Theme.Typography.title3)
                
                Text("Headline")
                    .font(Theme.Typography.headline)
                
                Text("Subheadline")
                    .font(Theme.Typography.subheadline)
                
                Text("Body - The quick brown fox jumps over the lazy dog")
                    .font(Theme.Typography.body)
                
                Text("Callout")
                    .font(Theme.Typography.callout)
                
                Text("Footnote")
                    .font(Theme.Typography.footnote)
                
                Text("Caption")
                    .font(Theme.Typography.caption)
                
                Text("Caption 2")
                    .font(Theme.Typography.caption2)
            }
            
            Divider()
            
            // Price Styles
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Price Styles")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("₹1,250")
                    .font(Theme.Typography.price)
                    .foregroundColor(Theme.Colors.primary)
                
                Text("₹250/day")
                    .font(Theme.Typography.priceSmall)
                    .foregroundColor(Theme.Colors.primary)
            }
            
            Divider()
            
            // Button Styles
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Button Styles")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Button Large")
                    .font(Theme.Typography.buttonLarge)
                
                Text("Button")
                    .font(Theme.Typography.button)
                
                Text("Button Small")
                    .font(Theme.Typography.buttonSmall)
            }
            
            Divider()
            
            // Specialized Styles
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Specialized Styles")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Text("★")
                        .foregroundColor(Theme.Colors.ratingFilled)
                    Text("4.5")
                        .font(Theme.Typography.rating)
                    Text("(123)")
                        .font(Theme.Typography.ratingCount)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Text("2.5 km away")
                    .font(Theme.Typography.distance)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("2 hours ago")
                    .font(Theme.Typography.timestamp)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("AVAILABLE")
                    .font(Theme.Typography.statusBadge)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.Colors.success)
                    .cornerRadius(4)
            }
            
            Divider()
            
            // Design Variants
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Design Variants")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Rounded Font")
                    .font(Theme.Typography.rounded)
                
                Text("Rounded Headline")
                    .font(Theme.Typography.roundedHeadline)
                
                Text("Monospaced")
                    .font(Theme.Typography.mono)
                
                Text("ID: ABC123XYZ")
                    .font(Theme.Typography.monoSmall)
            }
        }
        .padding(Theme.Spacing.screenEdge)
    }
    .background(Theme.Colors.background)
}

#Preview("Text Modifiers") {
    VStack(spacing: Theme.Spacing.lg) {
        Text("Display Style")
            .displayTextStyle()
        
        Text("Hero Style")
            .heroTextStyle()
        
        Text("₹1,500")
            .priceTextStyle()
        
        Text("Section Header")
            .sectionHeaderStyle()
        
        Text("Caption with secondary color")
            .captionStyle()
        
        Text("Error message")
            .errorTextStyle()
        
        Text("Success message")
            .successTextStyle()
    }
    .padding()
}

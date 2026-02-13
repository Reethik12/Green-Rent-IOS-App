//
//  Colors.swift
//  GreenRent
//
//  Color definitions for the app theme
//

import SwiftUI

extension Theme {
    struct Colors {
        
        // MARK: - Brand Colors
        
        /// Primary green color - represents sustainability
        static let primary = Color(hex: "#34C759") // iOS Green
        
        /// Accent color for highlights and CTAs
        static let accent = Color(hex: "#30D158") // Bright Green
        
        /// Secondary brand color
        static let secondary = Color(hex: "#32ADE6") // Blue
        
        // MARK: - Background Colors
        
        /// Main background color
        static let background = Color(UIColor.systemBackground)
        
        /// Surface color for cards and elevated content
        static let surface = Color(UIColor.secondarySystemBackground)
        
        /// Secondary surface color
        static let surfaceSecondary = Color(UIColor.tertiarySystemBackground)
        
        // MARK: - Text Colors
        
        /// Primary text color
        static let text = Color(UIColor.label)
        
        /// Secondary text color (subtitles, captions)
        static let textSecondary = Color(UIColor.secondaryLabel)
        
        /// Tertiary text color (hints, disabled)
        static let textTertiary = Color(UIColor.tertiaryLabel)
        
        /// Text on primary colored backgrounds
        static let textOnPrimary = Color.white
        
        // MARK: - Status Colors
        
        /// Success state color
        static let success = Color(hex: "#34C759")
        
        /// Warning state color
        static let warning = Color(hex: "#FF9500")
        
        /// Error state color
        static let error = Color(hex: "#FF3B30")
        
        /// Info state color
        static let info = Color(hex: "#007AFF")
        
        // MARK: - UI Element Colors
        
        /// Border color
        static let border = Color(UIColor.separator)
        
        /// Divider color
        static let divider = Color(UIColor.separator).opacity(0.5)
        
        /// Shadow color
        static let shadow = Color.black
        
        /// Overlay color (for modals, bottom sheets)
        static let overlay = Color.black.opacity(0.4)
        
        // MARK: - Interactive Colors
        
        /// Tappable/Interactive elements
        static let interactive = primary
        
        /// Disabled state
        static let disabled = Color(UIColor.systemGray3)
        
        /// Placeholder color
        static let placeholder = Color(UIColor.placeholderText)
        
        // MARK: - Category Colors
        
        static let categoryColors: [String: Color] = [
            "electronics": Color(hex: "#007AFF"),      // Blue
            "furniture": Color(hex: "#FF9500"),        // Orange
            "tools": Color(hex: "#FF3B30"),            // Red
            "sports": Color(hex: "#34C759"),           // Green
            "books": Color(hex: "#AF52DE"),            // Purple
            "appliances": Color(hex: "#5856D6"),       // Indigo
            "vehicles": Color(hex: "#FF2D55"),         // Pink
            "clothing": Color(hex: "#FF6482"),         // Light Pink
            "garden": Color(hex: "#30D158"),           // Bright Green
            "baby": Color(hex: "#FFD60A"),             // Yellow
            "gaming": Color(hex: "#BF5AF2"),           // Purple
            "music": Color(hex: "#FF375F"),            // Red-Pink
            "photo": Color(hex: "#00C7BE"),            // Teal
            "camping": Color(hex: "#8E8E93"),          // Gray
            "party": Color(hex: "#FF9F0A"),            // Orange-Yellow
            "other": Color(hex: "#8E8E93")             // Gray
        ]
        
        static func categoryColor(for category: String) -> Color {
            categoryColors[category.lowercased()] ?? Color(hex: "#8E8E93")
        }
        
        // MARK: - Status Colors (Rental States)
        
        /// Available for rent
        static let statusAvailable = success
        
        /// Currently rented
        static let statusRented = warning
        
        /// Unavailable
        static let statusUnavailable = error
        
        /// Pending approval/payment
        static let statusPending = info
        
        /// Completed rental
        static let statusCompleted = Color(hex: "#8E8E93")
        
        /// Cancelled rental
        static let statusCancelled = error
        
        static func statusColor(for status: String) -> Color {
            switch status.lowercased() {
            case "available":
                return statusAvailable
            case "rented", "booked", "in_use":
                return statusRented
            case "unavailable", "maintenance":
                return statusUnavailable
            case "pending", "pending_payment", "pending_approval":
                return statusPending
            case "completed", "returned":
                return statusCompleted
            case "cancelled":
                return statusCancelled
            default:
                return textSecondary
            }
        }
        
        // MARK: - Payment Method Colors
        
        /// UPI payment color
        static let paymentUPI = Color(hex: "#6C3FB5") // Purple
        
        /// Cash on Delivery color
        static let paymentCOD = Color(hex: "#FF9500") // Orange
        
        /// Wallet color
        static let paymentWallet = Color(hex: "#34C759") // Green
        
        /// Card payment color
        static let paymentCard = Color(hex: "#007AFF") // Blue
        
        static func paymentColor(for method: String) -> Color {
            switch method.lowercased() {
            case "upi":
                return paymentUPI
            case "cod", "cash":
                return paymentCOD
            case "wallet":
                return paymentWallet
            case "card", "credit_card", "debit_card":
                return paymentCard
            default:
                return textSecondary
            }
        }
        
        // MARK: - Rating Colors
        
        /// Filled star rating
        static let ratingFilled = Color(hex: "#FFB800")
        
        /// Empty star rating
        static let ratingEmpty = Color(UIColor.systemGray4)
        
        /// Excellent rating (4.5+)
        static let ratingExcellent = Color(hex: "#34C759")
        
        /// Good rating (3.5-4.4)
        static let ratingGood = Color(hex: "#FFB800")
        
        /// Average rating (2.5-3.4)
        static let ratingAverage = Color(hex: "#FF9500")
        
        /// Poor rating (<2.5)
        static let ratingPoor = Color(hex: "#FF3B30")
        
        static func ratingColor(for rating: Double) -> Color {
            if rating >= 4.5 {
                return ratingExcellent
            } else if rating >= 3.5 {
                return ratingGood
            } else if rating >= 2.5 {
                return ratingAverage
            } else {
                return ratingPoor
            }
        }
        
        // MARK: - Verification Badge Colors
        
        /// Verified user badge
        static let verifiedBadge = Color(hex: "#0A84FF")
        
        /// Premium user badge
        static let premiumBadge = Color(hex: "#FFD700")
        
        /// Trusted seller badge
        static let trustedBadge = Color(hex: "#34C759")
        
        // MARK: - iOS 26 Liquid Glass Colors
        
        /// Glassmorphic overlay
        static let glassOverlay = Color.white.opacity(0.1)
        
        /// Glassmorphic border
        static let glassBorder = Color.white.opacity(0.2)
        
        /// Translucent card background
        static let translucentCard = Color.white.opacity(0.05)
        
        /// Frosted background
        static let frosted = Color(UIColor.systemBackground).opacity(0.8)
        
        // MARK: - Chart Colors
        
        static let chartColors: [Color] = [
            Color(hex: "#34C759"), // Green
            Color(hex: "#007AFF"), // Blue
            Color(hex: "#FF9500"), // Orange
            Color(hex: "#AF52DE"), // Purple
            Color(hex: "#FF2D55"), // Pink
            Color(hex: "#5856D6"), // Indigo
            Color(hex: "#FFD60A"), // Yellow
            Color(hex: "#30D158"), // Bright Green
            Color(hex: "#00C7BE"), // Teal
            Color(hex: "#BF5AF2")  // Light Purple
        ]
        
        static func chartColor(at index: Int) -> Color {
            chartColors[index % chartColors.count]
        }
        
        // MARK: - Gradient Definitions
        
        /// Primary gradient
        static let primaryGradient = LinearGradient(
            gradient: Gradient(colors: [
                primary,
                primary.darker(by: 0.15)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Accent gradient
        static let accentGradient = LinearGradient(
            gradient: Gradient(colors: [
                accent,
                accent.darker(by: 0.15)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Success gradient
        static let successGradient = LinearGradient(
            gradient: Gradient(colors: [
                success,
                success.darker(by: 0.15)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Error gradient
        static let errorGradient = LinearGradient(
            gradient: Gradient(colors: [
                error,
                error.darker(by: 0.15)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        /// Background gradient (subtle)
        static let backgroundGradient = LinearGradient(
            gradient: Gradient(colors: [
                background,
                surface
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        
        // MARK: - Semantic Colors
        
        /// Link color
        static let link = Color(hex: "#007AFF")
        
        /// Destructive action color
        static let destructive = error
        
        /// Positive action color
        static let positive = success
        
        // MARK: - Special Use Colors
        
        /// Onboarding background
        static let onboardingBackground = primary
        
        /// Splash screen background
        static let splashBackground = primary
        
        /// Empty state illustration color
        static let emptyStateIllustration = Color(UIColor.systemGray3)
        
        /// Shimmer effect color
        static let shimmer = Color.white.opacity(0.3)
        
        // MARK: - Dark Mode Specific
        
        /// Card background (adapts to dark mode)
        static let cardBackground = Color(UIColor.secondarySystemGroupedBackground)
        
        /// Grouped background (adapts to dark mode)
        static let groupedBackground = Color(UIColor.systemGroupedBackground)
        
        // MARK: - Condition Colors (Item Condition)
        
        /// New/Mint condition
        static let conditionNew = Color(hex: "#34C759")
        
        /// Excellent condition
        static let conditionExcellent = Color(hex: "#30D158")
        
        /// Good condition
        static let conditionGood = Color(hex: "#FFB800")
        
        /// Fair condition
        static let conditionFair = Color(hex: "#FF9500")
        
        /// Poor condition
        static let conditionPoor = Color(hex: "#FF3B30")
        
        static func conditionColor(for condition: String) -> Color {
            switch condition.lowercased() {
            case "new", "mint":
                return conditionNew
            case "excellent", "like_new":
                return conditionExcellent
            case "good", "very_good":
                return conditionGood
            case "fair", "acceptable":
                return conditionFair
            case "poor", "worn":
                return conditionPoor
            default:
                return textSecondary
            }
        }
        
        // MARK: - Priority Colors
        
        /// High priority
        static let priorityHigh = error
        
        /// Medium priority
        static let priorityMedium = warning
        
        /// Low priority
        static let priorityLow = success
        
        // MARK: - Distance/Proximity Colors
        
        /// Very close (< 1km)
        static let distanceVeryClose = success
        
        /// Close (1-5km)
        static let distanceClose = info
        
        /// Moderate (5-15km)
        static let distanceModerate = warning
        
        /// Far (> 15km)
        static let distanceFar = textSecondary
        
        static func distanceColor(km: Double) -> Color {
            if km < 1 {
                return distanceVeryClose
            } else if km < 5 {
                return distanceClose
            } else if km < 15 {
                return distanceModerate
            } else {
                return distanceFar
            }
        }
    }
}

// MARK: - Color Preview

#Preview("Theme Colors") {
    ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            // Brand Colors
            ColorSection(title: "Brand Colors") {
                ColorSwatch(name: "Primary", color: Theme.Colors.primary)
                ColorSwatch(name: "Accent", color: Theme.Colors.accent)
                ColorSwatch(name: "Secondary", color: Theme.Colors.secondary)
            }
            
            // Status Colors
            ColorSection(title: "Status Colors") {
                ColorSwatch(name: "Success", color: Theme.Colors.success)
                ColorSwatch(name: "Warning", color: Theme.Colors.warning)
                ColorSwatch(name: "Error", color: Theme.Colors.error)
                ColorSwatch(name: "Info", color: Theme.Colors.info)
            }
            
            // Payment Colors
            ColorSection(title: "Payment Methods") {
                ColorSwatch(name: "UPI", color: Theme.Colors.paymentUPI)
                ColorSwatch(name: "COD", color: Theme.Colors.paymentCOD)
                ColorSwatch(name: "Wallet", color: Theme.Colors.paymentWallet)
            }
            
            // Category Colors
            ColorSection(title: "Categories") {
                ColorSwatch(name: "Electronics", color: Theme.Colors.categoryColor(for: "electronics"))
                ColorSwatch(name: "Furniture", color: Theme.Colors.categoryColor(for: "furniture"))
                ColorSwatch(name: "Tools", color: Theme.Colors.categoryColor(for: "tools"))
            }
        }
        .padding()
    }
}

struct ColorSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            
            content
        }
    }
}

struct ColorSwatch: View {
    let name: String
    let color: Color
    
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 50, height: 50)
            
            VStack(alignment: .leading) {
                Text(name)
                    .font(.subheadline)
                Text(color.hexString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

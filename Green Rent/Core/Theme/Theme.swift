//
//  Theme.swift
//  GreenRent
//
//  Main theme file that consolidates all design tokens
//

import SwiftUI

/// Central theme configuration for GreenRent app
/// Provides access to colors, typography, spacing, and layout constants
struct Theme {
    
    // MARK: - Initialization
    
    /// Private initializer to prevent instantiation
    private init() {}
    
    // MARK: - Theme Configuration
    
    /// Current theme mode
    static var mode: ThemeMode = .system
    
    /// Configure theme on app launch
    static func configure() {
        configureNavigationBar()
        configureTabBar()
        configureTableView()
    }
    
    // MARK: - Layout Constants
    
    struct Layout {
        
        // MARK: - Corner Radius
        
        /// Extra small corner radius
        static let cornerRadiusXS: CGFloat = 4
        
        /// Small corner radius
        static let cornerRadiusSM: CGFloat = 8
        
        /// Standard corner radius
        static let cornerRadius: CGFloat = 12
        
        /// Medium corner radius
        static let cornerRadiusMD: CGFloat = 12
        
        /// Large corner radius
        static let cornerRadiusLG: CGFloat = 16
        
        /// Extra large corner radius
        static let cornerRadiusXL: CGFloat = 20
        
        /// Extra extra large corner radius
        static let cornerRadiusXXL: CGFloat = 24
        
        /// Circular corner radius (for pills, badges)
        static let cornerRadiusCircular: CGFloat = 999
        
        // MARK: - Border Width
        
        /// Thin border
        static let borderThin: CGFloat = 0.5
        
        /// Standard border
        static let borderStandard: CGFloat = 1
        
        /// Medium border
        static let borderMedium: CGFloat = 1.5
        
        /// Thick border
        static let borderThick: CGFloat = 2
        
        /// Extra thick border (for emphasis)
        static let borderExtraThick: CGFloat = 3
        
        // MARK: - Shadow
        
        /// Light shadow
        static let shadowLight = Shadow(
            color: Color.black.opacity(0.05),
            radius: 4,
            x: 0,
            y: 2
        )
        
        /// Standard shadow
        static let shadowStandard = Shadow(
            color: Color.black.opacity(0.1),
            radius: 8,
            x: 0,
            y: 4
        )
        
        /// Medium shadow
        static let shadowMedium = Shadow(
            color: Color.black.opacity(0.15),
            radius: 12,
            x: 0,
            y: 6
        )
        
        /// Heavy shadow
        static let shadowHeavy = Shadow(
            color: Color.black.opacity(0.2),
            radius: 16,
            x: 0,
            y: 8
        )
        
        /// Elevated shadow (for modals, bottom sheets)
        static let shadowElevated = Shadow(
            color: Color.black.opacity(0.25),
            radius: 24,
            x: 0,
            y: 12
        )
        
        // MARK: - Opacity
        
        /// Subtle opacity
        static let opacitySubtle: Double = 0.05
        
        /// Light opacity
        static let opacityLight: Double = 0.1
        
        /// Medium opacity
        static let opacityMedium: Double = 0.3
        
        /// Strong opacity
        static let opacityStrong: Double = 0.5
        
        /// Very strong opacity
        static let opacityVeryStrong: Double = 0.7
        
        /// Overlay opacity (for modals)
        static let opacityOverlay: Double = 0.4
        
        // MARK: - Component Sizes
        
        /// Small button height
        static let buttonHeightSM: CGFloat = 36
        
        /// Standard button height
        static let buttonHeight: CGFloat = 48
        
        /// Large button height
        static let buttonHeightLG: CGFloat = 52
        
        /// Extra large button height
        static let buttonHeightXL: CGFloat = 56
        
        /// Small text field height
        static let textFieldHeightSM: CGFloat = 36
        
        /// Standard text field height
        static let textFieldHeight: CGFloat = 48
        
        /// Large text field height
        static let textFieldHeightLG: CGFloat = 52
        
        /// Small icon size
        static let iconSizeSM: CGFloat = 16
        
        /// Standard icon size
        static let iconSize: CGFloat = 24
        
        /// Large icon size
        static let iconSizeLG: CGFloat = 32
        
        /// Extra large icon size
        static let iconSizeXL: CGFloat = 40
        
        /// Small avatar size
        static let avatarSizeSM: CGFloat = 32
        
        /// Standard avatar size
        static let avatarSize: CGFloat = 48
        
        /// Large avatar size
        static let avatarSizeLG: CGFloat = 64
        
        /// Extra large avatar size
        static let avatarSizeXL: CGFloat = 80
        
        /// Profile avatar size
        static let avatarSizeProfile: CGFloat = 120
        
        /// Thumbnail size
        static let thumbnailSize: CGFloat = 80
        
        /// Small card min height
        static let cardMinHeightSM: CGFloat = 100
        
        /// Standard card min height
        static let cardMinHeight: CGFloat = 120
        
        /// Large card min height
        static let cardMinHeightLG: CGFloat = 200
        
        /// Navigation bar height
        static let navBarHeight: CGFloat = 44
        
        /// Tab bar height
        static let tabBarHeight: CGFloat = 49
        
        /// Bottom sheet handle width
        static let bottomSheetHandleWidth: CGFloat = 40
        
        /// Bottom sheet handle height
        static let bottomSheetHandleHeight: CGFloat = 4
        
        // MARK: - Animation
        
        /// Quick animation duration
        static let animationQuick: Double = 0.2
        
        /// Standard animation duration
        static let animationStandard: Double = 0.3
        
        /// Slow animation duration
        static let animationSlow: Double = 0.5
        
        /// Spring animation
        static let springAnimation = Animation.spring(
            response: 0.3,
            dampingFraction: 0.7
        )
        
        /// Ease in out animation
        static let easeAnimation = Animation.easeInOut(duration: animationStandard)
        
        /// Quick spring animation
        static let quickSpring = Animation.spring(
            response: 0.2,
            dampingFraction: 0.8
        )
        
        // MARK: - Screen Dimensions
        
        /// Maximum content width (for iPad)
        static let maxContentWidth: CGFloat = 768
        
        /// Minimum card width
        static let minCardWidth: CGFloat = 150
        
        /// Maximum modal width
        static let maxModalWidth: CGFloat = 500
        
        // MARK: - Grid
        
        /// Grid columns for compact size class
        static let gridColumnsCompact = 2
        
        /// Grid columns for regular size class
        static let gridColumnsRegular = 3
        
        /// Grid columns for iPad
        static let gridColumnsIPad = 4
    }
    
    // MARK: - Image Sizes
    
    struct ImageSize {
        /// Listing image aspect ratio (16:9)
        static let listingAspectRatio: CGFloat = 16/9
        
        /// Listing image minimum width
        static let listingMinWidth: CGFloat = 600
        
        /// Listing image minimum height
        static let listingMinHeight: CGFloat = 400
        
        /// Thumbnail size
        static let thumbnail: CGSize = CGSize(width: 80, height: 80)
        
        /// Small preview size
        static let previewSmall: CGSize = CGSize(width: 200, height: 200)
        
        /// Medium preview size
        static let previewMedium: CGSize = CGSize(width: 400, height: 400)
        
        /// Large preview size
        static let previewLarge: CGSize = CGSize(width: 800, height: 800)
        
        /// Maximum upload size (MB)
        static let maxUploadSizeMB: Double = 10
        
        /// JPEG compression quality
        static let compressionQuality: CGFloat = 0.8
    }
    
    // MARK: - Validation
    
    struct Validation {
        /// Minimum password length
        static let minPasswordLength = 8
        
        /// Maximum password length
        static let maxPasswordLength = 128
        
        /// Minimum item title length
        static let minTitleLength = 3
        
        /// Maximum item title length
        static let maxTitleLength = 100
        
        /// Minimum description length
        static let minDescriptionLength = 20
        
        /// Maximum description length
        static let maxDescriptionLength = 2000
        
        /// Required number of images for listing
        static let requiredImages = 3
        
        /// Maximum number of images for listing
        static let maxImages = 10
        
        /// Minimum rental days
        static let minRentalDays = 1
        
        /// Maximum rental days
        static let maxRentalDays = 90
        
        /// Minimum price per day
        static let minPricePerDay: Double = 1
        
        /// Maximum price per day
        static let maxPricePerDay: Double = 100000
    }
    
    // MARK: - Maps
    
    struct Maps {
        /// Default map zoom level
        static let defaultZoomLevel: Double = 13
        
        /// Default map span (in degrees)
        static let defaultSpan: Double = 0.05
        
        /// Location update interval (seconds)
        static let locationUpdateInterval: TimeInterval = 5
        
        /// Maximum location age (seconds)
        static let maxLocationAge: TimeInterval = 30
        
        /// Delivery partner marker size
        static let markerSize: CGFloat = 40
        
        /// Route line width
        static let routeLineWidth: CGFloat = 4
    }
    
    // MARK: - Pagination
    
    struct Pagination {
        /// Default page size for lists
        static let defaultPageSize = 20
        
        /// Maximum page size
        static let maxPageSize = 100
        
        /// Infinite scroll threshold (trigger when X items from end)
        static let infiniteScrollThreshold = 5
    }
    
    // MARK: - Timeouts
    
    struct Timeouts {
        /// Network request timeout
        static let networkRequest: TimeInterval = 30
        
        /// Image upload timeout
        static let imageUpload: TimeInterval = 60
        
        /// Realtime connection timeout
        static let realtimeConnection: TimeInterval = 10
        
        /// Toast display duration
        static let toast: TimeInterval = 3
        
        /// Alert auto-dismiss duration
        static let alertAutoDismiss: TimeInterval = 5
    }
}

// MARK: - Theme Mode

enum ThemeMode: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
}

// MARK: - Shadow Helper

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
    
    func apply(to view: some View) -> some View {
        view.shadow(color: color, radius: radius, x: x, y: y)
    }
}

// MARK: - Private Configuration Methods

extension Theme {
    
    private static func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Colors.surface)
        appearance.shadowColor = UIColor(Colors.border)
        
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(Colors.text),
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Colors.text),
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        
        UINavigationBar.appearance().tintColor = UIColor(Colors.primary)
    }
    
    private static func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Colors.surface)
        appearance.shadowColor = UIColor(Colors.border)
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        
        UITabBar.appearance().tintColor = UIColor(Colors.primary)
        UITabBar.appearance().unselectedItemTintColor = UIColor(Colors.textSecondary)
    }
    
    private static func configureTableView() {
        UITableView.appearance().backgroundColor = UIColor(Colors.background)
        UITableView.appearance().separatorColor = UIColor(Colors.border)
    }
}

// MARK: - Convenience View Modifiers

extension View {
    
    /// Apply theme card styling
    func themedCard() -> some View {
        self
            .padding(Theme.Spacing.cardPadding)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
            .shadow(
                color: Theme.Layout.shadowStandard.color,
                radius: Theme.Layout.shadowStandard.radius,
                x: Theme.Layout.shadowStandard.x,
                y: Theme.Layout.shadowStandard.y
            )
    }
    
    /// Apply theme primary button styling
    func themedPrimaryButton() -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.semibold)
            .foregroundColor(Theme.Colors.textOnPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Layout.buttonHeight)
            .background(Theme.Colors.primaryGradient)
            .cornerRadius(Theme.Layout.cornerRadius)
            .shadow(
                color: Theme.Colors.primary.opacity(0.3),
                radius: 8,
                x: 0,
                y: 4
            )
    }
    
    /// Apply theme secondary button styling
    func themedSecondaryButton() -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.semibold)
            .foregroundColor(Theme.Colors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Layout.buttonHeight)
            .background(Theme.Colors.primary.opacity(Theme.Layout.opacityLight))
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.primary, lineWidth: Theme.Layout.borderMedium)
            )
    }
    
    /// Apply theme text field styling
    func themedTextField() -> some View {
        self
            .padding(Theme.Spacing.textFieldHorizontal)
            .frame(height: Theme.Layout.textFieldHeight)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.border, lineWidth: Theme.Layout.borderStandard)
            )
    }
}

// MARK: - Preview

#Preview("Theme Overview") {
    ScrollView {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            // Colors
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Colors")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                HStack(spacing: Theme.Spacing.sm) {
                    ColorCircle(color: Theme.Colors.primary, name: "Primary")
                    ColorCircle(color: Theme.Colors.accent, name: "Accent")
                    ColorCircle(color: Theme.Colors.success, name: "Success")
                    ColorCircle(color: Theme.Colors.error, name: "Error")
                }
            }
            
            // Typography
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Typography")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Large Title")
                    .font(Theme.Typography.largeTitle)
                
                Text("Title")
                    .font(Theme.Typography.title)
                
                Text("Body Text")
                    .font(Theme.Typography.body)
                
                Text("Caption")
                    .font(Theme.Typography.caption)
            }
            
            // Buttons
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Buttons")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                Text("Primary Button")
                    .themedPrimaryButton()
                
                Text("Secondary Button")
                    .themedSecondaryButton()
            }
            
            // Cards
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Cards")
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Card Title")
                        .font(Theme.Typography.headline)
                    
                    Text("This is a themed card with standard styling applied.")
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .themedCard()
            }
        }
        .padding(Theme.Spacing.screenEdge)
    }
    .background(Theme.Colors.background)
}

struct ColorCircle: View {
    let color: Color
    let name: String
    
    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 50, height: 50)
            
            Text(name)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
}

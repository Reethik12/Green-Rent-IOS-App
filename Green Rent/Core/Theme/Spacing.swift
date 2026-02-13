//
//  Spacing.swift
//  GreenRent
//
//  Spacing constants for consistent layout throughout the app
//

import SwiftUI

extension Theme {
    struct Spacing {
        
        // MARK: - Base Spacing Units
        
        /// Extra extra small: 2pt
        static let xxs: CGFloat = 2
        
        /// Extra small: 4pt
        static let xs: CGFloat = 4
        
        /// Small: 8pt
        static let sm: CGFloat = 8
        
        /// Medium: 12pt
        static let md: CGFloat = 12
        
        /// Large: 16pt
        static let lg: CGFloat = 16
        
        /// Extra large: 20pt
        static let xl: CGFloat = 20
        
        /// Extra extra large: 24pt
        static let xxl: CGFloat = 24
        
        /// Extra extra extra large: 32pt
        static let xxxl: CGFloat = 32
        
        // MARK: - Semantic Spacing
        
        /// Spacing between items in a tight list or group
        static let compact: CGFloat = 4
        
        /// Standard spacing between related elements
        static let standard: CGFloat = 8
        
        /// Spacing between unrelated elements or sections
        static let section: CGFloat = 16
        
        /// Large section spacing (between major sections)
        static let largeSection: CGFloat = 24
        
        /// Extra large section spacing (between distinct content areas)
        static let extraLargeSection: CGFloat = 32
        
        // MARK: - Screen Padding
        
        /// Minimum screen edge padding (portrait)
        static let screenEdge: CGFloat = 16
        
        /// Screen edge padding for landscape
        static let screenEdgeLandscape: CGFloat = 24
        
        /// Safe area padding (additional to safe area insets)
        static let safeArea: CGFloat = 8
        
        /// Content padding (inside cards, containers)
        static let content: CGFloat = 16
        
        /// Modal/Sheet padding
        static let modal: CGFloat = 20
        
        // MARK: - Card Spacing
        
        /// Padding inside cards
        static let cardPadding: CGFloat = 16
        
        /// Spacing between cards in a list
        static let cardSpacing: CGFloat = 12
        
        /// Padding for compact cards
        static let cardPaddingCompact: CGFloat = 12
        
        /// Padding for expanded cards
        static let cardPaddingExpanded: CGFloat = 20
        
        // MARK: - List Spacing
        
        /// Spacing between list items
        static let listItem: CGFloat = 12
        
        /// Horizontal padding for list items
        static let listItemHorizontal: CGFloat = 16
        
        /// Vertical padding for list items
        static let listItemVertical: CGFloat = 12
        
        /// Spacing between list sections
        static let listSection: CGFloat = 24
        
        // MARK: - Grid Spacing
        
        /// Spacing between grid items (horizontal)
        static let gridHorizontal: CGFloat = 12
        
        /// Spacing between grid items (vertical)
        static let gridVertical: CGFloat = 12
        
        /// Minimum grid item size
        static let gridMinItemSize: CGFloat = 150
        
        // MARK: - Button Spacing
        
        /// Padding inside buttons (horizontal)
        static let buttonHorizontal: CGFloat = 20
        
        /// Padding inside buttons (vertical)
        static let buttonVertical: CGFloat = 12
        
        /// Spacing between buttons in a group
        static let buttonGroup: CGFloat = 12
        
        /// Icon-to-text spacing in buttons
        static let buttonIcon: CGFloat = 8
        
        // MARK: - Form Spacing
        
        /// Spacing between form fields
        static let formField: CGFloat = 16
        
        /// Spacing between form sections
        static let formSection: CGFloat = 24
        
        /// Padding inside text fields (horizontal)
        static let textFieldHorizontal: CGFloat = 16
        
        /// Padding inside text fields (vertical)
        static let textFieldVertical: CGFloat = 12
        
        /// Spacing between label and input field
        static let labelToField: CGFloat = 8
        
        // MARK: - Icon Spacing
        
        /// Spacing between icon and text (small)
        static let iconTextSmall: CGFloat = 4
        
        /// Spacing between icon and text (medium)
        static let iconTextMedium: CGFloat = 8
        
        /// Spacing between icon and text (large)
        static let iconTextLarge: CGFloat = 12
        
        // MARK: - Image Spacing
        
        /// Spacing around images in cards
        static let imageMargin: CGFloat = 12
        
        /// Spacing between images in a gallery
        static let imageGallery: CGFloat = 8
        
        /// Spacing for image thumbnails
        static let imageThumbnail: CGFloat = 4
        
        // MARK: - Navigation Bar Spacing
        
        /// Navigation bar title padding
        static let navBarTitle: CGFloat = 16
        
        /// Navigation bar button spacing
        static let navBarButton: CGFloat = 12
        
        /// Navigation bar height (custom)
        static let navBarHeight: CGFloat = 44
        
        // MARK: - Tab Bar Spacing
        
        /// Tab bar item padding
        static let tabBarItem: CGFloat = 8
        
        /// Tab bar height (custom)
        static let tabBarHeight: CGFloat = 49
        
        // MARK: - Chip Spacing
        
        /// Padding inside chips
        static let chipPadding: CGFloat = 12
        
        /// Spacing between chips
        static let chipSpacing: CGFloat = 8
        
        /// Vertical spacing for chip rows
        static let chipRowSpacing: CGFloat = 8
        
        // MARK: - Badge Spacing
        
        /// Padding inside badges
        static let badgePadding: CGFloat = 6
        
        /// Minimum badge size
        static let badgeMinSize: CGFloat = 20
        
        // MARK: - Divider Spacing
        
        /// Spacing around dividers
        static let divider: CGFloat = 16
        
        /// Spacing around thin dividers
        static let dividerThin: CGFloat = 8
        
        // MARK: - Modal Spacing
        
        /// Modal content padding
        static let modalContent: CGFloat = 20
        
        /// Bottom sheet handle spacing
        static let bottomSheetHandle: CGFloat = 8
        
        /// Bottom sheet content padding
        static let bottomSheetContent: CGFloat = 20
        
        // MARK: - Alert/Toast Spacing
        
        /// Alert padding
        static let alert: CGFloat = 16
        
        /// Toast padding
        static let toast: CGFloat = 12
        
        /// Spacing between alert elements
        static let alertElements: CGFloat = 12
        
        // MARK: - Specific Component Spacing
        
        /// Spacing for rating stars
        static let ratingStar: CGFloat = 4
        
        /// Spacing for price breakdown items
        static let priceBreakdown: CGFloat = 8
        
        /// Spacing for booking details
        static let bookingDetail: CGFloat = 12
        
        /// Spacing for chat messages
        static let chatMessage: CGFloat = 8
        
        /// Chat bubble padding
        static let chatBubblePadding: CGFloat = 12
        
        /// Spacing for profile sections
        static let profileSection: CGFloat = 20
        
        /// Spacing for listing detail sections
        static let listingSection: CGFloat = 16
        
        // MARK: - Search Bar Spacing
        
        /// Search bar padding
        static let searchBar: CGFloat = 12
        
        /// Search bar icon spacing
        static let searchBarIcon: CGFloat = 8
        
        // MARK: - Filter Spacing
        
        /// Filter button spacing
        static let filterButton: CGFloat = 8
        
        /// Filter section spacing
        static let filterSection: CGFloat = 20
        
        // MARK: - Map Spacing
        
        /// Map control padding
        static let mapControl: CGFloat = 16
        
        /// Map annotation padding
        static let mapAnnotation: CGFloat = 8
        
        // MARK: - Carousel Spacing
        
        /// Spacing between carousel items
        static let carousel: CGFloat = 12
        
        /// Carousel indicator spacing
        static let carouselIndicator: CGFloat = 6
        
        // MARK: - Empty State Spacing
        
        /// Empty state illustration to text spacing
        static let emptyStateIllustration: CGFloat = 24
        
        /// Empty state text to button spacing
        static let emptyStateButton: CGFloat = 20
        
        // MARK: - Loading State Spacing
        
        /// Spacing around loading indicators
        static let loadingIndicator: CGFloat = 16
        
        /// Loading text to spinner spacing
        static let loadingText: CGFloat = 12
        
        // MARK: - Verification Badge Spacing
        
        /// Verification badge offset
        static let verificationBadgeOffset: CGFloat = -4
        
        // MARK: - Avatar Spacing
        
        /// Spacing around avatars in lists
        static let avatar: CGFloat = 12
        
        /// Avatar to text spacing
        static let avatarToText: CGFloat = 12
        
        // MARK: - Keyboard Spacing
        
        /// Additional padding when keyboard is visible
        static let keyboard: CGFloat = 16
        
        // MARK: - Minimum Tappable Area
        
        /// Minimum tappable size (for accessibility)
        static let minTappable: CGFloat = 44
        
        // MARK: - Helper Methods
        
        /// Get spacing for a specific context
        static func spacing(for context: SpacingContext) -> CGFloat {
            switch context {
            case .tight:
                return xs
            case .compact:
                return sm
            case .standard:
                return md
            case .comfortable:
                return lg
            case .spacious:
                return xl
            }
        }
        
        /// Get horizontal padding based on screen size
        static func horizontalPadding(for geometry: GeometryProxy) -> CGFloat {
            let width = geometry.size.width
            
            if width < 375 { // iPhone SE
                return screenEdge
            } else if width < 414 { // Standard iPhones
                return screenEdge
            } else if width < 768 { // Large iPhones
                return screenEdge + 4
            } else { // iPads
                return screenEdgeLandscape
            }
        }
        
        /// Get grid spacing based on number of columns
        static func gridSpacing(columns: Int) -> CGFloat {
            switch columns {
            case 1:
                return listItem
            case 2:
                return gridHorizontal
            case 3...:
                return gridHorizontal - 2
            default:
                return gridHorizontal
            }
        }
        
        /// Calculate total padding (leading + trailing or top + bottom)
        static func totalPadding(_ padding: CGFloat) -> CGFloat {
            padding * 2
        }
    }
    
    // MARK: - Spacing Context
    
    enum SpacingContext {
        case tight      // Minimal spacing
        case compact    // Slightly more spacing
        case standard   // Default spacing
        case comfortable // More breathing room
        case spacious   // Maximum spacing
    }
}

// MARK: - Edge Insets Extension

extension EdgeInsets {
    
    /// Standard content insets
    static var content: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.content,
            leading: Theme.Spacing.content,
            bottom: Theme.Spacing.content,
            trailing: Theme.Spacing.content
        )
    }
    
    /// Card insets
    static var card: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.cardPadding,
            leading: Theme.Spacing.cardPadding,
            bottom: Theme.Spacing.cardPadding,
            trailing: Theme.Spacing.cardPadding
        )
    }
    
    /// Screen edge insets
    static var screenEdge: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.screenEdge,
            leading: Theme.Spacing.screenEdge,
            bottom: Theme.Spacing.screenEdge,
            trailing: Theme.Spacing.screenEdge
        )
    }
    
    /// List item insets
    static var listItem: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.listItemVertical,
            leading: Theme.Spacing.listItemHorizontal,
            bottom: Theme.Spacing.listItemVertical,
            trailing: Theme.Spacing.listItemHorizontal
        )
    }
    
    /// Button insets
    static var button: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.buttonVertical,
            leading: Theme.Spacing.buttonHorizontal,
            bottom: Theme.Spacing.buttonVertical,
            trailing: Theme.Spacing.buttonHorizontal
        )
    }
    
    /// Text field insets
    static var textField: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.textFieldVertical,
            leading: Theme.Spacing.textFieldHorizontal,
            bottom: Theme.Spacing.textFieldVertical,
            trailing: Theme.Spacing.textFieldHorizontal
        )
    }
    
    /// Modal insets
    static var modal: EdgeInsets {
        EdgeInsets(
            top: Theme.Spacing.modal,
            leading: Theme.Spacing.modal,
            bottom: Theme.Spacing.modal,
            trailing: Theme.Spacing.modal
        )
    }
    
    /// Zero insets (convenience)
    static var none: EdgeInsets {
        EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
    }
    
    /// Custom symmetric insets
    static func symmetric(horizontal: CGFloat = 0, vertical: CGFloat = 0) -> EdgeInsets {
        EdgeInsets(
            top: vertical,
            leading: horizontal,
            bottom: vertical,
            trailing: horizontal
        )
    }
    
    /// Custom all-sides insets
    static func all(_ value: CGFloat) -> EdgeInsets {
        EdgeInsets(
            top: value,
            leading: value,
            bottom: value,
            trailing: value
        )
    }
}

// MARK: - Preview

#Preview("Spacing Scale") {
    ScrollView {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Spacing Scale")
                .font(.title)
                .padding(.bottom, Theme.Spacing.md)
            
            // Base Units
            SpacingRow(name: "XXS", value: Theme.Spacing.xxs)
            SpacingRow(name: "XS", value: Theme.Spacing.xs)
            SpacingRow(name: "SM", value: Theme.Spacing.sm)
            SpacingRow(name: "MD", value: Theme.Spacing.md)
            SpacingRow(name: "LG", value: Theme.Spacing.lg)
            SpacingRow(name: "XL", value: Theme.Spacing.xl)
            SpacingRow(name: "XXL", value: Theme.Spacing.xxl)
            SpacingRow(name: "XXXL", value: Theme.Spacing.xxxl)
            
            Divider()
                .padding(.vertical, Theme.Spacing.md)
            
            // Semantic Spacing
            Text("Semantic Spacing")
                .font(.headline)
            
            SpacingRow(name: "Compact", value: Theme.Spacing.compact)
            SpacingRow(name: "Standard", value: Theme.Spacing.standard)
            SpacingRow(name: "Section", value: Theme.Spacing.section)
            SpacingRow(name: "Large Section", value: Theme.Spacing.largeSection)
            
            Divider()
                .padding(.vertical, Theme.Spacing.md)
            
            // Screen Padding
            Text("Screen Padding")
                .font(.headline)
            
            SpacingRow(name: "Screen Edge", value: Theme.Spacing.screenEdge)
            SpacingRow(name: "Content", value: Theme.Spacing.content)
            SpacingRow(name: "Modal", value: Theme.Spacing.modal)
        }
        .padding()
    }
}

struct SpacingRow: View {
    let name: String
    let value: CGFloat
    
    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            Text(name)
                .font(.subheadline)
                .frame(width: 120, alignment: .leading)
            
            Rectangle()
                .fill(Theme.Colors.primary)
                .frame(width: value, height: 24)
            
            Text("\(Int(value))pt")
                .font(.caption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Spacer()
        }
    }
}

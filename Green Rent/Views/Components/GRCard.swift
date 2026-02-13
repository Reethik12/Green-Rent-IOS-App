//
//  GRCard.swift
//  GreenRent
//
//  Reusable themed card container
//

import SwiftUI

struct GRCard<Content: View>: View {
    
    // MARK: - Style
    
    enum Style {
        case elevated
        case outline
        case subtle
        case danger
        case success
    }
    
    // MARK: - Properties
    
    let title: String?
    let subtitle: String?
    let icon: String?
    let badge: String?
    let style: Style
    let isSelectable: Bool
    let isSelected: Bool
    let isCompact: Bool
    let action: (() -> Void)?
    let content: () -> Content
    
    @State private var isPressed = false
    
    // MARK: - Init
    
    init(
        title: String? = nil,
        subtitle: String? = nil,
        icon: String? = nil,
        badge: String? = nil,
        style: Style = .elevated,
        isSelectable: Bool = false,
        isSelected: Bool = false,
        isCompact: Bool = false,
        action: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.badge = badge
        self.style = style
        self.isSelectable = isSelectable
        self.isSelected = isSelected
        self.isCompact = isCompact
        self.action = action
        self.content = content
    }
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if let action = action {
                Button(action: {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        isPressed = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            isPressed = false
                        }
                    }
                    action()
                }) {
                    cardBody
                }
                .buttonStyle(.plain)
            } else {
                cardBody
            }
        }
    }
    
    private var cardBody: some View {
        VStack(alignment: .leading, spacing: isCompact ? Theme.Spacing.xs : Theme.Spacing.sm) {
            if hasHeader {
                headerView
            }
            
            content()
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
        }
        .padding(isCompact ? Theme.Spacing.sm : Theme.Spacing.md)
        .background(backgroundColor)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .cornerRadius(Theme.Layout.cornerRadius)
        .shadow(
            color: shadowColor,
            radius: shadowRadius,
            x: 0,
            y: shadowYOffset
        )
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .overlay(selectionOverlay)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(accentColor)
                    .frame(width: 24, height: 24)
                    .padding(.top, 2)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                if let title = title {
                    Text(title)
                        .font(Theme.Typography.subheadline)
                        .foregroundColor(Theme.Colors.text)
                        .lineLimit(2)
                }
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            if let badge = badge {
                Text(badge)
                    .font(Theme.Typography.caption2)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(accentColor.opacity(0.12))
                    .foregroundColor(accentColor)
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
            } else if isSelectable {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundColor(isSelected ? Theme.Colors.primary : Theme.Colors.textSecondary)
            }
        }
        .padding(.bottom, isCompact ? Theme.Spacing.xs : Theme.Spacing.sm)
    }
    
    private var selectionOverlay: some View {
        Group {
            if isSelectable && isSelected {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.primary.opacity(0.8), lineWidth: 2)
            } else {
                EmptyView()
            }
        }
    }
    
    // MARK: - Computed
    
    private var hasHeader: Bool {
        title != nil || subtitle != nil || icon != nil || badge != nil || isSelectable
    }
    
    private var backgroundColor: Color {
        switch style {
        case .elevated:
            return Theme.Colors.surface
        case .outline:
            return Theme.Colors.surface
        case .subtle:
            return Theme.Colors.surface.opacity(0.7)
        case .danger:
            return Theme.Colors.error.opacity(0.07)
        case .success:
            return Theme.Colors.success.opacity(0.07)
        }
    }
    
    private var borderColor: Color {
        if isSelectable && isSelected {
            return Theme.Colors.primary
        }
        
        switch style {
        case .elevated:
            return Color.clear
        case .outline:
            return Theme.Colors.surfaceBorder
        case .subtle:
            return Theme.Colors.surfaceBorder.opacity(0.6)
        case .danger:
            return Theme.Colors.error.opacity(0.5)
        case .success:
            return Theme.Colors.success.opacity(0.5)
        }
    }
    
    private var borderWidth: CGFloat {
        switch style {
        case .outline, .danger, .success:
            return 1
        default:
            return 0
        }
    }
    
    private var shadowColor: Color {
        switch style {
        case .elevated:
            return Theme.Colors.shadowLow
        default:
            return .clear
        }
    }
    
    private var shadowRadius: CGFloat {
        style == .elevated ? 10 : 0
    }
    
    private var shadowYOffset: CGFloat {
        style == .elevated ? 4 : 0
    }
    
    private var accentColor: Color {
        switch style {
        case .danger:
            return Theme.Colors.error
        case .success:
            return Theme.Colors.success
        default:
            return Theme.Colors.primary
        }
    }
}

// MARK: - Convenience Builders

extension GRCard where Content == EmptyView {
    static func placeholder(
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        style: Style = .elevated
    ) -> GRCard {
        GRCard(
            title: title,
            subtitle: subtitle,
            icon: icon,
            style: style
        ) { EmptyView() }
    }
}

// MARK: - View Modifier

extension View {
    func grCardContainer(
        style: GRCard.Style = .elevated,
        isCompact: Bool = false
    ) -> some View {
        GRCard(
            style: style,
            isCompact: isCompact
        ) { self }
    }
}

// MARK: - Preview

#Preview("GRCard Variants") {
    ScrollView {
        VStack(spacing: Theme.Spacing.md) {
            GRCard(
                title: "Camera Listing",
                subtitle: "Canon EOS 90D • ₹500/day",
                icon: "camera.fill",
                badge: "Verified",
                style: .elevated,
                isSelectable: true,
                isSelected: true
            ) {
                Text("Perfect for weddings, events and travel shoots. Includes lens and extra battery.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            GRCard(
                title: "Payment Pending",
                subtitle: "Complete UPI payment to confirm your booking",
                icon: "clock.badge.exclamationmark",
                style: .outline
            ) {
                HStack {
                    Text("Tap to complete payment now")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            GRCard(
                title: "Booking Cancelled",
                subtitle: "Owner cancelled due to unavailability",
                icon: "xmark.octagon.fill",
                style: .danger,
                isCompact: true
            ) {
                EmptyView()
            }
            
            GRCard(
                title: "Great Job!",
                subtitle: "Your listing looks ready to publish",
                icon: "checkmark.seal.fill",
                style: .success,
                isCompact: false
            ) {
                Text("You can still edit photos, pricing and availability later from the Manage tab.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding()
        .background(Theme.Colors.background)
    }
}

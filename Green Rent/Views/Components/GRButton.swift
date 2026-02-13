//
//  GRButton.swift
//  GreenRent
//
//  Reusable themed button for primary actions
//

import SwiftUI

struct GRButton: View {
    
    // MARK: - Style
    
    enum Style {
        case primary
        case secondary
        case outline
        case destructive
        case ghost
    }
    
    // MARK: - Properties
    
    let title: String
    let style: Style
    let icon: String?
    let isLoading: Bool
    let isDisabled: Bool
    let fullWidth: Bool
    let action: () -> Void
    
    // MARK: - Init
    
    init(
        _ title: String,
        style: Style = .primary,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.icon = icon
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.fullWidth = fullWidth
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        Button(action: handleTap) {
            HStack(spacing: Theme.Spacing.xs) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.8)
                } else if let icon = icon {
                    Image(systemName: icon)
                }
                
                Text(title)
                    .font(Theme.Typography.bodyBold)
                    .lineLimit(1)
            }
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, Theme.Spacing.sm)
            .padding(.horizontal, fullWidth ? Theme.Spacing.md : Theme.Spacing.lg)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .cornerRadius(Theme.Layout.cornerRadiusCircular)
            .opacity(isDisabled || isLoading ? 0.7 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isLoading)
        }
        .disabled(isDisabled || isLoading)
    }
    
    // MARK: - Private Helpers
    
    private func handleTap() {
        guard !isDisabled, !isLoading else { return }
        action()
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return Theme.Colors.primary
        case .secondary:
            return Theme.Colors.surface
        case .outline:
            return .clear
        case .destructive:
            return Theme.Colors.error
        case .ghost:
            return .clear
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .secondary:
            return Theme.Colors.text
        case .outline:
            return Theme.Colors.primary
        case .destructive:
            return .white
        case .ghost:
            return Theme.Colors.textSecondary
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .outline:
            return Theme.Colors.primary.opacity(0.8)
        case .ghost:
            return Theme.Colors.surface.opacity(0.4)
        case .secondary:
            return Theme.Colors.surface.opacity(0)
        default:
            return .clear
        }
    }
    
    private var borderWidth: CGFloat {
        switch style {
        case .outline, .ghost:
            return 1
        default:
            return 0
        }
    }
}

// MARK: - Convenience Initialisers

extension GRButton {
    static func primary(
        _ title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) -> GRButton {
        GRButton(
            title,
            style: .primary,
            icon: icon,
            isLoading: isLoading,
            isDisabled: isDisabled,
            fullWidth: fullWidth,
            action: action
        )
    }
    
    static func secondary(
        _ title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) -> GRButton {
        GRButton(
            title,
            style: .secondary,
            icon: icon,
            isLoading: isLoading,
            isDisabled: isDisabled,
            fullWidth: fullWidth,
            action: action
        )
    }
    
    static func outline(
        _ title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) -> GRButton {
        GRButton(
            title,
            style: .outline,
            icon: icon,
            isLoading: isLoading,
            isDisabled: isDisabled,
            fullWidth: fullWidth,
            action: action
        )
    }
    
    static func destructive(
        _ title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) -> GRButton {
        GRButton(
            title,
            style: .destructive,
            icon: icon,
            isLoading: isLoading,
            isDisabled: isDisabled,
            fullWidth: fullWidth,
            action: action
        )
    }
}

// MARK: - Preview

#Preview("GRButton Styles") {
    VStack(spacing: Theme.Spacing.md) {
        GRButton.primary("Primary Action") { }
        GRButton.secondary("Secondary") { }
        GRButton.outline("Outline", icon: "leaf") { }
        GRButton.destructive("Delete", icon: "trash") { }
        GRButton("Loading...", style: .primary, isLoading: true) { }
        GRButton("Ghost", style: .ghost, fullWidth: false) { }
    }
    .padding()
    .background(Theme.Colors.background)
}

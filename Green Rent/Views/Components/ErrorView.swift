//
//  ErrorView.swift
//  GreenRent
//
//  Reusable error state view with retry action
//

import SwiftUI

struct ErrorView: View {
    
    // MARK: - Properties
    
    let title: String
    let message: String
    let actionTitle: String
    let icon: String
    let onRetry: () -> Void
    
    // Optional secondary action (like "Go Back" or "Contact Support")
    var secondaryActionTitle: String?
    var onSecondaryAction: (() -> Void)?
    
    // MARK: - Init
    
    init(
        title: String = "Something went wrong",
        message: String,
        actionTitle: String = "Try Again",
        icon: String = "exclamationmark.triangle.fill",
        onRetry: @escaping () -> Void,
        secondaryActionTitle: String? = nil,
        onSecondaryAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.icon = icon
        self.onRetry = onRetry
        self.secondaryActionTitle = secondaryActionTitle
        self.onSecondaryAction = onSecondaryAction
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            
            // Icon
            ZStack {
                Circle()
                    .fill(Theme.Colors.error.opacity(0.12))
                    .frame(width: 72, height: 72)
                
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(Theme.Colors.error)
            }
            .padding(.bottom, Theme.Spacing.sm)
            
            // Title & Message
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typography.title3)
                    .foregroundColor(Theme.Colors.text)
                
                Text(message)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            
            // Actions
            VStack(spacing: Theme.Spacing.sm) {
                Button(action: onRetry) {
                    Text(actionTitle)
                        .font(Theme.Typography.bodyBold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.Colors.primary)
                        .foregroundColor(.white)
                        .cornerRadius(Theme.Layout.cornerRadius)
                }
                
                if let secondaryTitle = secondaryActionTitle,
                   let secondaryAction = onSecondaryAction {
                    Button(action: secondaryAction) {
                        Text(secondaryTitle)
                            .font(Theme.Typography.body)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(Theme.Colors.surface)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .cornerRadius(Theme.Layout.cornerRadius)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background.ignoresSafeArea())
    }
}

// MARK: - Convenience Modifier

extension View {
    func errorOverlay(
        _ error: String?,
        actionTitle: String = "Try Again",
        retry: @escaping () -> Void
    ) -> some View {
        ZStack {
            self
            
            if let error = error {
                Color.black.opacity(0.15)
                    .ignoresSafeArea()
                
                ErrorView(
                    message: error,
                    actionTitle: actionTitle,
                    onRetry: retry
                )
                .transition(.opacity.combined(with: .scale))
            }
        }
    }
}

// MARK: - Preview

#Preview("Error View") {
    ErrorView(
        title: "Failed to load data",
        message: "We couldn’t connect to the server. Please check your internet connection and try again.",
        actionTitle: "Retry",
        onRetry: {},
        secondaryActionTitle: "Go Back",
        onSecondaryAction: {}
    )
    .background(Theme.Colors.background)
}

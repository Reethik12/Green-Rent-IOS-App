//
//  LoadingView.swift
//  GreenRent
//
//  Reusable loading indicators and skeletons
//

import SwiftUI

struct LoadingView: View {
    
    enum Style {
        case inline          // Small spinner + label
        case overlay         // Full-screen dimmed overlay
        case fullscreen      // Full screen, used for initial loads
    }
    
    let style: Style
    let message: String?
    let showsBackground: Bool
    
    init(
        style: Style = .inline,
        message: String? = nil,
        showsBackground: Bool = true
    ) {
        self.style = style
        self.message = message
        self.showsBackground = showsBackground
    }
    
    var body: some View {
        switch style {
        case .inline:
            inlineView
        case .overlay:
            overlayView
        case .fullscreen:
            fullscreenView
        }
    }
    
    // MARK: - Inline
    
    private var inlineView: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
            
            if let message = message {
                Text(message)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .padding(.horizontal, Theme.Spacing.sm)
        .background(
            showsBackground
            ? Theme.Colors.surface
                .cornerRadius(Theme.Layout.cornerRadiusSM)
            : nil
        )
    }
    
    // MARK: - Overlay
    
    private var overlayView: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            
            VStack(spacing: Theme.Spacing.md) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.1)
                
                if let message = message {
                    Text(message)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                }
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadiusXL)
            .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
        }
    }
    
    // MARK: - Fullscreen
    
    private var fullscreenView: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: Theme.Spacing.md) {
                GRSpinner(size: .large)
                
                Text(message ?? "Loading...")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
}

// MARK: - GreenRent Spinner

struct GRSpinner: View {
    
    enum Size {
        case small
        case medium
        case large
        
        var dimension: CGFloat {
            switch self {
            case .small: return 18
            case .medium: return 28
            case .large: return 40
            }
        }
        
        var lineWidth: CGFloat {
            switch self {
            case .small: return 2
            case .medium: return 3
            case .large: return 4
            }
        }
    }
    
    let size: Size
    let color: Color
    
    @State private var isAnimating = false
    
    init(size: Size = .medium, color: Color = Theme.Colors.primary) {
        self.size = size
        self.color = color
    }
    
    var body: some View {
        Circle()
            .trim(from: 0.18, to: 1.0)
            .stroke(style: StrokeStyle(lineWidth: size.lineWidth, lineCap: .round))
            .foregroundColor(color)
            .frame(width: size.dimension, height: size.dimension)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                .linear(duration: 0.9)
                    .repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

// MARK: - Skeleton Views

struct SkeletonView: View {
    
    enum Shape {
        case capsule
        case rounded
        case circle
    }
    
    let shape: Shape
    let width: CGFloat?
    let height: CGFloat
    
    @State private var phase: CGFloat = 0
    
    init(
        shape: Shape = .rounded,
        width: CGFloat? = nil,
        height: CGFloat = 16
    ) {
        self.shape = shape
        self.width = width
        self.height = height
    }
    
    var body: some View {
        geometryShape
            .frame(width: width, height: height)
            .redacted(reason: .placeholder)
            .modifier(Shimmer(phase: phase))
            .onAppear {
                withAnimation(
                    .linear(duration: 1.2)
                        .repeatForever(autoreverses: false)
                ) {
                    phase = 1
                }
            }
    }
    
    @ViewBuilder
    private var geometryShape: some View {
        switch shape {
        case .capsule:
            Capsule()
                .fill(Theme.Colors.surfaceBorder.opacity(0.6))
        case .rounded:
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM, style: .continuous)
                .fill(Theme.Colors.surfaceBorder.opacity(0.6))
        case .circle:
            Circle()
                .fill(Theme.Colors.surfaceBorder.opacity(0.6))
        }
    }
}

// MARK: - Shimmer Modifier

struct Shimmer: ViewModifier {
    var phase: CGFloat
    
    func body(content: Content) -> some View {
        content
            .overlay(
                shimmerGradient
                    .mask(content)
            )
    }
    
    private var shimmerGradient: LinearGradient {
        let base = Theme.Colors.surfaceBorder.opacity(0.4)
        let highlight = Color.white.opacity(0.7)
        
        return LinearGradient(
            colors: [base, highlight, base],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

// MARK: - Convenience

extension View {
    func loadingOverlay(isLoading: Bool, message: String? = nil) -> some View {
        ZStack {
            self
            
            if isLoading {
                LoadingView(style: .overlay, message: message)
                    .transition(.opacity)
            }
        }
    }
}

// MARK: - Previews

#Preview("Inline Loading") {
    VStack(spacing: Theme.Spacing.lg) {
        LoadingView(style: .inline, message: "Saving changes...")
        LoadingView(style: .inline, message: nil, showsBackground: false)
    }
    .padding()
    .background(Theme.Colors.background)
}

#Preview("Overlay Loading") {
    ZStack {
        GRCard {
            VStack(spacing: Theme.Spacing.md) {
                Text("Admin Actions")
                    .font(Theme.Typography.headline)
                Text("Reviewing listings…")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        }
        
        LoadingView(style: .overlay, message: "Processing…")
    }
    .background(Theme.Colors.background)
}

#Preview("Fullscreen Loading") {
    LoadingView(style: .fullscreen, message: "Preparing your GreenRent experience…")
}

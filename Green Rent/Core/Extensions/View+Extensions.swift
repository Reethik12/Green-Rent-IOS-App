//
//  View+Extensions.swift
//  GreenRent
//
//  View extensions for common modifiers and utilities
//

import SwiftUI

extension View {
    
    // MARK: - Conditional Modifiers
    
    /// Apply modifier conditionally
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// Apply modifier conditionally with else clause
    @ViewBuilder
    func `if`<TrueContent: View, FalseContent: View>(
        _ condition: Bool,
        if ifTransform: (Self) -> TrueContent,
        else elseTransform: (Self) -> FalseContent
    ) -> some View {
        if condition {
            ifTransform(self)
        } else {
            elseTransform(self)
        }
    }
    
    /// Apply modifier if optional value is not nil
    @ViewBuilder
    func ifLet<Value, Transform: View>(_ value: Value?, transform: (Self, Value) -> Transform) -> some View {
        if let value = value {
            transform(self, value)
        } else {
            self
        }
    }
    
    // MARK: - Card Styling
    
    /// Apply card styling with shadow and corner radius
    func cardStyle(
        padding: CGFloat = Theme.Spacing.md,
        cornerRadius: CGFloat = Theme.Layout.cornerRadius,
        shadowRadius: CGFloat = 4,
        shadowOpacity: Double = 0.1
    ) -> some View {
        self
            .padding(padding)
            .background(Theme.Colors.surface)
            .cornerRadius(cornerRadius)
            .shadow(
                color: Theme.Colors.shadow.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: 2
            )
    }
    
    /// Apply glass morphism effect (iOS 26 Liquid Glass style)
    func glassCard(
        cornerRadius: CGFloat = Theme.Layout.cornerRadius,
        blur: CGFloat = 10
    ) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.glassOverlay)
                    .background(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.glassBorder, lineWidth: 1)
            )
    }
    
    // MARK: - Button Styling
    
    /// Primary button style
    func primaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Theme.Colors.primary,
                        Theme.Colors.primary.darker(by: 0.1)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(Theme.Layout.cornerRadius)
            .shadow(color: Theme.Colors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
    }
    
    /// Secondary button style
    func secondaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.semibold)
            .foregroundColor(Theme.Colors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Theme.Colors.primary.opacity(0.1))
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.primary, lineWidth: 1.5)
            )
    }
    
    /// Outline button style
    func outlineButtonStyle(color: Color = Theme.Colors.primary) -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.medium)
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.clear)
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(color, lineWidth: 1.5)
            )
    }
    
    /// Destructive button style
    func destructiveButtonStyle() -> some View {
        self
            .font(Theme.Typography.body)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Theme.Colors.error)
            .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Text Field Styling
    
    /// Standard text field style
    func textFieldStyle(icon: String? = nil) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .frame(width: 20)
            }
            self
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border, lineWidth: 1)
        )
    }
    
    // MARK: - Loading States
    
    /// Show loading overlay
    func loading(_ isLoading: Bool) -> some View {
        self.overlay(
            Group {
                if isLoading {
                    LoadingView()
                }
            }
        )
    }
    
    /// Show shimmer loading effect
    func shimmer(active: Bool) -> some View {
        self.modifier(ShimmerModifier(isActive: active))
    }
    
    // MARK: - Corner Radius
    
    /// Apply corner radius to specific corners
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    // MARK: - Shadows
    
    /// Apply standard shadow
    func standardShadow(opacity: Double = 0.1, radius: CGFloat = 8, y: CGFloat = 4) -> some View {
        self.shadow(
            color: Color.black.opacity(opacity),
            radius: radius,
            x: 0,
            y: y
        )
    }
    
    /// Apply elevated shadow (more prominent)
    func elevatedShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.15),
            radius: 12,
            x: 0,
            y: 6
        )
    }
    
    // MARK: - Keyboard
    
    /// Hide keyboard on tap
    func hideKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
        }
    }
    
    // MARK: - Navigation
    
    /// Navigate to destination
    func navigate<Destination: View>(
        to destination: Destination,
        when condition: Binding<Bool>
    ) -> some View {
        self.background(
            NavigationLink(
                destination: destination,
                isActive: condition,
                label: { EmptyView() }
            )
            .hidden()
        )
    }
    
    // MARK: - Accessibility
    
    /// Add accessibility label and hint
    func accessibility(label: String, hint: String? = nil, traits: AccessibilityTraits = []) -> some View {
        self
            .accessibilityLabel(label)
            .if(hint != nil) { view in
                view.accessibilityHint(hint!)
            }
            .accessibilityAddTraits(traits)
    }
    
    // MARK: - Haptics
    
    /// Add haptic feedback on tap
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
        self.simultaneousGesture(
            TapGesture().onEnded {
                let impact = UIImpactFeedbackGenerator(style: style)
                impact.impactOccurred()
            }
        )
    }
    
    /// Add selection haptic feedback
    func selectionHaptic() -> some View {
        self.simultaneousGesture(
            TapGesture().onEnded {
                let selection = UISelectionFeedbackGenerator()
                selection.selectionChanged()
            }
        )
    }
    
    // MARK: - Badges
    
    /// Add badge to view
    func badge(_ count: Int, color: Color = Theme.Colors.error) -> some View {
        self.overlay(
            Group {
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .frame(minWidth: 20, minHeight: 20)
                        .background(color)
                        .clipShape(Circle())
                        .offset(x: 10, y: -10)
                }
            },
            alignment: .topTrailing
        )
    }
    
    // MARK: - Skeleton Loading
    
    /// Add skeleton loading placeholder
    func skeleton(active: Bool, radius: CGFloat = Theme.Layout.cornerRadius) -> some View {
        self
            .if(active) { view in
                view.overlay(
                    RoundedRectangle(cornerRadius: radius)
                        .fill(Theme.Colors.surface)
                        .shimmer(active: active)
                )
            }
    }
    
    // MARK: - Empty State
    
    /// Show empty state when collection is empty
    func emptyState<EmptyContent: View>(
        _ isEmpty: Bool,
        @ViewBuilder emptyContent: () -> EmptyContent
    ) -> some View {
        self.overlay(
            Group {
                if isEmpty {
                    emptyContent()
                }
            }
        )
    }
    
    // MARK: - Error Handling
    
    /// Show error alert
    func errorAlert(error: Binding<String?>) -> some View {
        self.alert("Error", isPresented: .constant(error.wrappedValue != nil)) {
            Button("OK") {
                error.wrappedValue = nil
            }
        } message: {
            if let errorMessage = error.wrappedValue {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Custom Alerts
    
    /// Show confirmation dialog
    func confirmationDialog(
        title: String,
        message: String? = nil,
        isPresented: Binding<Bool>,
        confirmTitle: String = "Confirm",
        confirmAction: @escaping () -> Void
    ) -> some View {
        self.alert(title, isPresented: isPresented) {
            Button(confirmTitle, role: .destructive, action: confirmAction)
            Button("Cancel", role: .cancel) {}
        } message: {
            if let message = message {
                Text(message)
            }
        }
    }
    
    // MARK: - Pull to Refresh
    
    /// Add pull to refresh (iOS 15+)
    @available(iOS 15.0, *)
    func refreshable(action: @escaping () async -> Void) -> some View {
        self.refreshable {
            await action()
        }
    }
    
    // MARK: - Dividers
    
    /// Add horizontal divider
    func horizontalDivider(padding: CGFloat = 0) -> some View {
        VStack(spacing: 0) {
            self
            Divider()
                .padding(.horizontal, padding)
        }
    }
    
    // MARK: - Tappable Area
    
    /// Expand tappable area
    func expandTappableArea(by amount: CGFloat = 20) -> some View {
        self.contentShape(
            Rectangle().inset(by: -amount)
        )
    }
    
    // MARK: - Measurement
    
    /// Read view size
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
    
    // MARK: - Navigation Bar
    
    /// Hide navigation bar
    func hideNavigationBar() -> some View {
        self.navigationBarHidden(true)
    }
    
    /// Configure navigation bar appearance
    func navigationBarAppearance(
        backgroundColor: Color = Theme.Colors.surface,
        titleColor: Color = Theme.Colors.text
    ) -> some View {
        self.onAppear {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(backgroundColor)
            appearance.titleTextAttributes = [.foregroundColor: UIColor(titleColor)]
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(titleColor)]
            
            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance
        }
    }
    
    // MARK: - Safe Area
    
    /// Ignore safe area for specific edges
    func ignoreSafeArea(edges: Edge.Set = .all) -> some View {
        self.edgesIgnoringSafeArea(edges)
    }
    
    // MARK: - Animations
    
    /// Apply spring animation
    func springAnimation() -> some View {
        self.animation(.spring(response: 0.3, dampingFraction: 0.7), value: UUID())
    }
    
    /// Apply easeInOut animation
    func easeAnimation(duration: Double = 0.3) -> some View {
        self.animation(.easeInOut(duration: duration), value: UUID())
    }
    
    // MARK: - Debug
    
    /// Print view hierarchy for debugging
    func debug() -> some View {
        print(Mirror(reflecting: self).subjectType)
        return self
    }
    
    /// Show border for layout debugging
    func debugBorder(_ color: Color = .red, width: CGFloat = 1) -> some View {
        self.border(color, width: width)
    }
}

// MARK: - Custom Shapes

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Shimmer Modifier

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    let isActive: Bool
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isActive {
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0),
                                Color.white.opacity(0.3),
                                Color.white.opacity(0)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 2)
                        .offset(x: -geometry.size.width + phase * geometry.size.width * 2)
                        .onAppear {
                            withAnimation(
                                Animation.linear(duration: 1.5)
                                    .repeatForever(autoreverses: false)
                            ) {
                                phase = 1
                            }
                        }
                    }
                }
            )
            .clipped()
    }
}

// MARK: - Preference Keys

struct SizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - Loading View

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: Theme.Spacing.md) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.primary))
                    .scaleEffect(1.5)
                
                Text("Loading...")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.text)
            }
            .padding(Theme.Spacing.xl)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
            .shadow(radius: 10)
        }
    }
}

// MARK: - View Modifiers for Common Patterns

extension View {
    /// Apply GreenRent standard list item styling
    func listItemStyle() -> some View {
        self
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    /// Apply verification badge
    func verificationBadge(isVerified: Bool) -> some View {
        self.overlay(
            Group {
                if isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(Color.verifiedBadge)
                        .background(
                            Circle()
                                .fill(Color.white)
                                .frame(width: 18, height: 18)
                        )
                        .offset(x: -5, y: -5)
                }
            },
            alignment: .topTrailing
        )
    }
    
    /// Apply rating display
    func ratingOverlay(rating: Double) -> some View {
        self.overlay(
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption2)
                Text(String(format: "%.1f", rating))
                    .font(.caption2)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.black.opacity(0.7))
            .cornerRadius(8)
            .padding(8),
            alignment: .topLeading
        )
    }
}

// MARK: - Preview Helpers

#Preview("Card Style") {
    VStack(spacing: 20) {
        Text("Standard Card")
            .cardStyle()
        
        Text("Glass Card")
            .glassCard()
    }
    .padding()
    .background(Theme.Colors.background)
}

#Preview("Button Styles") {
    VStack(spacing: 16) {
        Text("Primary")
            .primaryButtonStyle()
        
        Text("Secondary")
            .secondaryButtonStyle()
        
        Text("Outline")
            .outlineButtonStyle()
        
        Text("Destructive")
            .destructiveButtonStyle()
    }
    .padding()
}

#Preview("Loading States") {
    VStack(spacing: 20) {
        Rectangle()
            .frame(height: 100)
            .shimmer(active: true)
        
        Rectangle()
            .frame(height: 100)
            .skeleton(active: true)
    }
    .padding()
}

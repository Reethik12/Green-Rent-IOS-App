//
//  ProfileView.swift
//  GreenRent
//
//  User profile, stats and account settings
//

import SwiftUI

struct ProfileView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel = ProfileViewModel()
    
    // MARK: - State
    
    @State private var showEditProfile = false
    @State private var showVerificationSheet = false
    @State private var showWalletSheet = false
    @State private var showLogoutConfirm = false
    @State private var showDeleteConfirm = false
    @State private var isInitialLoad = true
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header
                    
                    if let error = viewModel.error ?? authVM.error {
                        ScrollView {
                            VStack(spacing: Theme.Spacing.lg) {
                                ErrorView(message: error)
                                
                                GRButton(
                                    title: "Retry",
                                    style: .primary,
                                    size: .medium,
                                    icon: "arrow.clockwise"
                                ) {
                                    Task {
                                        await reload()
                                    }
                                }
                            }
                            .padding()
                        }
                    } else if user == nil && !(viewModel.isLoading || authVM.isLoading) {
                        notLoggedInState
                    } else {
                        content
                    }
                }
                
                if viewModel.isLoading || authVM.isLoading, isInitialLoad {
                    LoadingView(message: "Loading your profile…")
                }
            }
            .task {
                if isInitialLoad {
                    await reload()
                    isInitialLoad = false
                }
            }
            .alert("Success", isPresented: Binding(
                get: { (viewModel.successMessage ?? authVM.successMessage) != nil },
                set: { _ in
                    viewModel.successMessage = nil
                    authVM.successMessage = nil
                })
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.successMessage ?? authVM.successMessage ?? "")
            }
            .confirmationDialog(
                "Sign out of GreenRent?",
                isPresented: $showLogoutConfirm,
                titleVisibility: .visible
            ) {
                Button("Sign out", role: .destructive) {
                    Task {
                        await authVM.signOut()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog(
                "Delete your GreenRent account?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete account", role: .destructive) {
                    Task {
                        await authVM.deleteAccount()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // MARK: - Derived User
    
    private var user: User? {
        viewModel.user ?? authVM.currentUser
    }
    
    // MARK: - Header
    
    private var header: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Text("Profile")
                    .font(Theme.Typography.title2)
                
                Spacer()
                
                if user != nil {
                    Button {
                        showEditProfile = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Theme.Colors.surface)
                            )
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.lg)
            
            Divider()
                .padding(.horizontal, Theme.Spacing.lg)
        }
        .background(Theme.Colors.background)
    }
    
    // MARK: - Content
    
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: Theme.Spacing.lg) {
                if let user {
                    profileHeader(user: user)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.top, Theme.Spacing.md)
                    
                    statsSection(user: user)
                        .padding(.horizontal, Theme.Spacing.lg)
                    
                    walletSection(user: user)
                        .padding(.horizontal, Theme.Spacing.lg)
                    
                    verificationSection(user: user)
                        .padding(.horizontal, Theme.Spacing.lg)
                    
                    settingsSection
                        .padding(.horizontal, Theme.Spacing.lg)
                    
                    dangerZoneSection
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.bottom, Theme.Spacing.xl)
                }
            }
        }
        .refreshable {
            await reload()
        }
    }
    
    // MARK: - Profile Header
    
    private func profileHeader(user: User) -> some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.md) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(Theme.Colors.primary.opacity(0.15))
                            .frame(width: 64, height: 64)
                        
                        if user.hasAvatar {
                            // Placeholder for actual AsyncImage
                            Text(user.initials)
                                .font(Theme.Typography.title3)
                                .foregroundColor(Theme.Colors.primary)
                        } else {
                            Text(user.initials)
                                .font(Theme.Typography.title3)
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Text(user.name)
                                .font(Theme.Typography.headline)
                                .lineLimit(1)
                            
                            ForEach(user.badges, id: \.text) { badge in
                                Image(systemName: badge.icon)
                                    .font(.caption2)
                                    .foregroundColor(badge.color)
                            }
                        }
                        
                        if user.ratingCount > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(Theme.Colors.ratingFilled)
                                
                                Text(String(format: "%.1f", user.rating))
                                    .font(Theme.Typography.caption)
                                
                                Text("(\(user.ratingCount))")
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        } else {
                            Text("No ratings yet")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        if let location = user.locationString {
                            HStack(spacing: 6) {
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.caption2)
                                
                                Text(location)
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        
                        Text("Member for \(user.memberSinceString)")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                }
                
                if let bio = user.bio {
                    Text(bio)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                HStack(spacing: Theme.Spacing.lg) {
                    profileStat(value: "\(user.itemsListed)", label: "Listed")
                    profileStat(value: "\(user.completedBookings)", label: "Completed")
                    profileStat(value: "\(user.itemsRented)", label: "Rented")
                }
                
                trustScoreRow(user: user)
            }
        }
    }
    
    private func profileStat(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.Typography.body)
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.text)
            
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    private func trustScoreRow(user: User) -> some View {
        GRCard(innerPadding: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Trust score")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    HStack(spacing: 6) {
                        Text("\(user.trustScore)/100")
                            .font(Theme.Typography.body)
                            .fontWeight(.semibold)
                            .foregroundColor(user.trustLevel.color)
                        
                        Text(user.trustLevel.rawValue)
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(user.trustLevel.color.opacity(0.12))
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Profile completion")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    ProgressView(value: Double(user.profileCompletionPercentage), total: 100)
                        .tint(Theme.Colors.primary)
                        .frame(width: 120)
                    
                    Text("\(user.profileCompletionPercentage)% complete")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    // MARK: - Stats Section
    
    private func statsSection(user: User) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Activity")
                .font(Theme.Typography.subheadline)
                .padding(.horizontal, Theme.Spacing.xs)
            
            GRCard {
                VStack(spacing: Theme.Spacing.md) {
                    HStack {
                        statRow(
                            icon: "clock.badge.checkmark",
                            title: "On-time returns",
                            value: "Coming soon"
                        )
                        Spacer()
                    }
                    
                    Divider()
                    
                    HStack {
                        statRow(
                            icon: "hand.thumbsup.fill",
                            title: "Positive reviews",
                            value: user.ratingCount > 0 ? "Most are positive" : "No reviews yet"
                        )
                        Spacer()
                    }
                }
            }
        }
    }
    
    private func statRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(Theme.Colors.primary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typography.caption)
                
                Text(value)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    // MARK: - Wallet
    
    private func walletSection(user: User) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Wallet & Payments")
                .font(Theme.Typography.subheadline)
                .padding(.horizontal, Theme.Spacing.xs)
            
            GRCard {
                HStack(spacing: Theme.Spacing.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("GreenRent wallet")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Text(user.formattedWalletBalance)
                            .font(Theme.Typography.headline)
                        
                        Text("Use wallet balance for quick bookings.")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: Theme.Spacing.sm) {
                        GRButton(
                            title: "Add funds",
                            style: .primary,
                            size: .small
                        ) {
                            showWalletSheet = true
                        }
                        
                        GRButton(
                            title: "View history",
                            style: .secondary,
                            size: .small
                        ) {
                            // Navigate to wallet history (to be implemented)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Verification
    
    private func verificationSection(user: User) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Verification")
                .font(Theme.Typography.subheadline)
                .padding(.horizontal, Theme.Spacing.xs)
            
            GRCard {
                VStack(spacing: Theme.Spacing.sm) {
                    verificationRow(
                        icon: "envelope.fill",
                        title: "Email",
                        isVerified: user.isEmailVerified
                    )
                    
                    Divider()
                    
                    verificationRow(
                        icon: "phone.fill",
                        title: "Phone number",
                        isVerified: user.isPhoneVerified,
                        actionTitle: user.isPhoneVerified ? nil : "Verify",
                        action: {
                            Task {
                                await authVM.sendPhoneOTP()
                                viewModel.successMessage = authVM.successMessage
                                viewModel.error = authVM.error
                            }
                        }
                    )
                    
                    Divider()
                    
                    verificationRow(
                        icon: "person.badge.shield.checkmark.fill",
                        title: "Identity verification",
                        isVerified: user.verificationStatus == .approved,
                        statusText: user.verificationStatus.displayName,
                        actionTitle: user.verificationStatus == .approved ? nil : "Submit",
                        action: {
                            showVerificationSheet = true
                        }
                    )
                }
            }
        }
    }
    
    private func verificationRow(
        icon: String,
        title: String,
        isVerified: Bool,
        statusText: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(isVerified ? Theme.Colors.success : Theme.Colors.textSecondary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typography.caption)
                
                Text(statusText ?? (isVerified ? "Verified" : "Not verified"))
                    .font(Theme.Typography.caption2)
                    .foregroundColor(
                        isVerified ? Theme.Colors.success : Theme.Colors.textSecondary
                    )
            }
            
            Spacer()
            
            if let actionTitle, let action {
                Button(actionTitle) {
                    action()
                }
                .font(Theme.Typography.caption2)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Theme.Colors.surfaceSecondary)
                )
            } else if isVerified {
                Image(systemName: "checkmark.seal.fill")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.success)
            }
        }
    }
    
    // MARK: - Settings
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("App settings")
                .font(Theme.Typography.subheadline)
                .padding(.horizontal, Theme.Spacing.xs)
            
            GRCard {
                VStack(spacing: 0) {
                    settingsRow(
                        icon: "bell.badge.fill",
                        title: "Notifications",
                        subtitle: "Booking updates, messages and offers"
                    ) {
                        // Navigate to notification settings
                    }
                    
                    Divider()
                    
                    settingsRow(
                        icon: "paintbrush.pointed.fill",
                        title: "Appearance",
                        subtitle: "App theme and layout"
                    ) {
                        // Navigate to theme settings
                    }
                    
                    Divider()
                    
                    settingsRow(
                        icon: "lock.fill",
                        title: "Privacy & Security",
                        subtitle: "Manage data and permissions"
                    ) {
                        // Navigate to privacy settings
                    }
                    
                    Divider()
                    
                    settingsRow(
                        icon: "questionmark.circle.fill",
                        title: "Help & Support",
                        subtitle: "FAQs, contact support"
                    ) {
                        // Navigate to help center
                    }
                    
                    Divider()
                    
                    settingsRow(
                        icon: "info.circle.fill",
                        title: "About GreenRent",
                        subtitle: "Version, terms & policies"
                    ) {
                        // Navigate to about screen
                    }
                }
            }
        }
    }
    
    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(Theme.Colors.primary)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                    
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .padding(.vertical, 10)
        }
    }
    
    // MARK: - Danger Zone
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Account")
                .font(Theme.Typography.subheadline)
                .padding(.horizontal, Theme.Spacing.xs)
            
            GRCard {
                VStack(spacing: Theme.Spacing.sm) {
                    GRButton(
                        title: "Sign out",
                        style: .secondaryDestructive,
                        size: .medium,
                        icon: "rectangle.portrait.and.arrow.right"
                    ) {
                        showLogoutConfirm = true
                    }
                    
                    GRButton(
                        title: "Delete account",
                        style: .destructive,
                        size: .medium,
                        icon: "trash"
                    ) {
                        showDeleteConfirm = true
                    }
                }
            }
        }
    }
    
    // MARK: - Not Logged In
    
    private var notLoggedInState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer()
            
            Image(systemName: "person.crop.circle.badge.exclam")
                .font(.system(size: 42))
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
            
            Text("You're not signed in")
                .font(Theme.Typography.subheadline)
            
            Text("Sign in to manage your bookings, listings and profile.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
            
            VStack(spacing: Theme.Spacing.sm) {
                NavigationLink {
                    LoginView()
                } label: {
                    GRButton(
                        title: "Sign in",
                        style: .primary,
                        size: .large
                    ) {}
                }
                .buttonStyle(.plain)
                
                NavigationLink {
                    SignupView()
                } label: {
                    GRButton(
                        title: "Create an account",
                        style: .secondary,
                        size: .large
                    ) {}
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    
    private func reload() async {
        await authVM.refreshProfile()
        await viewModel.loadProfile()
    }
}

// MARK: - Preview

#Preview("ProfileView") {
    ProfileView()
        .environmentObject(AuthViewModel.preview)
        .background(Theme.Colors.background)
}

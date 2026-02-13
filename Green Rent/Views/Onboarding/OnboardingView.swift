//
//  OnboardingView.swift
//  GreenRent
//
//  Multi-step onboarding for GreenRent
//

import SwiftUI

struct OnboardingView: View {
    
    // MARK: - State
    
    @State private var currentIndex = 0
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            title: "Rent, don't buy",
            subtitle: "Save money and reduce waste by renting quality household items from people around you.",
            icon: "leaf.circle.fill"
        ),
        OnboardingPage(
            id: 1,
            title: "Trustworthy community",
            subtitle: "Verified profiles, transparent ratings, and secure bookings keep every rental safe.",
            icon: "person.2.circle.fill"
        ),
        OnboardingPage(
            id: 2,
            title: "Smart delivery options",
            subtitle: "Pickup nearby or get items delivered with live tracking for eligible listings.",
            icon: "bicycle.circle.fill"
        ),
        OnboardingPage(
            id: 3,
            title: "Earn from idle items",
            subtitle: "List your rarely used items, set your price, and earn extra income sustainably.",
            icon: "indianrupeesign.circle.fill"
        )
    ]
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: Theme.Spacing.lg) {
                    header
                    
                    TabView(selection: $currentIndex) {
                        ForEach(pages) { page in
                            OnboardingPageView(page: page)
                                .tag(page.id)
                                .padding(.horizontal, Theme.Spacing.xl)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.easeInOut(duration: 0.25), value: currentIndex)
                    
                    indicatorDots
                    
                    footerButtons
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.bottom, Theme.Spacing.lg)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // MARK: - Sections
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome to")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("GreenRent")
                    .font(Theme.Typography.title2)
            }
            
            Spacer()
            
            Button {
                finishOnboarding()
            } label: {
                Text("Skip")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.xl)
    }
    
    private var indicatorDots: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(pages.indices, id: \.self) { index in
                Capsule()
                    .fill(index == currentIndex ? Theme.Colors.primary : Theme.Colors.surfaceSecondary)
                    .frame(width: index == currentIndex ? 22 : 8, height: 8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentIndex)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
    
    private var footerButtons: some View {
        VStack(spacing: Theme.Spacing.sm) {
            GRButton(
                title: currentIndex == pages.count - 1 ? "Get started" : "Next",
                style: .primary,
                size: .large,
                icon: "arrow.right.circle.fill"
            ) {
                if currentIndex < pages.count - 1 {
                    withAnimation {
                        currentIndex += 1
                    }
                } else {
                    finishOnboarding()
                }
            }
            
            NavigationLink {
                LoginView()
            } label: {
                Text("Already have an account? Sign in")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.primary)
            }
            .padding(.top, Theme.Spacing.xs)
        }
    }
    
    // MARK: - Helpers
    
    private func finishOnboarding() {
        hasSeenOnboarding = true
    }
}

// MARK: - Page Model

struct OnboardingPage: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let icon: String
}

// MARK: - Page View

private struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Theme.Colors.primary.opacity(0.08))
                    .frame(width: 220, height: 220)
                
                Circle()
                    .strokeBorder(Theme.Colors.primary.opacity(0.15), lineWidth: 2)
                    .frame(width: 260, height: 260)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80))
                    .foregroundColor(Theme.Colors.primary)
            }
            .padding(.bottom, Theme.Spacing.md)
            
            VStack(spacing: Theme.Spacing.md) {
                Text(page.title)
                    .font(Theme.Typography.title3)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview("OnboardingView") {
    OnboardingView()
        .environment(\.colorScheme, .light)
}

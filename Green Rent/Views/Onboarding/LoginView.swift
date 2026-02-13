//
//  LoginView.swift
//  GreenRent
//
//  Login screen for GreenRent
//

import SwiftUI

struct LoginView: View {
    
    // MARK: - View Model
    
    @StateObject private var viewModel: AuthViewModel
    
    init(viewModel: AuthViewModel = AuthViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.Spacing.xl) {
                        headerSection
                        formSection
                        footerSection
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.top, Theme.Spacing.xl * 1.2)
                    .padding(.bottom, Theme.Spacing.xl)
                }
                
                if let error = viewModel.error {
                    VStack {
                        Spacer()
                        ErrorView(message: error)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.bottom, Theme.Spacing.lg)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                if viewModel.isLoading {
                    LoadingView(message: "Signing in…")
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.showPasswordResetSheet) {
                PasswordResetSheet(viewModel: viewModel)
            }
            .task {
                viewModel.checkAuthState()
            }
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        VStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Theme.Colors.primary.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(Theme.Colors.primary)
            }
            .padding(.bottom, Theme.Spacing.sm)
            
            Text("Welcome back")
                .font(Theme.Typography.title2)
            
            Text("Sign in to rent or list sustainable household items.")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var formSection: some View {
        VStack(spacing: Theme.Spacing.md) {
            GRTextField(
                title: "Email",
                placeholder: "you@example.com",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                error: viewModel.emailError,
                leadingIcon: "envelope"
            )
            
            GRTextField(
                title: "Password",
                placeholder: "Enter your password",
                text: $viewModel.password,
                keyboardType: .default,
                textContentType: .password,
                isSecure: !viewModel.showPassword,
                error: viewModel.passwordError,
                leadingIcon: "lock",
                trailingIcon: viewModel.showPassword ? "eye.slash" : "eye",
                onTrailingIconTap: {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        viewModel.showPassword.toggle()
                    }
                }
            )
            
            HStack {
                Toggle(isOn: $viewModel.rememberMe) {
                    Text("Remember me")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .tint(Theme.Colors.primary)
                
                Spacer()
                
                Button {
                    viewModel.resetEmail = viewModel.email
                    viewModel.showPasswordResetSheet = true
                } label: {
                    Text("Forgot password?")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.primary)
                }
            }
            .padding(.top, Theme.Spacing.xs)
            
            GRButton(
                title: "Sign in",
                style: .primary,
                size: .large,
                icon: "arrow.right.circle.fill",
                isLoading: viewModel.isLoading,
                isDisabled: !viewModel.isLoginFormValid || viewModel.isLoading
            ) {
                Task {
                    await viewModel.signIn()
                }
            }
            .padding(.top, Theme.Spacing.sm)
            
            if Constants.Demo.enabled {
                GRButton(
                    title: "Use demo account",
                    style: .ghost,
                    size: .medium,
                    icon: "wand.and.stars"
                ) {
                    withAnimation {
                        viewModel.fillDemoCredentials()
                    }
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadiusXL)
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }
    
    private var footerSection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let success = viewModel.successMessage, !success.isEmpty {
                Text(success)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.success)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, Theme.Spacing.sm)
            }
            
            HStack(spacing: 4) {
                Text("New to GreenRent?")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                NavigationLink {
                    SignupView(authViewModel: viewModel)
                } label: {
                    Text("Create an account")
                        .font(Theme.Typography.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.primary)
                        .underline()
                }
            }
        }
    }
}

// MARK: - Password Reset Sheet

private struct PasswordResetSheet: View {
    @ObservedObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Reset password")
                        .font(Theme.Typography.title3)
                    
                    Text("Enter your account email and we will send you a reset link.")
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                GRTextField(
                    title: "Email",
                    placeholder: "you@example.com",
                    text: $viewModel.resetEmail,
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress,
                    leadingIcon: "envelope"
                )
                
                GRButton(
                    title: "Send reset link",
                    style: .primary,
                    size: .large,
                    icon: "paperplane.fill",
                    isLoading: viewModel.isLoading
                ) {
                    Task {
                        await viewModel.sendPasswordReset()
                    }
                }
                
                if let error = viewModel.error {
                    ErrorView(message: error)
                } else if viewModel.passwordResetSent {
                    Text("If this email is registered, you will receive a reset link shortly.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.Colors.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Placeholder SignupView

// You can replace this with your full signup view implementation.
struct SignupView: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        Text("SignupView placeholder")
            .font(Theme.Typography.body)
            .foregroundColor(Theme.Colors.textSecondary)
            .navigationTitle("Sign up")
    }
}

// MARK: - Preview

#Preview("Login View") {
    LoginView(viewModel: .preview)
        .environment(\.colorScheme, .light)
}

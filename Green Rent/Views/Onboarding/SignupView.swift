//
//  SignupView.swift
//  GreenRent
//
//  Email / password signup screen
//

import SwiftUI

struct SignupView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Focus
    
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case name
        case email
        case phone
        case password
        case confirmPassword
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: Theme.Spacing.lg) {
                            if let error = authVM.error {
                                ErrorView(message: error)
                            }
                            
                            if let success = authVM.successMessage {
                                Text(success)
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.Colors.success)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, Theme.Spacing.md)
                            }
                            
                            formFields
                            
                            termsView
                            
                            signupButton
                            
                            loginLink
                        }
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.vertical, Theme.Spacing.lg)
                    }
                }
                
                if authVM.isLoading {
                    LoadingView(message: "Creating your account…")
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // MARK: - Sections
    
    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Theme.Colors.surface)
                        )
                }
                
                Spacer()
            }
            
            Text("Create your account")
                .font(Theme.Typography.title2)
                .padding(.top, Theme.Spacing.md)
            
            Text("Join GreenRent to rent and share quality items in your community.")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.xl)
    }
    
    private var formFields: some View {
        VStack(spacing: Theme.Spacing.md) {
            // Name
            GRTextField(
                title: "Full name",
                placeholder: "Enter your full name",
                icon: "person.fill",
                text: $authVM.name,
                isSecure: false,
                keyboardType: .default,
                textContentType: .name,
                submitLabel: .next
            ) {
                focusedField = .email
            }
            .focused($focusedField, equals: .name)
            
            if let nameError = authVM.nameError {
                validationText(nameError)
            }
            
            // Email
            GRTextField(
                title: "Email",
                placeholder: "name@example.com",
                icon: "envelope.fill",
                text: $authVM.email,
                isSecure: false,
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                submitLabel: .next
            ) {
                focusedField = .phone
            }
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .focused($focusedField, equals: .email)
            
            if let emailError = authVM.emailError {
                validationText(emailError)
            }
            
            // Phone (optional)
            GRTextField(
                title: "Phone (optional)",
                placeholder: "10-digit mobile number",
                icon: "phone.fill",
                text: $authVM.phone,
                isSecure: false,
                keyboardType: .numberPad,
                textContentType: .telephoneNumber,
                submitLabel: .next
            ) {
                focusedField = .password
            }
            .focused($focusedField, equals: .phone)
            
            if let phoneError = authVM.phoneError {
                validationText(phoneError)
            }
            
            // Password
            GRTextField(
                title: "Password",
                placeholder: "Minimum 8 characters",
                icon: "lock.fill",
                text: $authVM.password,
                isSecure: !authVM.showPassword,
                keyboardType: .default,
                textContentType: .newPassword,
                submitLabel: .next
            ) {
                focusedField = .confirmPassword
            }
            .focused($focusedField, equals: .password)
            .overlay(alignment: .trailing) {
                Button {
                    authVM.showPassword.toggle()
                } label: {
                    Image(systemName: authVM.showPassword ? "eye.slash.fill" : "eye.fill")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.trailing, Theme.Spacing.sm)
                }
            }
            
            if let passwordError = authVM.passwordError {
                validationText(passwordError)
            } else {
                PasswordStrengthView(strength: authVM.getPasswordStrength())
            }
            
            // Confirm password
            GRTextField(
                title: "Confirm password",
                placeholder: "Re-enter your password",
                icon: "lock.rotation.open",
                text: $authVM.confirmPassword,
                isSecure: !authVM.showConfirmPassword,
                keyboardType: .default,
                textContentType: .newPassword,
                submitLabel: .done
            ) {
                focusedField = nil
            }
            .focused($focusedField, equals: .confirmPassword)
            .overlay(alignment: .trailing) {
                Button {
                    authVM.showConfirmPassword.toggle()
                } label: {
                    Image(systemName: authVM.showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(.trailing, Theme.Spacing.sm)
                }
            }
            
            if let confirmError = authVM.confirmPasswordError {
                validationText(confirmError)
            }
        }
    }
    
    private var termsView: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button {
                authVM.agreedToTerms.toggle()
            } label: {
                Image(systemName: authVM.agreedToTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(authVM.agreedToTerms ? Theme.Colors.primary : Theme.Colors.textSecondary)
            }
            
            Text("I agree to the Terms of Service and Privacy Policy.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding(.top, Theme.Spacing.sm)
    }
    
    private var signupButton: some View {
        GRButton(
            title: "Create account",
            style: .primary,
            size: .large,
            icon: "arrow.right.circle.fill"
        ) {
            focusedField = nil
            Task {
                await authVM.signUp()
            }
        }
        .padding(.top, Theme.Spacing.lg)
        .disabled(!authVM.isSignupFormValid || authVM.isLoading)
        .opacity(!authVM.isSignupFormValid || authVM.isLoading ? 0.6 : 1.0)
    }
    
    private var loginLink: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 4) {
                Text("Already have an account?")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("Sign in")
                    .font(Theme.Typography.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.primary)
            }
        }
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Helpers
    
    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typography.caption2)
            .foregroundColor(Theme.Colors.error)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Password Strength View

private struct PasswordStrengthView: View {
    let strength: PasswordStrength
    
    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<3) { index in
                Capsule()
                    .frame(height: 4)
                    .foregroundColor(color(for: index))
                    .animation(.easeInOut(duration: 0.2), value: strength)
            }
            
            Text(strength.description)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.leading, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func color(for index: Int) -> Color {
        switch strength {
        case .weak:
            return index == 0 ? Theme.Colors.error : Theme.Colors.surfaceSecondary
        case .medium:
            return index <= 1 ? Theme.Colors.warning : Theme.Colors.surfaceSecondary
        case .strong:
            return Theme.Colors.success
        case .none:
            return Theme.Colors.surfaceSecondary
        }
    }
}

// MARK: - Preview

#Preview("SignupView") {
    SignupView()
        .environmentObject(AuthViewModel())
        .background(Theme.Colors.background)
}

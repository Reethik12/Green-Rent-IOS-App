//
//  AuthViewModel.swift
//  GreenRent
//
//  ViewModel for authentication and user management
//

import Foundation
import SwiftUI
import Combine

// MARK: - Auth View Model

@MainActor
class AuthViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Form fields
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var name = ""
    @Published var phone = ""
    
    // Validation errors
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?
    @Published var nameError: String?
    @Published var phoneError: String?
    
    // UI state
    @Published var showPassword = false
    @Published var showConfirmPassword = false
    @Published var agreedToTerms = false
    @Published var rememberMe = false
    
    // Verification
    @Published var showOTPSheet = false
    @Published var otpCode = ""
    @Published var isVerifyingOTP = false
    
    // Password reset
    @Published var showPasswordResetSheet = false
    @Published var resetEmail = ""
    @Published var passwordResetSent = false
    
    // Unread message count (for badge)
    @Published var unreadMessageCount = 0
    
    // MARK: - Private Properties
    
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Bind auth service state to view model
        authService.$currentUser
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentUser)
        
        authService.$isAuthenticated
            .receive(on: DispatchQueue.main)
            .assign(to: &$isAuthenticated)
        
        authService.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)
        
        authService.$error
            .receive(on: DispatchQueue.main)
            .map { $0?.errorDescription }
            .assign(to: &$error)
        
        // Real-time validation
        $email
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] email in
                self?.validateEmail(email)
            }
            .store(in: &cancellables)
        
        $password
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] password in
                self?.validatePassword(password)
            }
            .store(in: &cancellables)
        
        $confirmPassword
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] confirmPassword in
                self?.validateConfirmPassword(confirmPassword)
            }
            .store(in: &cancellables)
        
        $name
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] name in
                self?.validateName(name)
            }
            .store(in: &cancellables)
        
        $phone
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] phone in
                self?.validatePhone(phone)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Auth State
    
    /// Check authentication state on app launch
    func checkAuthState() {
        authService.checkAuthState()
    }
    
    // MARK: - Sign Up
    
    /// Sign up with email and password
    func signUp() async {
        // Clear previous errors
        error = nil
        successMessage = nil
        
        // Validate all fields
        guard validateSignupForm() else { return }
        
        // Check terms agreement
        guard agreedToTerms else {
            error = "Please agree to the Terms of Service and Privacy Policy"
            return
        }
        
        isLoading = true
        
        do {
            let user = try await authService.signUp(
                email: email,
                password: password,
                name: name,
                phone: phone.isEmpty ? nil : phone
            )
            
            isLoading = false
            successMessage = "Account created successfully! Please verify your email."
            
            // Clear form
            clearSignupForm()
            
            print("✅ Signup successful: \(user.id)")
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
            print("❌ Signup failed: \(error)")
        }
    }
    
    /// Validate signup form
    private func validateSignupForm() -> Bool {
        var isValid = true
        
        // Validate name
        if let error = ValidationHelper.nameError(for: name) {
            nameError = error
            isValid = false
        } else {
            nameError = nil
        }
        
        // Validate email
        if let error = ValidationHelper.emailError(for: email) {
            emailError = error
            isValid = false
        } else {
            emailError = nil
        }
        
        // Validate phone (if provided)
        if !phone.isEmpty {
            if let error = ValidationHelper.phoneError(for: phone) {
                phoneError = error
                isValid = false
            } else {
                phoneError = nil
            }
        }
        
        // Validate password
        if let error = ValidationHelper.passwordError(for: password) {
            passwordError = error
            isValid = false
        } else {
            passwordError = nil
        }
        
        // Validate confirm password
        if !ValidationHelper.passwordsMatch(password, confirmPassword) {
            confirmPasswordError = "Passwords do not match"
            isValid = false
        } else {
            confirmPasswordError = nil
        }
        
        return isValid
    }
    
    // MARK: - Sign In
    
    /// Sign in with email and password
    func signIn() async {
        // Clear previous errors
        error = nil
        successMessage = nil
        
        // Validate fields
        guard !email.isEmpty && !password.isEmpty else {
            error = "Please enter email and password"
            return
        }
        
        isLoading = true
        
        do {
            let user = try await authService.signIn(
                email: email,
                password: password
            )
            
            isLoading = false
            
            // Clear form
            clearLoginForm()
            
            print("✅ Signin successful: \(user.id)")
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
            print("❌ Signin failed: \(error)")
        }
    }
    
    // MARK: - Sign Out
    
    /// Sign out current user
    func signOut() async {
        isLoading = true
        
        do {
            try await authService.signOut()
            
            isLoading = false
            
            // Clear all data
            clearAllData()
            
            print("✅ Signout successful")
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
            print("❌ Signout failed: \(error)")
        }
    }
    
    // MARK: - Password Reset
    
    /// Send password reset email
    func sendPasswordReset() async {
        error = nil
        successMessage = nil
        
        guard ValidationHelper.isValidEmail(resetEmail) else {
            error = "Please enter a valid email address"
            return
        }
        
        isLoading = true
        
        do {
            try await authService.sendPasswordReset(email: resetEmail)
            
            isLoading = false
            passwordResetSent = true
            successMessage = "Password reset email sent! Check your inbox."
            
            // Auto-dismiss after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.showPasswordResetSheet = false
                self.passwordResetSent = false
                self.resetEmail = ""
            }
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
    
    /// Update password
    func updatePassword(newPassword: String) async {
        error = nil
        successMessage = nil
        
        guard ValidationHelper.isValidPassword(newPassword) else {
            error = "Password must be at least 8 characters with letters and numbers"
            return
        }
        
        isLoading = true
        
        do {
            try await authService.updatePassword(newPassword: newPassword)
            
            isLoading = false
            successMessage = "Password updated successfully!"
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Apple Sign In
    
    /// Sign in with Apple
    func signInWithApple(identityToken: String, nonce: String) async {
        error = nil
        isLoading = true
        
        do {
            let user = try await authService.signInWithApple(
                identityToken: identityToken,
                nonce: nonce
            )
            
            isLoading = false
            print("✅ Apple Sign In successful: \(user.id)")
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
            print("❌ Apple Sign In failed: \(error)")
        }
    }
    
    // MARK: - Phone Verification
    
    /// Send OTP to phone
    func sendPhoneOTP() async {
        error = nil
        
        guard let phone = currentUser?.phone, !phone.isEmpty else {
            error = "Please add a phone number first"
            return
        }
        
        guard ValidationHelper.isValidPhone(phone) else {
            error = "Please enter a valid phone number"
            return
        }
        
        isLoading = true
        
        do {
            try await authService.sendPhoneOTP(phone: phone)
            
            isLoading = false
            showOTPSheet = true
            successMessage = "OTP sent to \(phone)"
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
    
    /// Verify phone OTP
    func verifyPhoneOTP() async {
        guard let phone = currentUser?.phone else { return }
        
        error = nil
        isVerifyingOTP = true
        
        do {
            try await authService.verifyPhoneOTP(phone: phone, otp: otpCode)
            
            isVerifyingOTP = false
            showOTPSheet = false
            otpCode = ""
            successMessage = "Phone verified successfully!"
            
            // Refresh user
            if let userId = currentUser?.id {
                try? await authService.fetchUserProfile(userId: userId)
            }
            
        } catch {
            isVerifyingOTP = false
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Profile Management
    
    /// Update user profile
    func updateProfile(user: User) async {
        error = nil
        isLoading = true
        
        do {
            try await authService.updateUserProfile(user: user)
            
            isLoading = false
            successMessage = "Profile updated successfully!"
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
    
    /// Refresh user profile
    func refreshProfile() async {
        guard let userId = currentUser?.id else { return }
        
        do {
            try await authService.fetchUserProfile(userId: userId)
        } catch {
            print("⚠️ Failed to refresh profile: \(error)")
        }
    }
    
    // MARK: - Validation
    
    private func validateEmail(_ email: String) {
        guard !email.isEmpty else {
            emailError = nil
            return
        }
        emailError = ValidationHelper.emailError(for: email)
    }
    
    private func validatePassword(_ password: String) {
        guard !password.isEmpty else {
            passwordError = nil
            return
        }
        passwordError = ValidationHelper.passwordError(for: password)
    }
    
    private func validateConfirmPassword(_ confirmPassword: String) {
        guard !confirmPassword.isEmpty else {
            confirmPasswordError = nil
            return
        }
        
        if !ValidationHelper.passwordsMatch(password, confirmPassword) {
            confirmPasswordError = "Passwords do not match"
        } else {
            confirmPasswordError = nil
        }
    }
    
    private func validateName(_ name: String) {
        guard !name.isEmpty else {
            nameError = nil
            return
        }
        nameError = ValidationHelper.nameError(for: name)
    }
    
    private func validatePhone(_ phone: String) {
        guard !phone.isEmpty else {
            phoneError = nil
            return
        }
        phoneError = ValidationHelper.phoneError(for: phone)
    }
    
    // MARK: - Password Strength
    
    /// Get password strength
    func getPasswordStrength() -> PasswordStrength {
        ValidationHelper.passwordStrength(password)
    }
    
    // MARK: - Form Helpers
    
    /// Check if signup form is valid
    var isSignupFormValid: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        nameError == nil &&
        emailError == nil &&
        passwordError == nil &&
        confirmPasswordError == nil &&
        agreedToTerms
    }
    
    /// Check if login form is valid
    var isLoginFormValid: Bool {
        !email.isEmpty &&
        !password.isEmpty &&
        emailError == nil
    }
    
    /// Clear signup form
    private func clearSignupForm() {
        email = ""
        password = ""
        confirmPassword = ""
        name = ""
        phone = ""
        agreedToTerms = false
        
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
        nameError = nil
        phoneError = nil
    }
    
    /// Clear login form
    private func clearLoginForm() {
        email = ""
        password = ""
        showPassword = false
        
        emailError = nil
        passwordError = nil
    }
    
    /// Clear all data
    private func clearAllData() {
        clearSignupForm()
        clearLoginForm()
        error = nil
        successMessage = nil
        unreadMessageCount = 0
    }
    
    // MARK: - Delete Account
    
    /// Delete user account
    func deleteAccount() async {
        error = nil
        isLoading = true
        
        do {
            try await authService.deleteAccount()
            
            isLoading = false
            clearAllData()
            
            print("✅ Account deleted")
            
        } catch {
            isLoading = false
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Notifications
    
    /// Fetch unread message count
    func fetchUnreadMessageCount() async {
        guard let userId = currentUser?.id else { return }
        
        // This would fetch from your chat service
        // For now, using a placeholder
        unreadMessageCount = 0
    }
    
    // MARK: - Demo Helpers
    
    /// Fill demo credentials for testing
    func fillDemoCredentials() {
        guard Constants.Demo.enabled else { return }
        
        email = Constants.Demo.demoEmail
        password = Constants.Demo.demoPassword
    }
}

// MARK: - Preview Helper

#if DEBUG
extension AuthViewModel {
    static var preview: AuthViewModel {
        let vm = AuthViewModel()
        vm.currentUser = User.mock
        vm.isAuthenticated = true
        return vm
    }
}
#endif // DEBUG

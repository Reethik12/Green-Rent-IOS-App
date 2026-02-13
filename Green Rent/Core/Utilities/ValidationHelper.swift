//
//  ValidationHelper.swift
//  GreenRent
//
//  Input validation utilities for forms and data
//

import Foundation
import UIKit

// MARK: - Validation Helper

struct ValidationHelper {
    
    // MARK: - Email Validation
    
    /// Validate email format
    static func isValidEmail(_ email: String) -> Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedEmail.isEmpty else { return false }
        
        let emailRegex = Constants.Validation.emailRegex
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: trimmedEmail)
    }
    
    /// Get email validation error
    static func emailError(for email: String) -> String? {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedEmail.isEmpty {
            return "Email is required"
        }
        
        if !isValidEmail(trimmedEmail) {
            return "Please enter a valid email address"
        }
        
        return nil
    }
    
    // MARK: - Password Validation
    
    /// Validate password strength
    static func isValidPassword(_ password: String) -> Bool {
        guard password.count >= Constants.Validation.passwordMinLength,
              password.count <= Constants.Validation.passwordMaxLength else {
            return false
        }
        
        // Check if password contains at least one letter and one number
        let passwordRegex = Constants.Validation.passwordRegex
        let passwordPredicate = NSPredicate(format: "SELF MATCHES %@", passwordRegex)
        return passwordPredicate.evaluate(with: password)
    }
    
    /// Get password validation error
    static func passwordError(for password: String) -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        
        if password.count < Constants.Validation.passwordMinLength {
            return "Password must be at least \(Constants.Validation.passwordMinLength) characters"
        }
        
        if password.count > Constants.Validation.passwordMaxLength {
            return "Password must be less than \(Constants.Validation.passwordMaxLength) characters"
        }
        
        if !isValidPassword(password) {
            return "Password must contain at least one letter and one number"
        }
        
        return nil
    }
    
    /// Check password strength level
    static func passwordStrength(_ password: String) -> PasswordStrength {
        if password.isEmpty {
            return .none
        }
        
        var score = 0
        
        // Length
        if password.count >= 8 { score += 1 }
        if password.count >= 12 { score += 1 }
        
        // Character types
        if password.rangeOfCharacter(from: .lowercaseLetters) != nil { score += 1 }
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil { score += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil { score += 1 }
        if password.rangeOfCharacter(from: CharacterSet(charactersIn: "@$!%*#?&")) != nil { score += 1 }
        
        switch score {
        case 0...2:
            return .weak
        case 3...4:
            return .medium
        case 5...6:
            return .strong
        default:
            return .veryStrong
        }
    }
    
    /// Validate password confirmation
    static func passwordsMatch(_ password: String, _ confirmation: String) -> Bool {
        return !password.isEmpty && !confirmation.isEmpty && password == confirmation
    }
    
    // MARK: - Phone Validation
    
    /// Validate Indian phone number
    static func isValidPhone(_ phone: String) -> Bool {
        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove common formatting characters
        let digitsOnly = trimmedPhone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        
        // Indian phone number: 10 digits starting with 6-9
        let phoneRegex = Constants.Validation.phoneRegex
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: digitsOnly)
    }
    
    /// Get phone validation error
    static func phoneError(for phone: String) -> String? {
        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedPhone.isEmpty {
            return "Phone number is required"
        }
        
        if !isValidPhone(trimmedPhone) {
            return "Please enter a valid 10-digit phone number"
        }
        
        return nil
    }
    
    /// Format phone number for display
    static func formatPhone(_ phone: String) -> String {
        let digitsOnly = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        
        guard digitsOnly.count == 10 else { return phone }
        
        let index3 = digitsOnly.index(digitsOnly.startIndex, offsetBy: 3)
        let index6 = digitsOnly.index(digitsOnly.startIndex, offsetBy: 6)
        
        let part1 = digitsOnly[..<index3]
        let part2 = digitsOnly[index3..<index6]
        let part3 = digitsOnly[index6...]
        
        return "\(part1)-\(part2)-\(part3)"
    }
    
    // MARK: - Name Validation
    
    /// Validate name
    static func isValidName(_ name: String) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard trimmedName.count >= 2, trimmedName.count <= 50 else {
            return false
        }
        
        // Name should contain only letters, spaces, hyphens, and apostrophes
        let nameRegex = "^[a-zA-Z\\s'-]+$"
        let namePredicate = NSPredicate(format: "SELF MATCHES %@", nameRegex)
        return namePredicate.evaluate(with: trimmedName)
    }
    
    /// Get name validation error
    static func nameError(for name: String) -> String? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty {
            return "Name is required"
        }
        
        if trimmedName.count < 2 {
            return "Name must be at least 2 characters"
        }
        
        if trimmedName.count > 50 {
            return "Name must be less than 50 characters"
        }
        
        if !isValidName(trimmedName) {
            return "Name can only contain letters, spaces, hyphens, and apostrophes"
        }
        
        return nil
    }
    
    // MARK: - Item Title Validation
    
    /// Validate item title
    static func isValidItemTitle(_ title: String) -> Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return trimmedTitle.count >= Constants.Validation.itemTitleMinLength &&
               trimmedTitle.count <= Constants.Validation.itemTitleMaxLength
    }
    
    /// Get item title validation error
    static func itemTitleError(for title: String) -> String? {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedTitle.isEmpty {
            return "Item title is required"
        }
        
        if trimmedTitle.count < Constants.Validation.itemTitleMinLength {
            return "Title must be at least \(Constants.Validation.itemTitleMinLength) characters"
        }
        
        if trimmedTitle.count > Constants.Validation.itemTitleMaxLength {
            return "Title must be less than \(Constants.Validation.itemTitleMaxLength) characters"
        }
        
        return nil
    }
    
    // MARK: - Description Validation
    
    /// Validate description
    static func isValidDescription(_ description: String) -> Bool {
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return trimmedDescription.count >= Constants.Validation.itemDescriptionMinLength &&
               trimmedDescription.count <= Constants.Validation.itemDescriptionMaxLength
    }
    
    /// Get description validation error
    static func descriptionError(for description: String) -> String? {
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedDescription.isEmpty {
            return "Description is required"
        }
        
        if trimmedDescription.count < Constants.Validation.itemDescriptionMinLength {
            return "Description must be at least \(Constants.Validation.itemDescriptionMinLength) characters"
        }
        
        if trimmedDescription.count > Constants.Validation.itemDescriptionMaxLength {
            return "Description must be less than \(Constants.Validation.itemDescriptionMaxLength) characters"
        }
        
        return nil
    }
    
    // MARK: - Price Validation
    
    /// Validate price
    static func isValidPrice(_ price: Double) -> Bool {
        return price >= Constants.Validation.minPrice &&
               price <= Constants.Validation.maxPrice
    }
    
    /// Get price validation error
    static func priceError(for price: Double) -> String? {
        if price <= 0 {
            return "Price must be greater than zero"
        }
        
        if price < Constants.Validation.minPrice {
            return "Price must be at least ₹\(Int(Constants.Validation.minPrice))"
        }
        
        if price > Constants.Validation.maxPrice {
            return "Price must be less than ₹\(Int(Constants.Validation.maxPrice))"
        }
        
        return nil
    }
    
    /// Parse price from string
    static func parsePrice(_ priceString: String) -> Double? {
        let cleaned = priceString.replacingOccurrences(of: "[^0-9.]", with: "", options: .regularExpression)
        return Double(cleaned)
    }
    
    // MARK: - Deposit Validation
    
    /// Validate deposit
    static func isValidDeposit(_ deposit: Double) -> Bool {
        return deposit >= Constants.Validation.minDeposit &&
               deposit <= Constants.Validation.maxDeposit
    }
    
    /// Get deposit validation error
    static func depositError(for deposit: Double) -> String? {
        if deposit < 0 {
            return "Deposit cannot be negative"
        }
        
        if deposit > Constants.Validation.maxDeposit {
            return "Deposit must be less than ₹\(Int(Constants.Validation.maxDeposit))"
        }
        
        return nil
    }
    
    // MARK: - Rental Duration Validation
    
    /// Validate rental duration
    static func isValidRentalDuration(_ days: Int) -> Bool {
        return days >= Constants.Validation.minRentalDays &&
               days <= Constants.Validation.maxRentalDays
    }
    
    /// Get rental duration validation error
    static func rentalDurationError(for days: Int) -> String? {
        if days < Constants.Validation.minRentalDays {
            return "Rental duration must be at least \(Constants.Validation.minRentalDays) day"
        }
        
        if days > Constants.Validation.maxRentalDays {
            return "Rental duration cannot exceed \(Constants.Validation.maxRentalDays) days"
        }
        
        return nil
    }
    
    // MARK: - Image Validation
    
    /// Validate image size
    static func isValidImageSize(_ image: UIImage) -> Bool {
        return image.meetsMinimumSize(
            width: Constants.Validation.itemImageMinWidth,
            height: Constants.Validation.itemImageMinHeight
        )
    }
    
    /// Get image validation error
    static func imageError(for image: UIImage) -> String? {
        if !isValidImageSize(image) {
            return "Image must be at least \(Int(Constants.Validation.itemImageMinWidth))×\(Int(Constants.Validation.itemImageMinHeight)) pixels"
        }
        
        if let sizeMB = image.jpegDataSizeMB(), sizeMB > Constants.Validation.itemImageMaxSizeMB {
            return "Image size must be less than \(Int(Constants.Validation.itemImageMaxSizeMB)) MB"
        }
        
        return nil
    }
    
    /// Validate image count
    static func isValidImageCount(_ count: Int) -> Bool {
        return count >= Constants.Validation.itemRequiredImages &&
               count <= Constants.Validation.maxImages
    }
    
    /// Get image count validation error
    static func imageCountError(for count: Int) -> String? {
        if count < Constants.Validation.itemRequiredImages {
            return "Please add at least \(Constants.Validation.itemRequiredImages) images"
        }
        
        if count > Constants.Validation.maxImages {
            return "Maximum \(Constants.Validation.maxImages) images allowed"
        }
        
        return nil
    }
    
    // MARK: - Date Validation
    
    /// Validate if date is in the future
    static func isValidFutureDate(_ date: Date) -> Bool {
        return date > Date()
    }
    
    /// Validate if date is valid rental start date
    static func isValidRentalStartDate(_ date: Date) -> Bool {
        return date >= Date().startOfDay
    }
    
    /// Validate if end date is after start date
    static func isValidRentalEndDate(start: Date, end: Date) -> Bool {
        return end > start
    }
    
    /// Get date validation error
    static func dateError(for date: Date, type: DateValidationType) -> String? {
        switch type {
        case .rentalStart:
            if !isValidRentalStartDate(date) {
                return "Rental start date cannot be in the past"
            }
        case .rentalEnd(let startDate):
            if !isValidRentalEndDate(start: startDate, end: date) {
                return "Rental end date must be after start date"
            }
        case .future:
            if !isValidFutureDate(date) {
                return "Date must be in the future"
            }
        }
        
        return nil
    }
    
    // MARK: - Review Validation
    
    /// Validate rating
    static func isValidRating(_ rating: Int) -> Bool {
        return rating >= Constants.Validation.minRating &&
               rating <= Constants.Validation.maxRating
    }
    
    /// Validate review text
    static func isValidReview(_ review: String) -> Bool {
        let trimmedReview = review.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return trimmedReview.count >= Constants.Validation.reviewMinLength &&
               trimmedReview.count <= Constants.Validation.reviewMaxLength
    }
    
    /// Get review validation error
    static func reviewError(for review: String) -> String? {
        let trimmedReview = review.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedReview.isEmpty {
            return "Review text is required"
        }
        
        if trimmedReview.count < Constants.Validation.reviewMinLength {
            return "Review must be at least \(Constants.Validation.reviewMinLength) characters"
        }
        
        if trimmedReview.count > Constants.Validation.reviewMaxLength {
            return "Review must be less than \(Constants.Validation.reviewMaxLength) characters"
        }
        
        return nil
    }
    
    // MARK: - URL Validation
    
    /// Validate URL
    static func isValidURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }
    
    // MARK: - Profanity Check
    
    /// Check for profanity (basic implementation)
    static func containsProfanity(_ text: String) -> Bool {
        let profanityWords = ["badword1", "badword2"] // Add actual profanity list
        let lowercaseText = text.lowercased()
        
        return profanityWords.contains { word in
            lowercaseText.contains(word)
        }
    }
    
    // MARK: - Sanitization
    
    /// Sanitize text by removing extra whitespace
    static func sanitize(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Replace multiple spaces with single space
        let singleSpaced = trimmed.replacingOccurrences(
            of: "\\s+",
            with: " ",
            options: .regularExpression
        )
        
        return singleSpaced
    }
    
    /// Remove special characters
    static func removeSpecialCharacters(from text: String, except allowed: String = "") -> String {
        let allowedCharacters = CharacterSet.alphanumerics
            .union(CharacterSet.whitespaces)
            .union(CharacterSet(charactersIn: allowed))
        
        return text.components(separatedBy: allowedCharacters.inverted).joined()
    }
}

// MARK: - Password Strength Enum

enum PasswordStrength {
    case none
    case weak
    case medium
    case strong
    case veryStrong
    
    var description: String {
        switch self {
        case .none:
            return ""
        case .weak:
            return "Weak"
        case .medium:
            return "Medium"
        case .strong:
            return "Strong"
        case .veryStrong:
            return "Very Strong"
        }
    }
    
    var color: UIColor {
        switch self {
        case .none:
            return .gray
        case .weak:
            return UIColor(Theme.Colors.error)
        case .medium:
            return UIColor(Theme.Colors.warning)
        case .strong:
            return UIColor(Theme.Colors.success)
        case .veryStrong:
            return UIColor(Theme.Colors.success)
        }
    }
    
    var progress: Double {
        switch self {
        case .none:
            return 0
        case .weak:
            return 0.25
        case .medium:
            return 0.5
        case .strong:
            return 0.75
        case .veryStrong:
            return 1.0
        }
    }
}

// MARK: - Date Validation Type

enum DateValidationType {
    case rentalStart
    case rentalEnd(startDate: Date)
    case future
}

// MARK: - Validation Result

struct ValidationResult {
    let isValid: Bool
    let errors: [String]
    
    init(isValid: Bool, errors: [String] = []) {
        self.isValid = isValid
        self.errors = errors
    }
    
    static var success: ValidationResult {
        ValidationResult(isValid: true, errors: [])
    }
    
    static func failure(_ errors: [String]) -> ValidationResult {
        ValidationResult(isValid: false, errors: errors)
    }
    
    static func failure(_ error: String) -> ValidationResult {
        ValidationResult(isValid: false, errors: [error])
    }
}

// MARK: - Form Validator

struct FormValidator {
    
    /// Validate entire listing form
    static func validateListing(
        title: String,
        description: String,
        category: String,
        condition: String,
        pricePerDay: Double,
        deposit: Double,
        images: [UIImage],
        location: String
    ) -> ValidationResult {
        var errors: [String] = []
        
        // Title
        if let error = ValidationHelper.itemTitleError(for: title) {
            errors.append(error)
        }
        
        // Description
        if let error = ValidationHelper.descriptionError(for: description) {
            errors.append(error)
        }
        
        // Category
        if category.isEmpty {
            errors.append("Please select a category")
        }
        
        // Condition
        if condition.isEmpty {
            errors.append("Please select item condition")
        }
        
        // Price
        if let error = ValidationHelper.priceError(for: pricePerDay) {
            errors.append(error)
        }
        
        // Deposit
        if let error = ValidationHelper.depositError(for: deposit) {
            errors.append(error)
        }
        
        // Images
        if let error = ValidationHelper.imageCountError(for: images.count) {
            errors.append(error)
        }
        
        for (index, image) in images.enumerated() {
            if let error = ValidationHelper.imageError(for: image) {
                errors.append("Image \(index + 1): \(error)")
            }
        }
        
        // Location
        if location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Location is required")
        }
        
        return errors.isEmpty ? .success : .failure(errors)
    }
    
    /// Validate signup form
    static func validateSignup(
        name: String,
        email: String,
        phone: String,
        password: String,
        confirmPassword: String
    ) -> ValidationResult {
        var errors: [String] = []
        
        if let error = ValidationHelper.nameError(for: name) {
            errors.append(error)
        }
        
        if let error = ValidationHelper.emailError(for: email) {
            errors.append(error)
        }
        
        if let error = ValidationHelper.phoneError(for: phone) {
            errors.append(error)
        }
        
        if let error = ValidationHelper.passwordError(for: password) {
            errors.append(error)
        }
        
        if !ValidationHelper.passwordsMatch(password, confirmPassword) {
            errors.append("Passwords do not match")
        }
        
        return errors.isEmpty ? .success : .failure(errors)
    }
    
    /// Validate booking form
    static func validateBooking(
        startDate: Date,
        endDate: Date,
        rentalDays: Int,
        paymentMethod: String
    ) -> ValidationResult {
        var errors: [String] = []
        
        if let error = ValidationHelper.dateError(for: startDate, type: .rentalStart) {
            errors.append(error)
        }
        
        if let error = ValidationHelper.dateError(for: endDate, type: .rentalEnd(startDate: startDate)) {
            errors.append(error)
        }
        
        if let error = ValidationHelper.rentalDurationError(for: rentalDays) {
            errors.append(error)
        }
        
        if paymentMethod.isEmpty {
            errors.append("Please select a payment method")
        }
        
        return errors.isEmpty ? .success : .failure(errors)
    }
}

// MARK: - Preview

#Preview("Validation Helper") {
    struct ValidationPreview: View {
        @State private var email = ""
        @State private var password = ""
        @State private var price = ""
        
        var body: some View {
            Form {
                Section("Email Validation") {
                    TextField("Email", text: $email)
                    
                    if let error = ValidationHelper.emailError(for: email) {
                        Text(error)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.error)
                    } else if !email.isEmpty {
                        Label("Valid email", systemImage: "checkmark.circle.fill")
                            .foregroundColor(Theme.Colors.success)
                    }
                }
                
                Section("Password Validation") {
                    SecureField("Password", text: $password)
                    
                    if !password.isEmpty {
                        let strength = ValidationHelper.passwordStrength(password)
                        HStack {
                            Text(strength.description)
                            Spacer()
                            ProgressView(value: strength.progress)
                                .frame(width: 100)
                                .tint(Color(strength.color))
                        }
                    }
                    
                    if let error = ValidationHelper.passwordError(for: password) {
                        Text(error)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.error)
                    }
                }
                
                Section("Price Validation") {
                    TextField("Price per day", text: $price)
                        .keyboardType(.decimalPad)
                    
                    if let priceValue = ValidationHelper.parsePrice(price) {
                        if let error = ValidationHelper.priceError(for: priceValue) {
                            Text(error)
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.error)
                        } else {
                            Label("Valid price: ₹\(Int(priceValue))", systemImage: "checkmark.circle.fill")
                                .foregroundColor(Theme.Colors.success)
                        }
                    }
                }
            }
        }
    }
    
    return ValidationPreview()
}

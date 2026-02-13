//
//  User.swift
//  GreenRent
//
//  User model for authentication and profiles
//

import Foundation
import CoreLocation
import SwiftUI

// MARK: - User Model

struct User: Identifiable, Codable, Equatable, Hashable {
    
    // MARK: - Properties
    
    let id: String
    var email: String
    var name: String
    var phone: String?
    
    var avatarUrl: String?
    var bio: String?
    var location: Location?
    var address: String?
    
    var dateOfBirth: Date?
    var gender: Gender?
    
    var isVerified: Bool
    var isEmailVerified: Bool
    var isPhoneVerified: Bool
    var isPremium: Bool
    var isAdmin: Bool
    
    var verificationDocuments: [String]?
    var verificationStatus: VerificationStatus
    var verifiedAt: Date?
    
    var rating: Double
    var ratingCount: Int
    var itemsListed: Int
    var itemsRented: Int
    var completedBookings: Int
    
    var walletBalance: Double
    var currency: String
    
    var preferences: UserPreferences?
    var settings: UserSettings?
    
    var lastActiveAt: Date?
    var memberSince: Date
    var createdAt: Date
    var updatedAt: Date
    
    // Social & Contact
    var website: String?
    var socialLinks: [String: String]?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case name
        case phone
        case avatarUrl = "avatar_url"
        case bio
        case location
        case address
        case dateOfBirth = "date_of_birth"
        case gender
        case isVerified = "is_verified"
        case isEmailVerified = "is_email_verified"
        case isPhoneVerified = "is_phone_verified"
        case isPremium = "is_premium"
        case isAdmin = "is_admin"
        case verificationDocuments = "verification_documents"
        case verificationStatus = "verification_status"
        case verifiedAt = "verified_at"
        case rating
        case ratingCount = "rating_count"
        case itemsListed = "items_listed"
        case itemsRented = "items_rented"
        case completedBookings = "completed_bookings"
        case walletBalance = "wallet_balance"
        case currency
        case preferences
        case settings
        case lastActiveAt = "last_active_at"
        case memberSince = "member_since"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case website
        case socialLinks = "social_links"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        email: String,
        name: String,
        phone: String? = nil,
        avatarUrl: String? = nil,
        bio: String? = nil,
        location: Location? = nil,
        address: String? = nil,
        dateOfBirth: Date? = nil,
        gender: Gender? = nil,
        isVerified: Bool = false,
        isEmailVerified: Bool = false,
        isPhoneVerified: Bool = false,
        isPremium: Bool = false,
        isAdmin: Bool = false,
        verificationDocuments: [String]? = nil,
        verificationStatus: VerificationStatus = .notSubmitted,
        verifiedAt: Date? = nil,
        rating: Double = 0,
        ratingCount: Int = 0,
        itemsListed: Int = 0,
        itemsRented: Int = 0,
        completedBookings: Int = 0,
        walletBalance: Double = 0,
        currency: String = "INR",
        preferences: UserPreferences? = nil,
        settings: UserSettings? = nil,
        lastActiveAt: Date? = nil,
        memberSince: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        website: String? = nil,
        socialLinks: [String: String]? = nil
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.phone = phone
        self.avatarUrl = avatarUrl
        self.bio = bio
        self.location = location
        self.address = address
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.isVerified = isVerified
        self.isEmailVerified = isEmailVerified
        self.isPhoneVerified = isPhoneVerified
        self.isPremium = isPremium
        self.isAdmin = isAdmin
        self.verificationDocuments = verificationDocuments
        self.verificationStatus = verificationStatus
        self.verifiedAt = verifiedAt
        self.rating = rating
        self.ratingCount = ratingCount
        self.itemsListed = itemsListed
        self.itemsRented = itemsRented
        self.completedBookings = completedBookings
        self.walletBalance = walletBalance
        self.currency = currency
        self.preferences = preferences
        self.settings = settings
        self.lastActiveAt = lastActiveAt
        self.memberSince = memberSince
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.website = website
        self.socialLinks = socialLinks
    }
    
    // MARK: - Computed Properties
    
    /// Display name (first name)
    var firstName: String {
        name.components(separatedBy: " ").first ?? name
    }
    
    /// Initials (for avatar placeholder)
    var initials: String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.map { String($0) }
        return initials.prefix(2).joined().uppercased()
    }
    
    /// Has avatar
    var hasAvatar: Bool {
        avatarUrl != nil && !(avatarUrl?.isEmpty ?? true)
    }
    
    /// Formatted rating
    var formattedRating: String {
        if ratingCount == 0 {
            return "No ratings yet"
        }
        return String(format: "%.1f (%d)", rating, ratingCount)
    }
    
    /// Rating stars (0-5)
    var ratingStars: Int {
        Int(round(rating))
    }
    
    /// Has good rating (4.0+)
    var hasGoodRating: Bool {
        ratingCount >= 5 && rating >= 4.0
    }
    
    /// Is active (last active within 7 days)
    var isActive: Bool {
        guard let lastActive = lastActiveAt else { return false }
        return Date().daysBetween(lastActive) <= 7
    }
    
    /// Is online (last active within 5 minutes)
    var isOnline: Bool {
        guard let lastActive = lastActiveAt else { return false }
        return Date().minutesBetween(lastActive) <= 5
    }
    
    /// Member since string
    var memberSinceString: String {
        let months = Date().daysBetween(memberSince) / 30
        let years = months / 12
        
        if years > 0 {
            return "\(years) year\(years == 1 ? "" : "s")"
        } else if months > 0 {
            return "\(months) month\(months == 1 ? "" : "s")"
        } else {
            return "New member"
        }
    }
    
    /// Age (if date of birth provided)
    var age: Int? {
        dateOfBirth?.age
    }
    
    /// Location string
    var locationString: String? {
        location?.shortAddress
    }
    
    /// Verification badges
    var badges: [UserBadge] {
        var badges: [UserBadge] = []
        
        if isVerified {
            badges.append(.verified)
        }
        
        if isPremium {
            badges.append(.premium)
        }
        
        if hasGoodRating {
            badges.append(.topRated)
        }
        
        if completedBookings >= 10 {
            badges.append(.experienced)
        }
        
        return badges
    }
    
    /// Is profile complete
    var isProfileComplete: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        phone != nil &&
        avatarUrl != nil &&
        location != nil &&
        bio != nil
    }
    
    /// Profile completion percentage
    var profileCompletionPercentage: Int {
        var completed = 0
        let total = 7
        
        if !name.isEmpty { completed += 1 }
        if !email.isEmpty { completed += 1 }
        if phone != nil { completed += 1 }
        if avatarUrl != nil { completed += 1 }
        if location != nil { completed += 1 }
        if bio != nil { completed += 1 }
        if isPhoneVerified { completed += 1 }
        
        return Int((Double(completed) / Double(total)) * 100)
    }
    
    /// Can list items (verified and profile complete)
    var canListItems: Bool {
        isEmailVerified && isPhoneVerified && isProfileComplete
    }
    
    /// Can rent items (verified email at minimum)
    var canRentItems: Bool {
        isEmailVerified
    }
    
    /// Formatted wallet balance
    var formattedWalletBalance: String {
        "₹\(Int(walletBalance))"
    }
    
    /// Has wallet balance
    var hasWalletBalance: Bool {
        walletBalance > 0
    }
    
    /// Trust score (0-100 based on various factors)
    var trustScore: Int {
        var score = 0
        
        // Verification (40 points)
        if isEmailVerified { score += 10 }
        if isPhoneVerified { score += 10 }
        if isVerified { score += 20 }
        
        // Activity (30 points)
        if completedBookings >= 5 { score += 10 }
        if completedBookings >= 20 { score += 10 }
        if itemsListed >= 3 { score += 10 }
        
        // Rating (30 points)
        if ratingCount >= 5 {
            if rating >= 4.8 { score += 30 }
            else if rating >= 4.5 { score += 20 }
            else if rating >= 4.0 { score += 10 }
        }
        
        return min(100, score)
    }
    
    /// Trust level based on score
    var trustLevel: TrustLevel {
        switch trustScore {
        case 80...100:
            return .excellent
        case 60..<80:
            return .good
        case 40..<60:
            return .fair
        case 20..<40:
            return .low
        default:
            return .none
        }
    }
}

// MARK: - Gender

enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    case other = "other"
    case preferNotToSay = "prefer_not_to_say"
    
    var displayName: String {
        switch self {
        case .male:
            return "Male"
        case .female:
            return "Female"
        case .other:
            return "Other"
        case .preferNotToSay:
            return "Prefer not to say"
        }
    }
}

// MARK: - Verification Status

enum VerificationStatus: String, Codable, CaseIterable {
    case notSubmitted = "not_submitted"
    case pending = "pending"
    case approved = "approved"
    case rejected = "rejected"
    
    var displayName: String {
        switch self {
        case .notSubmitted:
            return "Not Submitted"
        case .pending:
            return "Pending Review"
        case .approved:
            return "Approved"
        case .rejected:
            return "Rejected"
        }
    }
    
    var icon: String {
        switch self {
        case .notSubmitted:
            return "doc.badge.ellipsis"
        case .pending:
            return "clock"
        case .approved:
            return "checkmark.seal.fill"
        case .rejected:
            return "xmark.circle"
        }
    }
    
    var color: Color {
        switch self {
        case .notSubmitted:
            return Theme.Colors.textSecondary
        case .pending:
            return Theme.Colors.warning
        case .approved:
            return Theme.Colors.success
        case .rejected:
            return Theme.Colors.error
        }
    }
}

// MARK: - User Badge

enum UserBadge {
    case verified
    case premium
    case topRated
    case experienced
    
    var text: String {
        switch self {
        case .verified:
            return "Verified"
        case .premium:
            return "Premium"
        case .topRated:
            return "Top Rated"
        case .experienced:
            return "Experienced"
        }
    }
    
    var icon: String {
        switch self {
        case .verified:
            return "checkmark.seal.fill"
        case .premium:
            return "crown.fill"
        case .topRated:
            return "star.fill"
        case .experienced:
            return "medal.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .verified:
            return Color.verifiedBadge
        case .premium:
            return Color.premiumBadge
        case .topRated:
            return Theme.Colors.success
        case .experienced:
            return Theme.Colors.primary
        }
    }
}

// MARK: - Trust Level

enum TrustLevel: String {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case low = "Low"
    case none = "None"
    
    var color: Color {
        switch self {
        case .excellent:
            return Theme.Colors.success
        case .good:
            return Theme.Colors.primary
        case .fair:
            return Theme.Colors.warning
        case .low:
            return Theme.Colors.error
        case .none:
            return Theme.Colors.textSecondary
        }
    }
    
    var description: String {
        switch self {
        case .excellent:
            return "Highly trusted member with excellent track record"
        case .good:
            return "Trusted member with good history"
        case .fair:
            return "Building trust through transactions"
        case .low:
            return "New or limited transaction history"
        case .none:
            return "No transaction history"
        }
    }
}

// MARK: - User Preferences

struct UserPreferences: Codable, Equatable, Hashable {
    var language: String
    var currency: String
    var distanceUnit: String
    var notificationsEnabled: Bool
    var emailNotifications: Bool
    var pushNotifications: Bool
    var smsNotifications: Bool
    var marketingEmails: Bool
    
    static let `default` = UserPreferences(
        language: "en",
        currency: "INR",
        distanceUnit: "km",
        notificationsEnabled: true,
        emailNotifications: true,
        pushNotifications: true,
        smsNotifications: false,
        marketingEmails: false
    )
}

// MARK: - User Settings

struct UserSettings: Codable, Equatable, Hashable {
    var theme: String
    var showOnlineStatus: Bool
    var showLocation: Bool
    var allowMessages: Bool
    var autoAcceptBookings: Bool
    var requireDeposit: Bool
    var instantBooking: Bool
    
    static let `default` = UserSettings(
        theme: "system",
        showOnlineStatus: true,
        showLocation: true,
        allowMessages: true,
        autoAcceptBookings: false,
        requireDeposit: true,
        instantBooking: false
    )
}

// MARK: - Supabase Conversion

extension User {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> User? {
        guard let id = dictionary["id"] as? String,
              let email = dictionary["email"] as? String,
              let name = dictionary["name"] as? String else {
            return nil
        }
        
        let genderString = dictionary["gender"] as? String
        let gender = genderString != nil ? Gender(rawValue: genderString!) : nil
        
        let verificationStatusString = dictionary["verification_status"] as? String ?? "not_submitted"
        let verificationStatus = VerificationStatus(rawValue: verificationStatusString) ?? .notSubmitted
        
        return User(
            id: id,
            email: email,
            name: name,
            phone: dictionary["phone"] as? String,
            avatarUrl: dictionary["avatar_url"] as? String,
            bio: dictionary["bio"] as? String,
            location: Location.from(dictionary: dictionary["location"] as? [String: Any]),
            address: dictionary["address"] as? String,
            dateOfBirth: Date.fromSupabase(dictionary["date_of_birth"] as? String ?? ""),
            gender: gender,
            isVerified: dictionary["is_verified"] as? Bool ?? false,
            isEmailVerified: dictionary["is_email_verified"] as? Bool ?? false,
            isPhoneVerified: dictionary["is_phone_verified"] as? Bool ?? false,
            isPremium: dictionary["is_premium"] as? Bool ?? false,
            isAdmin: dictionary["is_admin"] as? Bool ?? false,
            verificationDocuments: dictionary["verification_documents"] as? [String],
            verificationStatus: verificationStatus,
            verifiedAt: Date.fromSupabase(dictionary["verified_at"] as? String ?? ""),
            rating: dictionary["rating"] as? Double ?? 0,
            ratingCount: dictionary["rating_count"] as? Int ?? 0,
            itemsListed: dictionary["items_listed"] as? Int ?? 0,
            itemsRented: dictionary["items_rented"] as? Int ?? 0,
            completedBookings: dictionary["completed_bookings"] as? Int ?? 0,
            walletBalance: dictionary["wallet_balance"] as? Double ?? 0,
            currency: dictionary["currency"] as? String ?? "INR",
            lastActiveAt: Date.fromSupabase(dictionary["last_active_at"] as? String ?? ""),
            memberSince: Date.fromSupabase(dictionary["member_since"] as? String ?? "") ?? Date(),
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date(),
            website: dictionary["website"] as? String,
            socialLinks: dictionary["social_links"] as? [String: String]
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "email": email,
            "name": name,
            "is_verified": isVerified,
            "is_email_verified": isEmailVerified,
            "is_phone_verified": isPhoneVerified,
            "is_premium": isPremium,
            "is_admin": isAdmin,
            "verification_status": verificationStatus.rawValue,
            "rating": rating,
            "rating_count": ratingCount,
            "items_listed": itemsListed,
            "items_rented": itemsRented,
            "completed_bookings": completedBookings,
            "wallet_balance": walletBalance,
            "currency": currency,
            "member_since": memberSince.supabaseTimestamp,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let phone = phone {
            dict["phone"] = phone
        }
        
        if let avatarUrl = avatarUrl {
            dict["avatar_url"] = avatarUrl
        }
        
        if let bio = bio {
            dict["bio"] = bio
        }
        
        if let location = location {
            dict["location"] = location.toDictionary()
        }
        
        if let address = address {
            dict["address"] = address
        }
        
        if let dateOfBirth = dateOfBirth {
            dict["date_of_birth"] = dateOfBirth.supabaseTimestamp
        }
        
        if let gender = gender {
            dict["gender"] = gender.rawValue
        }
        
        if let verificationDocuments = verificationDocuments {
            dict["verification_documents"] = verificationDocuments
        }
        
        if let verifiedAt = verifiedAt {
            dict["verified_at"] = verifiedAt.supabaseTimestamp
        }
        
        if let lastActiveAt = lastActiveAt {
            dict["last_active_at"] = lastActiveAt.supabaseTimestamp
        }
        
        if let website = website {
            dict["website"] = website
        }
        
        if let socialLinks = socialLinks {
            dict["social_links"] = socialLinks
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension User {
    
    static var mock: User {
        User(
            id: "user_mock",
            email: "john.doe@example.com",
            name: "John Doe",
            phone: "9876543210",
            avatarUrl: "https://i.pravatar.cc/300?img=12",
            bio: "Tech enthusiast and photography lover. Renting out quality equipment for fellow creators.",
            location: Location.tNagar,
            address: "T. Nagar, Chennai",
            isVerified: true,
            isEmailVerified: true,
            isPhoneVerified: true,
            verificationStatus: .approved,
            verifiedAt: Date().adding(months: -3),
            rating: 4.8,
            ratingCount: 24,
            itemsListed: 12,
            itemsRented: 8,
            completedBookings: 15,
            walletBalance: 2500,
            lastActiveAt: Date().adding(minutes: -10),
            memberSince: Date().adding(years: -2)
        )
    }
    
    static var mockUnverified: User {
        var user = mock
        user.id = "user_unverified"
        user.name = "Jane Smith"
        user.email = "jane.smith@example.com"
        user.isVerified = false
        user.isPhoneVerified = false
        user.verificationStatus = .notSubmitted
        user.rating = 0
        user.ratingCount = 0
        user.completedBookings = 0
        user.memberSince = Date().adding(days: -15)
        return user
    }
    
    static var mockPremium: User {
        var user = mock
        user.id = "user_premium"
        user.name = "Alex Premium"
        user.isPremium = true
        user.rating = 4.9
        user.ratingCount = 67
        user.itemsListed = 25
        user.completedBookings = 45
        return user
    }
}

// MARK: - Preview

#Preview("User Profile Card") {
    UserProfileCardPreview(user: User.mock)
        .padding()
        .background(Theme.Colors.background)
}

struct UserProfileCardPreview: View {
    let user: User
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            // Header
            HStack(spacing: Theme.Spacing.md) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Theme.Colors.primary.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    if user.hasAvatar {
                        // AsyncImage would go here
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
                            
                            Text(user.formattedRating)
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    if let location = user.locationString {
                        Text(location)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                Spacer()
            }
            
            // Bio
            if let bio = user.bio {
                Text(bio)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.text)
                    .lineLimit(3)
            }
            
            // Stats
            HStack(spacing: Theme.Spacing.lg) {
                StatView(value: "\(user.itemsListed)", label: "Listed")
                StatView(value: "\(user.completedBookings)", label: "Completed")
                StatView(value: user.memberSinceString, label: "Member")
            }
            
            // Trust Score
            HStack {
                Text("Trust Score:")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("\(user.trustScore)/100")
                    .font(Theme.Typography.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(user.trustLevel.color)
                
                Spacer()
                
                Text(user.trustLevel.rawValue)
                    .font(Theme.Typography.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(user.trustLevel.color.opacity(0.1))
                    .foregroundColor(user.trustLevel.color)
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
}

struct StatView: View {
    let value: String
    let label: String
    
    var body: some View {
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
}

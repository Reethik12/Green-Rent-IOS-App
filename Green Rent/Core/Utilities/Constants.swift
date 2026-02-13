//
//  Constants.swift
//  GreenRent
//
//  App-wide constants and configuration values
//

import Foundation
import CoreLocation

struct Constants {
    
    // MARK: - App Information
    
    struct App {
        /// App name
        static let name = "GreenRent"
        
        /// App tagline
        static let tagline = "Rent. Share. Sustain."
        
        /// App version
        static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        
        /// Build number
        static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        
        /// Bundle identifier
        static let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.greenrent.app"
        
        /// App Store ID (replace with actual ID when published)
        static let appStoreID = "123456789"
        
        /// Support email
        static let supportEmail = "support@greenrent.app"
        
        /// Website URL
        static let websiteURL = "https://greenrent.app"
        
        /// Privacy policy URL
        static let privacyPolicyURL = "https://greenrent.app/privacy"
        
        /// Terms of service URL
        static let termsOfServiceURL = "https://greenrent.app/terms"
    }
    
    // MARK: - Supabase Configuration
    
    struct Supabase {
        /// Supabase project URL
        /// Replace with your actual Supabase project URL
        static let url = "https://your-project.supabase.co"
        
        /// Supabase anon key
        /// Replace with your actual Supabase anon key
        static let anonKey = "your-supabase-anon-key"
        
        /// Supabase storage bucket for item images
        static let itemImagesBucket = "item-images"
        
        /// Supabase storage bucket for profile images
        static let profileImagesBucket = "profile-images"
        
        /// Supabase storage bucket for documents
        static let documentsBucket = "documents"
        
        /// Realtime channel prefix
        static let realtimeChannelPrefix = "greenrent"
        
        /// Realtime chat channel format
        static func chatChannel(chatId: String) -> String {
            "\(realtimeChannelPrefix):chat:\(chatId)"
        }
        
        /// Realtime location channel format
        static func locationChannel(bookingId: String) -> String {
            "\(realtimeChannelPrefix):location:\(bookingId)"
        }
    }
    
    // MARK: - Database Tables
    
    struct Tables {
        static let users = "users"
        static let items = "items"
        static let bookings = "bookings"
        static let messages = "messages"
        static let ratings = "ratings"
        static let categories = "categories"
        static let notifications = "notifications"
        static let transactions = "transactions"
        static let reports = "reports"
        static let favorites = "favorites"
        static let deviceTokens = "device_tokens"
    }
    
    // MARK: - Storage Paths
    
    struct StoragePaths {
        /// Item images path format: items/{itemId}/{imageId}.jpg
        static func itemImage(itemId: String, imageId: String) -> String {
            "items/\(itemId)/\(imageId).jpg"
        }
        
        /// Profile image path format: profiles/{userId}/avatar.jpg
        static func profileImage(userId: String) -> String {
            "profiles/\(userId)/avatar.jpg"
        }
        
        /// Verification document path format: verification/{userId}/{documentType}.jpg
        static func verificationDocument(userId: String, documentType: String) -> String {
            "verification/\(userId)/\(documentType).jpg"
        }
        
        /// Thumbnail path format: thumbnails/{itemId}/{imageId}_thumb.jpg
        static func thumbnail(itemId: String, imageId: String) -> String {
            "thumbnails/\(itemId)/\(imageId)_thumb.jpg"
        }
    }
    
    // MARK: - User Defaults Keys
    
    struct UserDefaultsKeys {
        static let userId = "userId"
        static let userEmail = "userEmail"
        static let userName = "userName"
        static let isLoggedIn = "isLoggedIn"
        static let deviceToken = "deviceToken"
        static let fcmToken = "fcmToken"
        static let onboardingCompleted = "onboardingCompleted"
        static let selectedTheme = "selectedTheme"
        static let notificationsEnabled = "notificationsEnabled"
        static let locationPermissionAsked = "locationPermissionAsked"
        static let lastLocationUpdate = "lastLocationUpdate"
        static let searchHistory = "searchHistory"
        static let recentCategories = "recentCategories"
        static let walletBalance = "walletBalance"
    }
    
    // MARK: - Notification Names
    
    struct NotificationNames {
        static let userLoggedIn = Notification.Name("UserLoggedIn")
        static let userLoggedOut = Notification.Name("UserLoggedOut")
        static let userProfileUpdated = Notification.Name("UserProfileUpdated")
        static let newMessageReceived = Notification.Name("NewMessageReceived")
        static let bookingUpdated = Notification.Name("BookingUpdated")
        static let paymentCompleted = Notification.Name("PaymentCompleted")
        static let reviewRequested = Notification.Name("ReviewRequested")
        static let deliveryLocationUpdated = Notification.Name("DeliveryLocationUpdated")
        static let verificationUpdated = Notification.Name("VerificationUpdated")
        static let walletUpdated = Notification.Name("WalletUpdated")
        static let itemFavorited = Notification.Name("ItemFavorited")
        static let itemUnfavorited = Notification.Name("ItemUnfavorited")
    }
    
    // MARK: - Item Categories
    
    struct Categories {
        static let all = [
            "Electronics",
            "Furniture",
            "Tools",
            "Sports",
            "Books",
            "Appliances",
            "Vehicles",
            "Clothing",
            "Garden",
            "Baby",
            "Gaming",
            "Music",
            "Photo",
            "Camping",
            "Party",
            "Other"
        ]
        
        static let popular = [
            "Electronics",
            "Furniture",
            "Tools",
            "Sports",
            "Appliances"
        ]
    }
    
    // MARK: - Item Conditions
    
    struct Conditions {
        static let all = [
            "New",
            "Like New",
            "Excellent",
            "Good",
            "Fair",
            "Poor"
        ]
        
        static let recommended = [
            "New",
            "Like New",
            "Excellent",
            "Good"
        ]
    }
    
    // MARK: - Booking Status
    
    struct BookingStatus {
        static let pending = "pending"
        static let pendingPayment = "pending_payment"
        static let confirmed = "confirmed"
        static let active = "active"
        static let inUse = "in_use"
        static let completed = "completed"
        static let cancelled = "cancelled"
        static let disputed = "disputed"
        static let overdue = "overdue"
        
        static let all = [
            pending,
            pendingPayment,
            confirmed,
            active,
            inUse,
            completed,
            cancelled,
            disputed,
            overdue
        ]
    }
    
    // MARK: - Payment Methods
    
    struct PaymentMethods {
        static let upi = "UPI"
        static let cod = "COD"
        static let wallet = "Wallet"
        static let card = "Card"
        
        static let all = [upi, cod, wallet, card]
        static let available = [upi, cod, wallet] // Card disabled for now
    }
    
    // MARK: - Payment Status
    
    struct PaymentStatus {
        static let pending = "pending"
        static let processing = "processing"
        static let success = "success"
        static let failed = "failed"
        static let refunded = "refunded"
        static let cancelled = "cancelled"
    }
    
    // MARK: - UPI Apps (Mock)
    
    struct UPIApps {
        static let googlePay = "Google Pay"
        static let phonePe = "PhonePe"
        static let paytm = "Paytm"
        static let bhim = "BHIM"
        static let amazonPay = "Amazon Pay"
        
        static let all = [googlePay, phonePe, paytm, bhim, amazonPay]
    }
    
    // MARK: - Location
    
    struct Location {
        /// Default location (Chennai, Tamil Nadu, IN)
        static let defaultLocation = CLLocationCoordinate2D(
            latitude: 13.0827,
            longitude: 80.2707
        )
        
        /// Default city
        static let defaultCity = "Chennai"
        
        /// Default region
        static let defaultRegion = "Tamil Nadu"
        
        /// Default country
        static let defaultCountry = "India"
        
        /// Search radius options (in km)
        static let searchRadiusOptions = [1, 2, 5, 10, 25, 50, 100]
        
        /// Default search radius (in km)
        static let defaultSearchRadius: Double = 10
        
        /// Maximum delivery distance (in km)
        static let maxDeliveryDistance: Double = 50
        
        /// Location update interval (seconds)
        static let locationUpdateInterval: TimeInterval = 5
        
        /// Location accuracy threshold (meters)
        static let locationAccuracyThreshold: Double = 50
    }
    
    // MARK: - Map
    
    struct Map {
        /// Map zoom levels
        static let zoomLevelClose: Double = 15
        static let zoomLevelMedium: Double = 13
        static let zoomLevelFar: Double = 11
        
        /// Map span (in degrees)
        static let spanClose: Double = 0.01
        static let spanMedium: Double = 0.05
        static let spanFar: Double = 0.1
        
        /// Delivery partner update interval (seconds)
        static let deliveryPartnerUpdateInterval: TimeInterval = 10
        
        /// Route polyline color
        static let routeColor = "#34C759"
        
        /// Route polyline width
        static let routeWidth: CGFloat = 4
    }
    
    // MARK: - Validation Rules
    
    struct Validation {
        // Email
        static let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        
        // Phone (Indian format)
        static let phoneRegex = "^[6-9]\\d{9}$"
        
        // Password
        static let passwordMinLength = 8
        static let passwordMaxLength = 128
        static let passwordRegex = "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d@$!%*#?&]{8,}$"
        
        // Item
        static let itemTitleMinLength = 3
        static let itemTitleMaxLength = 100
        static let itemDescriptionMinLength = 20
        static let itemDescriptionMaxLength = 2000
        static let itemRequiredImages = 3
        static let itemMaxImages = 10
        static let itemImageMinWidth: CGFloat = 600
        static let itemImageMinHeight: CGFloat = 400
        static let itemImageMaxSizeMB: Double = 10
        
        // Price
        static let minPrice: Double = 1
        static let maxPrice: Double = 100000
        static let minDeposit: Double = 0
        static let maxDeposit: Double = 50000
        
        // Rental
        static let minRentalDays = 1
        static let maxRentalDays = 90
        static let advanceBookingDays = 180
        
        // Rating
        static let minRating = 1
        static let maxRating = 5
        static let reviewMinLength = 10
        static let reviewMaxLength = 500
    }
    
    // MARK: - API Configuration
    
    struct API {
        /// Request timeout
        static let timeout: TimeInterval = 30
        
        /// Image upload timeout
        static let imageUploadTimeout: TimeInterval = 60
        
        /// Max retries for failed requests
        static let maxRetries = 3
        
        /// Retry delay (seconds)
        static let retryDelay: TimeInterval = 2
        
        /// Pagination
        static let defaultPageSize = 20
        static let maxPageSize = 100
    }
    
    // MARK: - Cache
    
    struct Cache {
        /// Image cache size limit (MB)
        static let imageCacheSizeMB = 50
        
        /// Image cache count limit
        static let imageCacheCountLimit = 100
        
        /// Data cache expiry (seconds)
        static let dataCacheExpiry: TimeInterval = 3600 // 1 hour
        
        /// Search results cache expiry (seconds)
        static let searchCacheExpiry: TimeInterval = 300 // 5 minutes
    }
    
    // MARK: - Notifications
    
    struct PushNotifications {
        /// Notification types
        static let newMessage = "new_message"
        static let bookingUpdate = "booking_update"
        static let paymentSuccess = "payment_success"
        static let reviewRequest = "review_request"
        static let deliveryUpdate = "delivery_update"
        static let verificationComplete = "verification_complete"
        static let itemApproved = "item_approved"
        static let itemRejected = "item_rejected"
        
        /// Notification categories
        static let messageCategory = "MESSAGE_CATEGORY"
        static let bookingCategory = "BOOKING_CATEGORY"
        static let paymentCategory = "PAYMENT_CATEGORY"
    }
    
    // MARK: - Deep Links
    
    struct DeepLinks {
        static let scheme = "greenrent"
        static let host = "greenrent.app"
        
        static func itemURL(itemId: String) -> URL? {
            URL(string: "\(scheme)://item/\(itemId)")
        }
        
        static func bookingURL(bookingId: String) -> URL? {
            URL(string: "\(scheme)://booking/\(bookingId)")
        }
        
        static func chatURL(chatId: String) -> URL? {
            URL(string: "\(scheme)://chat/\(chatId)")
        }
        
        static func profileURL(userId: String) -> URL? {
            URL(string: "\(scheme)://profile/\(userId)")
        }
    }
    
    // MARK: - Analytics Events
    
    struct AnalyticsEvents {
        static let appLaunched = "app_launched"
        static let userSignedUp = "user_signed_up"
        static let userLoggedIn = "user_logged_in"
        static let itemViewed = "item_viewed"
        static let itemCreated = "item_created"
        static let bookingCreated = "booking_created"
        static let paymentCompleted = "payment_completed"
        static let reviewSubmitted = "review_submitted"
        static let searchPerformed = "search_performed"
        static let categorySelected = "category_selected"
        static let filterApplied = "filter_applied"
        static let itemShared = "item_shared"
        static let itemFavorited = "item_favorited"
    }
    
    // MARK: - Error Messages
    
    struct ErrorMessages {
        static let networkError = "Unable to connect. Please check your internet connection."
        static let serverError = "Something went wrong. Please try again later."
        static let authenticationError = "Authentication failed. Please log in again."
        static let validationError = "Please check your input and try again."
        static let imageUploadError = "Failed to upload image. Please try again."
        static let locationError = "Unable to get your location. Please enable location services."
        static let permissionDenied = "Permission denied. Please enable in Settings."
        static let itemNotFound = "Item not found or no longer available."
        static let bookingError = "Unable to complete booking. Please try again."
        static let paymentError = "Payment failed. Please try again."
    }
    
    // MARK: - Success Messages
    
    struct SuccessMessages {
        static let itemCreated = "Item listed successfully!"
        static let bookingCreated = "Booking confirmed!"
        static let paymentSuccess = "Payment successful!"
        static let reviewSubmitted = "Review submitted successfully!"
        static let profileUpdated = "Profile updated successfully!"
        static let passwordChanged = "Password changed successfully!"
        static let verificationSubmitted = "Verification documents submitted!"
    }
    
    // MARK: - Placeholders
    
    struct Placeholders {
        static let searchItems = "Search for items..."
        static let itemTitle = "Enter item title"
        static let itemDescription = "Describe your item..."
        static let price = "Price per day (₹)"
        static let deposit = "Security deposit (₹)"
        static let email = "Email address"
        static let password = "Password"
        static let name = "Full name"
        static let phone = "Phone number"
        static let message = "Type a message..."
        static let review = "Write your review..."
    }
    
    // MARK: - Demo/Mock Data
    
    struct Demo {
        /// Enable demo mode
        static let enabled = false
        
        /// Demo user credentials
        static let demoEmail = "demo@greenrent.app"
        static let demoPassword = "demo1234"
        
        /// Simulated delivery partner location updates
        static let simulateDeliveryTracking = true
        
        /// Mock payment delay (seconds)
        static let mockPaymentDelay: TimeInterval = 2
        
        /// Mock OTP
        static let mockOTP = "123456"
    }
    
    // MARK: - Feature Flags
    
    struct FeatureFlags {
        /// Enable chat feature
        static let chatEnabled = true
        
        /// Enable wallet feature
        static let walletEnabled = true
        
        /// Enable reviews/ratings
        static let reviewsEnabled = true
        
        /// Enable favorites
        static let favoritesEnabled = true
        
        /// Enable admin panel
        static let adminPanelEnabled = true
        
        /// Enable push notifications
        static let pushNotificationsEnabled = true
        
        /// Enable live tracking
        static let liveTrackingEnabled = true
        
        /// Enable Apple Sign In
        static let appleSignInEnabled = true
        
        /// Enable Google Sign In
        static let googleSignInEnabled = false
    }
    
    // MARK: - Legal
    
    struct Legal {
        static let copyrightYear = "2024"
        static let companyName = "GreenRent Technologies Pvt. Ltd."
        static let minimumAge = 18
    }
    
    // MARK: - Social
    
    struct Social {
        static let facebookURL = "https://facebook.com/greenrent"
        static let twitterURL = "https://twitter.com/greenrent"
        static let instagramURL = "https://instagram.com/greenrent"
        static let linkedinURL = "https://linkedin.com/company/greenrent"
    }
}

// MARK: - Environment Helper

extension Constants {
    
    /// Check if running in debug mode
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    /// Check if running in simulator
    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    
    /// Current environment
    enum Environment {
        case development
        case staging
        case production
        
        static var current: Environment {
            #if DEBUG
            return .development
            #else
            return .production
            #endif
        }
    }
}

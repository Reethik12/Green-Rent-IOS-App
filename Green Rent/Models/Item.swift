//
//  Item.swift
//  GreenRent
//
//  Item model for rental listings
//

import Foundation
import CoreLocation

// MARK: - Item Model

struct Item: Identifiable, Codable, Equatable {
    
    // MARK: - Properties
    
    let id: String
    var ownerId: String
    
    var title: String
    var description: String
    var categoryId: String
    var condition: ItemCondition
    
    var pricePerDay: Double
    var pricePerWeek: Double?
    var pricePerMonth: Double?
    var deposit: Double
    var currency: String
    
    var images: [String]
    var thumbnails: [String]
    var primaryImageIndex: Int
    
    var location: Location
    var address: String?
    var isDeliveryAvailable: Bool
    var deliveryRadius: Double?
    var deliveryFee: Double?
    
    var status: ItemStatus
    var availability: ItemAvailability
    var minRentalDays: Int
    var maxRentalDays: Int
    
    var specifications: [String: String]?
    var tags: [String]
    
    var viewCount: Int
    var favoriteCount: Int
    var bookingCount: Int
    var averageRating: Double
    var ratingCount: Int
    
    var isVerified: Bool
    var isFeatured: Bool
    var isPremium: Bool
    var isPromoted: Bool
    
    var createdAt: Date
    var updatedAt: Date
    var publishedAt: Date?
    var expiresAt: Date?
    var lastRentedAt: Date?
    
    // Relationships (populated separately)
    // var owner: User?
    // var ratings: [Rating]?
    // var activeBooking: Booking?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case title
        case description
        case categoryId = "category_id"
        case condition
        case pricePerDay = "price_per_day"
        case pricePerWeek = "price_per_week"
        case pricePerMonth = "price_per_month"
        case deposit
        case currency
        case images
        case thumbnails
        case primaryImageIndex = "primary_image_index"
        case location
        case address
        case isDeliveryAvailable = "is_delivery_available"
        case deliveryRadius = "delivery_radius"
        case deliveryFee = "delivery_fee"
        case status
        case availability
        case minRentalDays = "min_rental_days"
        case maxRentalDays = "max_rental_days"
        case specifications
        case tags
        case viewCount = "view_count"
        case favoriteCount = "favorite_count"
        case bookingCount = "booking_count"
        case averageRating = "average_rating"
        case ratingCount = "rating_count"
        case isVerified = "is_verified"
        case isFeatured = "is_featured"
        case isPremium = "is_premium"
        case isPromoted = "is_promoted"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case publishedAt = "published_at"
        case expiresAt = "expires_at"
        case lastRentedAt = "last_rented_at"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        ownerId: String,
        title: String,
        description: String,
        categoryId: String,
        condition: ItemCondition,
        pricePerDay: Double,
        pricePerWeek: Double? = nil,
        pricePerMonth: Double? = nil,
        deposit: Double = 0,
        currency: String = "INR",
        images: [String] = [],
        thumbnails: [String] = [],
        primaryImageIndex: Int = 0,
        location: Location,
        address: String? = nil,
        isDeliveryAvailable: Bool = false,
        deliveryRadius: Double? = nil,
        deliveryFee: Double? = nil,
        status: ItemStatus = .draft,
        availability: ItemAvailability = .available,
        minRentalDays: Int = 1,
        maxRentalDays: Int = 30,
        specifications: [String: String]? = nil,
        tags: [String] = [],
        viewCount: Int = 0,
        favoriteCount: Int = 0,
        bookingCount: Int = 0,
        averageRating: Double = 0,
        ratingCount: Int = 0,
        isVerified: Bool = false,
        isFeatured: Bool = false,
        isPremium: Bool = false,
        isPromoted: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        publishedAt: Date? = nil,
        expiresAt: Date? = nil,
        lastRentedAt: Date? = nil
    ) {
        self.id = id
        self.ownerId = ownerId
        self.title = title
        self.description = description
        self.categoryId = categoryId
        self.condition = condition
        self.pricePerDay = pricePerDay
        self.pricePerWeek = pricePerWeek
        self.pricePerMonth = pricePerMonth
        self.deposit = deposit
        self.currency = currency
        self.images = images
        self.thumbnails = thumbnails
        self.primaryImageIndex = primaryImageIndex
        self.location = location
        self.address = address
        self.isDeliveryAvailable = isDeliveryAvailable
        self.deliveryRadius = deliveryRadius
        self.deliveryFee = deliveryFee
        self.status = status
        self.availability = availability
        self.minRentalDays = minRentalDays
        self.maxRentalDays = maxRentalDays
        self.specifications = specifications
        self.tags = tags
        self.viewCount = viewCount
        self.favoriteCount = favoriteCount
        self.bookingCount = bookingCount
        self.averageRating = averageRating
        self.ratingCount = ratingCount
        self.isVerified = isVerified
        self.isFeatured = isFeatured
        self.isPremium = isPremium
        self.isPromoted = isPromoted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.publishedAt = publishedAt
        self.expiresAt = expiresAt
        self.lastRentedAt = lastRentedAt
    }
    
    // MARK: - Computed Properties
    
    /// Primary image URL
    var primaryImage: String? {
        guard !images.isEmpty, primaryImageIndex < images.count else { return nil }
        return images[primaryImageIndex]
    }
    
    /// Primary thumbnail URL
    var primaryThumbnail: String? {
        guard !thumbnails.isEmpty, primaryImageIndex < thumbnails.count else { return nil }
        return thumbnails[primaryImageIndex]
    }
    
    /// Is item available for rent
    var isAvailable: Bool {
        status == .published && availability == .available
    }
    
    /// Is item currently rented
    var isRented: Bool {
        availability == .rented
    }
    
    /// Is item draft
    var isDraft: Bool {
        status == .draft
    }
    
    /// Is item published
    var isPublished: Bool {
        status == .published
    }
    
    /// Has minimum required images
    var hasRequiredImages: Bool {
        images.count >= Constants.Validation.itemRequiredImages
    }
    
    /// Formatted price
    var formattedPrice: String {
        "₹\(Int(pricePerDay))/day"
    }
    
    /// Formatted price with deposit
    var formattedPriceWithDeposit: String {
        if deposit > 0 {
            return "₹\(Int(pricePerDay))/day + ₹\(Int(deposit)) deposit"
        }
        return formattedPrice
    }
    
    /// Price per week (calculated or explicit)
    var effectivePricePerWeek: Double {
        pricePerWeek ?? (pricePerDay * 7 * 0.9) // 10% discount
    }
    
    /// Price per month (calculated or explicit)
    var effectivePricePerMonth: Double {
        pricePerMonth ?? (pricePerDay * 30 * 0.8) // 20% discount
    }
    
    /// Rating stars (0-5)
    var ratingStars: Int {
        Int(round(averageRating))
    }
    
    /// Has ratings
    var hasRatings: Bool {
        ratingCount > 0
    }
    
    /// Formatted rating
    var formattedRating: String {
        if ratingCount == 0 {
            return "No ratings yet"
        }
        return String(format: "%.1f (%d)", averageRating, ratingCount)
    }
    
    /// Time since created
    var timeSinceCreated: String {
        createdAt.relativeTimeString
    }
    
    /// Time since last rented
    var timeSinceLastRented: String? {
        lastRentedAt?.relativeTimeString
    }
    
    /// Is new (created within 7 days)
    var isNew: Bool {
        let daysSinceCreation = Date().daysBetween(createdAt)
        return daysSinceCreation <= 7
    }
    
    /// Distance from user location (requires location manager)
    func distance(from coordinate: CLLocationCoordinate2D) -> Double {
        LocationManager.shared.distance(from: coordinate, to: location.coordinate)
    }
    
    /// Formatted distance
    func formattedDistance(from coordinate: CLLocationCoordinate2D) -> String {
        let km = distance(from: coordinate)
        return LocationManager.shared.formatDistance(km)
    }
    
    /// Can be edited
    var canBeEdited: Bool {
        availability != .rented
    }
    
    /// Can be deleted
    var canBeDeleted: Bool {
        bookingCount == 0 && availability != .rented
    }
    
    /// Badges (new, featured, premium, verified)
    var badges: [ItemBadge] {
        var badges: [ItemBadge] = []
        
        if isNew {
            badges.append(.new)
        }
        
        if isFeatured {
            badges.append(.featured)
        }
        
        if isPremium {
            badges.append(.premium)
        }
        
        if isVerified {
            badges.append(.verified)
        }
        
        return badges
    }
}

// MARK: - Relationships Extension

extension Item {
    /// Relationships (populated separately and not part of Codable/Equatable)
    var owner: User? { nil } // Adjust implementation as needed
    var ratings: [Rating]? { nil } // Adjust implementation as needed
    var activeBooking: Booking? { nil } // Adjust implementation as needed
}

// MARK: - Item Status

enum ItemStatus: String, Codable, CaseIterable {
    case draft = "draft"
    case pendingReview = "pending_review"
    case published = "published"
    case suspended = "suspended"
    case deleted = "deleted"
    
    var displayName: String {
        switch self {
        case .draft:
            return "Draft"
        case .pendingReview:
            return "Pending Review"
        case .published:
            return "Published"
        case .suspended:
            return "Suspended"
        case .deleted:
            return "Deleted"
        }
    }
    
    var icon: String {
        switch self {
        case .draft:
            return "doc.text"
        case .pendingReview:
            return "clock"
        case .published:
            return "checkmark.circle"
        case .suspended:
            return "pause.circle"
        case .deleted:
            return "trash"
        }
    }
}

// MARK: - Item Availability

enum ItemAvailability: String, Codable, CaseIterable {
    case available = "available"
    case rented = "rented"
    case unavailable = "unavailable"
    case maintenance = "maintenance"
    
    var displayName: String {
        switch self {
        case .available:
            return "Available"
        case .rented:
            return "Rented"
        case .unavailable:
            return "Unavailable"
        case .maintenance:
            return "Under Maintenance"
        }
    }
    
    var icon: String {
        switch self {
        case .available:
            return "checkmark.circle.fill"
        case .rented:
            return "clock.fill"
        case .unavailable:
            return "xmark.circle.fill"
        case .maintenance:
            return "wrench.fill"
        }
    }
}

// MARK: - Item Condition

enum ItemCondition: String, Codable, CaseIterable {
    case new = "new"
    case likeNew = "like_new"
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    
    var displayName: String {
        switch self {
        case .new:
            return "New"
        case .likeNew:
            return "Like New"
        case .excellent:
            return "Excellent"
        case .good:
            return "Good"
        case .fair:
            return "Fair"
        case .poor:
            return "Poor"
        }
    }
    
    var description: String {
        switch self {
        case .new:
            return "Brand new, never used"
        case .likeNew:
            return "Barely used, looks new"
        case .excellent:
            return "Minimal wear, great condition"
        case .good:
            return "Some wear, fully functional"
        case .fair:
            return "Visible wear, works well"
        case .poor:
            return "Heavy wear, functional issues"
        }
    }
    
    var icon: String {
        switch self {
        case .new:
            return "sparkles"
        case .likeNew:
            return "star.fill"
        case .excellent:
            return "star.leadinghalf.filled"
        case .good:
            return "star"
        case .fair:
            return "star.slash"
        case .poor:
            return "star.slash.fill"
        }
    }
}

// MARK: - Item Badge

enum ItemBadge {
    case new
    case featured
    case premium
    case verified
    
    var text: String {
        switch self {
        case .new:
            return "NEW"
        case .featured:
            return "FEATURED"
        case .premium:
            return "PREMIUM"
        case .verified:
            return "VERIFIED"
        }
    }
    
    var icon: String {
        switch self {
        case .new:
            return "sparkles"
        case .featured:
            return "star.fill"
        case .premium:
            return "crown.fill"
        case .verified:
            return "checkmark.seal.fill"
        }
    }
}

// MARK: - Supabase Conversion

extension Item {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Item? {
        guard let id = dictionary["id"] as? String,
              let ownerId = dictionary["owner_id"] as? String,
              let title = dictionary["title"] as? String,
              let description = dictionary["description"] as? String,
              let categoryId = dictionary["category_id"] as? String,
              let conditionString = dictionary["condition"] as? String,
              let pricePerDay = dictionary["price_per_day"] as? Double,
              let statusString = dictionary["status"] as? String,
              let availabilityString = dictionary["availability"] as? String else {
            return nil
        }
        
        guard let condition = ItemCondition(rawValue: conditionString),
              let status = ItemStatus(rawValue: statusString),
              let availability = ItemAvailability(rawValue: availabilityString) else {
            return nil
        }
        
        let location = Location.from(dictionary: dictionary["location"] as? [String: Any]) ?? Location.default
        
        return Item(
            id: id,
            ownerId: ownerId,
            title: title,
            description: description,
            categoryId: categoryId,
            condition: condition,
            pricePerDay: pricePerDay,
            pricePerWeek: dictionary["price_per_week"] as? Double,
            pricePerMonth: dictionary["price_per_month"] as? Double,
            deposit: dictionary["deposit"] as? Double ?? 0,
            currency: dictionary["currency"] as? String ?? "INR",
            images: dictionary["images"] as? [String] ?? [],
            thumbnails: dictionary["thumbnails"] as? [String] ?? [],
            primaryImageIndex: dictionary["primary_image_index"] as? Int ?? 0,
            location: location,
            address: dictionary["address"] as? String,
            isDeliveryAvailable: dictionary["is_delivery_available"] as? Bool ?? false,
            deliveryRadius: dictionary["delivery_radius"] as? Double,
            deliveryFee: dictionary["delivery_fee"] as? Double,
            status: status,
            availability: availability,
            minRentalDays: dictionary["min_rental_days"] as? Int ?? 1,
            maxRentalDays: dictionary["max_rental_days"] as? Int ?? 30,
            specifications: dictionary["specifications"] as? [String: String],
            tags: dictionary["tags"] as? [String] ?? [],
            viewCount: dictionary["view_count"] as? Int ?? 0,
            favoriteCount: dictionary["favorite_count"] as? Int ?? 0,
            bookingCount: dictionary["booking_count"] as? Int ?? 0,
            averageRating: dictionary["average_rating"] as? Double ?? 0,
            ratingCount: dictionary["rating_count"] as? Int ?? 0,
            isVerified: dictionary["is_verified"] as? Bool ?? false,
            isFeatured: dictionary["is_featured"] as? Bool ?? false,
            isPremium: dictionary["is_premium"] as? Bool ?? false,
            isPromoted: dictionary["is_promoted"] as? Bool ?? false,
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date(),
            publishedAt: Date.fromSupabase(dictionary["published_at"] as? String ?? ""),
            expiresAt: Date.fromSupabase(dictionary["expires_at"] as? String ?? ""),
            lastRentedAt: Date.fromSupabase(dictionary["last_rented_at"] as? String ?? "")
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "owner_id": ownerId,
            "title": title,
            "description": description,
            "category_id": categoryId,
            "condition": condition.rawValue,
            "price_per_day": pricePerDay,
            "deposit": deposit,
            "currency": currency,
            "images": images,
            "thumbnails": thumbnails,
            "primary_image_index": primaryImageIndex,
            "location": location.toDictionary(),
            "is_delivery_available": isDeliveryAvailable,
            "status": status.rawValue,
            "availability": availability.rawValue,
            "min_rental_days": minRentalDays,
            "max_rental_days": maxRentalDays,
            "tags": tags,
            "view_count": viewCount,
            "favorite_count": favoriteCount,
            "booking_count": bookingCount,
            "average_rating": averageRating,
            "rating_count": ratingCount,
            "is_verified": isVerified,
            "is_featured": isFeatured,
            "is_premium": isPremium,
            "is_promoted": isPromoted,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let pricePerWeek = pricePerWeek {
            dict["price_per_week"] = pricePerWeek
        }
        
        if let pricePerMonth = pricePerMonth {
            dict["price_per_month"] = pricePerMonth
        }
        
        if let address = address {
            dict["address"] = address
        }
        
        if let deliveryRadius = deliveryRadius {
            dict["delivery_radius"] = deliveryRadius
        }
        
        if let deliveryFee = deliveryFee {
            dict["delivery_fee"] = deliveryFee
        }
        
        if let specifications = specifications {
            dict["specifications"] = specifications
        }
        
        if let publishedAt = publishedAt {
            dict["published_at"] = publishedAt.supabaseTimestamp
        }
        
        if let expiresAt = expiresAt {
            dict["expires_at"] = expiresAt.supabaseTimestamp
        }
        
        if let lastRentedAt = lastRentedAt {
            dict["last_rented_at"] = lastRentedAt.supabaseTimestamp
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension Item {
    
    static var mock: Item {
        Item(
            id: "item_1",
            ownerId: "user_1",
            title: "Canon EOS 90D DSLR Camera",
            description: "Professional DSLR camera in excellent condition. Perfect for photography enthusiasts and professionals. Includes camera body, 18-135mm lens, battery, and charger. Well-maintained and regularly serviced.",
            categoryId: "cat_photo",
            condition: .excellent,
            pricePerDay: 500,
            pricePerWeek: 3000,
            pricePerMonth: 10000,
            deposit: 5000,
            images: [
                "https://example.com/camera1.jpg",
                "https://example.com/camera2.jpg",
                "https://example.com/camera3.jpg"
            ],
            thumbnails: [
                "https://example.com/camera1_thumb.jpg",
                "https://example.com/camera2_thumb.jpg",
                "https://example.com/camera3_thumb.jpg"
            ],
            location: Location.default,
            address: "T. Nagar, Chennai, Tamil Nadu",
            isDeliveryAvailable: true,
            deliveryRadius: 15,
            deliveryFee: 100,
            status: .published,
            availability: .available,
            minRentalDays: 1,
            maxRentalDays: 30,
            specifications: [
                "Brand": "Canon",
                "Model": "EOS 90D",
                "Megapixels": "32.5 MP",
                "Lens": "18-135mm"
            ],
            tags: ["camera", "dslr", "canon", "photography"],
            viewCount: 125,
            favoriteCount: 18,
            bookingCount: 7,
            averageRating: 4.8,
            ratingCount: 6,
            isVerified: true,
            isFeatured: true,
            publishedAt: Date().adding(days: -10)
        )
    }
    
    static var mockElectricDrill: Item {
        Item(
            id: "item_2",
            ownerId: "user_1",
            title: "Bosch Professional Electric Drill",
            description: "Heavy-duty electric drill for professional and DIY use.",
            categoryId: "cat_tools",
            condition: .good,
            pricePerDay: 150,
            deposit: 1000,
            images: ["drill1.jpg", "drill2.jpg", "drill3.jpg"],
            thumbnails: [],
            primaryImageIndex: 0,
            location: Location.default,
            tags: [],
            averageRating: 4.5,
            ratingCount: 12,
            isVerified: false,
            isFeatured: false
        )
    }
    
    static var mockGamingConsole: Item {
        Item(
            id: "item_3",
            ownerId: "user_1",
            title: "PlayStation 5 Console",
            description: "Latest PS5 gaming console with two controllers and popular games.",
            categoryId: "cat_gaming",
            condition: .likeNew,
            pricePerDay: 400,
            deposit: 10000,
            images: [],
            thumbnails: [],
            primaryImageIndex: 0,
            location: Location.default,
            tags: [],
            averageRating: 5.0,
            ratingCount: 15,
            isVerified: false,
            isFeatured: true
        )
    }
    
    static var mockTent: Item {
        Item(
            id: "item_4",
            ownerId: "user_1",
            title: "4-Person Camping Tent",
            description: "Waterproof camping tent perfect for weekend getaways.",
            categoryId: "cat_camping",
            condition: .excellent,
            pricePerDay: 300,
            deposit: 2000,
            images: [],
            thumbnails: [],
            primaryImageIndex: 0,
            location: Location.default,
            tags: [],
            averageRating: 4.2,
            ratingCount: 8,
            isVerified: false,
            isFeatured: false
        )
    }
    
    static var mockBicycle: Item {
        Item(
            id: "item_5",
            ownerId: "user_1",
            title: "Mountain Bike - Trek X-Caliber",
            description: "High-performance mountain bike for trails and city rides.",
            categoryId: "cat_vehicles",
            condition: .good,
            pricePerDay: 200,
            deposit: 3000,
            images: [],
            thumbnails: [],
            primaryImageIndex: 0,
            location: Location.default,
            tags: [],
            averageRating: 4.6,
            ratingCount: 10,
            isVerified: false,
            isFeatured: false
        )
    }
    
    static var mockList: [Item] {
        [
            mock,
            mockElectricDrill,
            mockGamingConsole,
            mockTent,
            mockBicycle
        ]
    }
}


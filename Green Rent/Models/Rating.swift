//
//  Rating.swift
//  GreenRent
//
//  Rating and review model for user feedback
//

import Foundation
import SwiftUI

// MARK: - Rating Model

struct Rating: Identifiable, Codable, Equatable {
    
    // MARK: - Properties
    
    let id: String
    let bookingId: String
    let itemId: String?
    let reviewerId: String
    let revieweeId: String
    
    var rating: Int
    var comment: String?
    var type: RatingType
    
    var positivePoints: [String]?
    var negativePoints: [String]?
    var images: [String]?
    
    var isVerifiedRental: Bool
    var isEdited: Bool
    var isReported: Bool
    var reportReason: String?
    
    var helpfulCount: Int
    var notHelpfulCount: Int
    
    var ownerResponse: String?
    var ownerRespondedAt: Date?
    
    var createdAt: Date
    var updatedAt: Date
    var editedAt: Date?
    
    // Relationships (populated separately)
    var reviewer: User?
    var reviewee: User?
    var item: Item?
    var booking: Booking?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case bookingId = "booking_id"
        case itemId = "item_id"
        case reviewerId = "reviewer_id"
        case revieweeId = "reviewee_id"
        case rating
        case comment
        case type
        case positivePoints = "positive_points"
        case negativePoints = "negative_points"
        case images
        case isVerifiedRental = "is_verified_rental"
        case isEdited = "is_edited"
        case isReported = "is_reported"
        case reportReason = "report_reason"
        case helpfulCount = "helpful_count"
        case notHelpfulCount = "not_helpful_count"
        case ownerResponse = "owner_response"
        case ownerRespondedAt = "owner_responded_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case editedAt = "edited_at"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        bookingId: String,
        itemId: String? = nil,
        reviewerId: String,
        revieweeId: String,
        rating: Int,
        comment: String? = nil,
        type: RatingType,
        positivePoints: [String]? = nil,
        negativePoints: [String]? = nil,
        images: [String]? = nil,
        isVerifiedRental: Bool = true,
        isEdited: Bool = false,
        isReported: Bool = false,
        reportReason: String? = nil,
        helpfulCount: Int = 0,
        notHelpfulCount: Int = 0,
        ownerResponse: String? = nil,
        ownerRespondedAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        editedAt: Date? = nil,
        reviewer: User? = nil,
        reviewee: User? = nil,
        item: Item? = nil,
        booking: Booking? = nil
    ) {
        self.id = id
        self.bookingId = bookingId
        self.itemId = itemId
        self.reviewerId = reviewerId
        self.revieweeId = revieweeId
        self.rating = rating
        self.comment = comment
        self.type = type
        self.positivePoints = positivePoints
        self.negativePoints = negativePoints
        self.images = images
        self.isVerifiedRental = isVerifiedRental
        self.isEdited = isEdited
        self.isReported = isReported
        self.reportReason = reportReason
        self.helpfulCount = helpfulCount
        self.notHelpfulCount = notHelpfulCount
        self.ownerResponse = ownerResponse
        self.ownerRespondedAt = ownerRespondedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.editedAt = editedAt
        self.reviewer = reviewer
        self.reviewee = reviewee
        self.item = item
        self.booking = booking
    }
    
    // MARK: - Computed Properties
    
    /// Star rating (1-5)
    var stars: Int {
        max(1, min(5, rating))
    }
    
    /// Is valid rating
    var isValidRating: Bool {
        rating >= Constants.Validation.minRating &&
        rating <= Constants.Validation.maxRating
    }
    
    /// Has comment
    var hasComment: Bool {
        comment != nil && !(comment?.isEmpty ?? true)
    }
    
    /// Has images
    var hasImages: Bool {
        images?.isEmpty == false
    }
    
    /// Has owner response
    var hasOwnerResponse: Bool {
        ownerResponse != nil && !(ownerResponse?.isEmpty ?? true)
    }
    
    /// Time since created
    var timeAgo: String {
        createdAt.relativeTimeString
    }
    
    /// Formatted date
    var formattedDate: String {
        createdAt.formatted("MMM d, yyyy")
    }
    
    /// Rating text
    var ratingText: String {
        switch rating {
        case 5:
            return "Excellent"
        case 4:
            return "Good"
        case 3:
            return "Average"
        case 2:
            return "Below Average"
        case 1:
            return "Poor"
        default:
            return "Unknown"
        }
    }
    
    /// Rating color
    var ratingColor: Color {
        Theme.Colors.ratingColor(for: Double(rating))
    }
    
    /// Helpfulness ratio
    var helpfulnessRatio: Double {
        let total = helpfulCount + notHelpfulCount
        guard total > 0 else { return 0 }
        return Double(helpfulCount) / Double(total)
    }
    
    /// Is helpful (more than 60% helpful votes)
    var isHelpful: Bool {
        helpfulnessRatio > 0.6 && (helpfulCount + notHelpfulCount) >= 5
    }
    
    /// Can be edited (within 7 days)
    var canBeEdited: Bool {
        let daysSinceCreation = Date().daysBetween(createdAt)
        return daysSinceCreation <= 7 && !isReported
    }
    
    /// Can be deleted (within 24 hours)
    var canBeDeleted: Bool {
        let hoursSinceCreation = Date().hoursBetween(createdAt)
        return hoursSinceCreation <= 24 && !hasOwnerResponse
    }
    
    /// Display comment (with edited indicator)
    var displayComment: String? {
        guard let comment = comment else { return nil }
        return isEdited ? "\(comment)\n\n(Edited)" : comment
    }
    
    /// Is recent (within 30 days)
    var isRecent: Bool {
        Date().daysBetween(createdAt) <= 30
    }
    
    /// Star array for display
    var starArray: [Bool] {
        (1...5).map { $0 <= rating }
    }
}

// MARK: - Rating Type

enum RatingType: String, Codable, CaseIterable {
    case itemRating = "item_rating"
    case ownerRating = "owner_rating"
    case renterRating = "renter_rating"
    
    var displayName: String {
        switch self {
        case .itemRating:
            return "Item Rating"
        case .ownerRating:
            return "Owner Rating"
        case .renterRating:
            return "Renter Rating"
        }
    }
    
    var description: String {
        switch self {
        case .itemRating:
            return "Rate the item condition and quality"
        case .ownerRating:
            return "Rate your experience with the owner"
        case .renterRating:
            return "Rate your experience with the renter"
        }
    }
    
    var placeholder: String {
        switch self {
        case .itemRating:
            return "How was the item? Share your experience..."
        case .ownerRating:
            return "How was your experience with the owner?"
        case .renterRating:
            return "How was your experience with the renter?"
        }
    }
}

// MARK: - Rating Criteria

struct RatingCriteria: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let icon: String
    var rating: Int
    
    static let itemCriteria: [RatingCriteria] = [
        RatingCriteria(title: "Condition", icon: "sparkles", rating: 0),
        RatingCriteria(title: "Cleanliness", icon: "leaf", rating: 0),
        RatingCriteria(title: "As Described", icon: "checkmark.circle", rating: 0),
        RatingCriteria(title: "Value for Money", icon: "dollarsign.circle", rating: 0)
    ]
    
    static let ownerCriteria: [RatingCriteria] = [
        RatingCriteria(title: "Communication", icon: "message", rating: 0),
        RatingCriteria(title: "Responsiveness", icon: "clock", rating: 0),
        RatingCriteria(title: "Professionalism", icon: "star", rating: 0),
        RatingCriteria(title: "Overall Experience", icon: "hand.thumbsup", rating: 0)
    ]
    
    static let renterCriteria: [RatingCriteria] = [
        RatingCriteria(title: "Item Care", icon: "heart", rating: 0),
        RatingCriteria(title: "Timeliness", icon: "clock", rating: 0),
        RatingCriteria(title: "Communication", icon: "message", rating: 0),
        RatingCriteria(title: "Overall Experience", icon: "hand.thumbsup", rating: 0)
    ]
}

// MARK: - Rating Summary

struct RatingSummary: Codable, Equatable {
    var averageRating: Double
    var totalRatings: Int
    var fiveStars: Int
    var fourStars: Int
    var threeStars: Int
    var twoStars: Int
    var oneStar: Int
    
    var distribution: [(stars: Int, count: Int, percentage: Double)] {
        [
            (5, fiveStars, percentage(for: fiveStars)),
            (4, fourStars, percentage(for: fourStars)),
            (3, threeStars, percentage(for: threeStars)),
            (2, twoStars, percentage(for: twoStars)),
            (1, oneStar, percentage(for: oneStar))
        ]
    }
    
    private func percentage(for count: Int) -> Double {
        guard totalRatings > 0 else { return 0 }
        return (Double(count) / Double(totalRatings)) * 100
    }
    
    var formattedAverage: String {
        String(format: "%.1f", averageRating)
    }
    
    static func calculate(from ratings: [Rating]) -> RatingSummary {
        guard !ratings.isEmpty else {
            return RatingSummary(
                averageRating: 0,
                totalRatings: 0,
                fiveStars: 0,
                fourStars: 0,
                threeStars: 0,
                twoStars: 0,
                oneStar: 0
            )
        }
        
        let total = ratings.count
        let sum = ratings.reduce(0) { $0 + $1.rating }
        let average = Double(sum) / Double(total)
        
        let five = ratings.filter { $0.rating == 5 }.count
        let four = ratings.filter { $0.rating == 4 }.count
        let three = ratings.filter { $0.rating == 3 }.count
        let two = ratings.filter { $0.rating == 2 }.count
        let one = ratings.filter { $0.rating == 1 }.count
        
        return RatingSummary(
            averageRating: average,
            totalRatings: total,
            fiveStars: five,
            fourStars: four,
            threeStars: three,
            twoStars: two,
            oneStar: one
        )
    }
}

// MARK: - Supabase Conversion

extension Rating {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Rating? {
        guard let id = dictionary["id"] as? String,
              let bookingId = dictionary["booking_id"] as? String,
              let reviewerId = dictionary["reviewer_id"] as? String,
              let revieweeId = dictionary["reviewee_id"] as? String,
              let rating = dictionary["rating"] as? Int,
              let typeString = dictionary["type"] as? String else {
            return nil
        }
        
        guard let type = RatingType(rawValue: typeString) else {
            return nil
        }
        
        return Rating(
            id: id,
            bookingId: bookingId,
            itemId: dictionary["item_id"] as? String,
            reviewerId: reviewerId,
            revieweeId: revieweeId,
            rating: rating,
            comment: dictionary["comment"] as? String,
            type: type,
            positivePoints: dictionary["positive_points"] as? [String],
            negativePoints: dictionary["negative_points"] as? [String],
            images: dictionary["images"] as? [String],
            isVerifiedRental: dictionary["is_verified_rental"] as? Bool ?? true,
            isEdited: dictionary["is_edited"] as? Bool ?? false,
            isReported: dictionary["is_reported"] as? Bool ?? false,
            reportReason: dictionary["report_reason"] as? String,
            helpfulCount: dictionary["helpful_count"] as? Int ?? 0,
            notHelpfulCount: dictionary["not_helpful_count"] as? Int ?? 0,
            ownerResponse: dictionary["owner_response"] as? String,
            ownerRespondedAt: Date.fromSupabase(dictionary["owner_responded_at"] as? String ?? ""),
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date(),
            editedAt: Date.fromSupabase(dictionary["edited_at"] as? String ?? "")
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "booking_id": bookingId,
            "reviewer_id": reviewerId,
            "reviewee_id": revieweeId,
            "rating": rating,
            "type": type.rawValue,
            "is_verified_rental": isVerifiedRental,
            "is_edited": isEdited,
            "is_reported": isReported,
            "helpful_count": helpfulCount,
            "not_helpful_count": notHelpfulCount,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let itemId = itemId {
            dict["item_id"] = itemId
        }
        
        if let comment = comment {
            dict["comment"] = comment
        }
        
        if let positivePoints = positivePoints {
            dict["positive_points"] = positivePoints
        }
        
        if let negativePoints = negativePoints {
            dict["negative_points"] = negativePoints
        }
        
        if let images = images {
            dict["images"] = images
        }
        
        if let reportReason = reportReason {
            dict["report_reason"] = reportReason
        }
        
        if let ownerResponse = ownerResponse {
            dict["owner_response"] = ownerResponse
        }
        
        if let ownerRespondedAt = ownerRespondedAt {
            dict["owner_responded_at"] = ownerRespondedAt.supabaseTimestamp
        }
        
        if let editedAt = editedAt {
            dict["edited_at"] = editedAt.supabaseTimestamp
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension Rating {
    
    static var mock: Rating {
        Rating(
            id: "rating_1",
            bookingId: "booking_1",
            itemId: "item_1",
            reviewerId: "user_1",
            revieweeId: "user_2",
            rating: 5,
            comment: "Amazing camera! Everything worked perfectly. The owner was very responsive and helpful. Highly recommend!",
            type: .itemRating,
            positivePoints: ["Great condition", "Clean", "As described"],
            isVerifiedRental: true,
            helpfulCount: 12,
            notHelpfulCount: 1,
            createdAt: Date().adding(days: -5)
        )
    }
    
    static var mockWithResponse: Rating {
        var rating = mock
        rating.id = "rating_2"
        rating.ownerResponse = "Thank you for the wonderful review! It was a pleasure renting to you."
        rating.ownerRespondedAt = Date().adding(days: -4)
        return rating
    }
    
    static var mockNegative: Rating {
        Rating(
            id: "rating_3",
            bookingId: "booking_3",
            itemId: "item_3",
            reviewerId: "user_3",
            revieweeId: "user_4",
            rating: 2,
            comment: "The item had some issues that weren't mentioned in the listing. Communication was slow.",
            type: .itemRating,
            negativePoints: ["Not as described", "Poor communication", "Needs maintenance"],
            isVerifiedRental: true,
            helpfulCount: 8,
            notHelpfulCount: 3,
            createdAt: Date().adding(days: -12)
        )
    }
    
    static var mockOwnerRating: Rating {
        Rating(
            id: "rating_4",
            bookingId: "booking_2",
            itemId: nil,
            reviewerId: "user_2",
            revieweeId: "user_1",
            rating: 5,
            comment: "Great renter! Took excellent care of the equipment and returned it on time. Very professional.",
            type: .renterRating,
            positivePoints: ["Respectful", "On time", "Good communication", "Careful with equipment"],
            isVerifiedRental: true,
            helpfulCount: 5,
            createdAt: Date().adding(days: -3)
        )
    }
    
    static var mockList: [Rating] {
        [
            mock,
            mockWithResponse,
            mockNegative,
            mockOwnerRating
        ]
    }
}

// MARK: - Rating Filter

enum RatingFilter: String, CaseIterable {
    case all = "All"
    case fiveStar = "5 Stars"
    case fourStar = "4 Stars"
    case threeStar = "3 Stars"
    case twoStar = "2 Stars"
    case oneStar = "1 Star"
    case withComments = "With Comments"
    case withImages = "With Images"
    case verified = "Verified"
    
    func matches(_ rating: Rating) -> Bool {
        switch self {
        case .all:
            return true
        case .fiveStar:
            return rating.rating == 5
        case .fourStar:
            return rating.rating == 4
        case .threeStar:
            return rating.rating == 3
        case .twoStar:
            return rating.rating == 2
        case .oneStar:
            return rating.rating == 1
        case .withComments:
            return rating.hasComment
        case .withImages:
            return rating.hasImages
        case .verified:
            return rating.isVerifiedRental
        }
    }
}

// MARK: - Preview

#Preview("Rating Card") {
    VStack(spacing: Theme.Spacing.md) {
        RatingCardPreview(rating: Rating.mock)
        RatingCardPreview(rating: Rating.mockWithResponse)
        RatingCardPreview(rating: Rating.mockNegative)
    }
    .padding()
    .background(Theme.Colors.background)
}

struct RatingCardPreview: View {
    let rating: Rating
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // Header
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reviewer Name")
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                    
                    Text(rating.timeAgo)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if rating.isVerifiedRental {
                    Label("Verified", systemImage: "checkmark.seal.fill")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.success)
                }
            }
            
            // Rating stars
            HStack(spacing: 4) {
                ForEach(rating.starArray.indices, id: \.self) { index in
                    Image(systemName: rating.starArray[index] ? "star.fill" : "star")
                        .font(.caption)
                        .foregroundColor(rating.starArray[index] ? Theme.Colors.ratingFilled : Theme.Colors.ratingEmpty)
                }
                
                Text(rating.ratingText)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .padding(.leading, 4)
            }
            
            // Comment
            if let comment = rating.displayComment {
                Text(comment)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Positive points
            if let positivePoints = rating.positivePoints, !positivePoints.isEmpty {
                HStack(spacing: 4) {
                    ForEach(positivePoints, id: \.self) { point in
                        Text(point)
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.success.opacity(0.1))
                            .foregroundColor(Theme.Colors.success)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
            }
            
            // Owner response
            if let response = rating.ownerResponse {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Owner's Response")
                        .font(Theme.Typography.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.primary)
                    
                    Text(response)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.text)
                }
                .padding(Theme.Spacing.sm)
                .background(Theme.Colors.primary.opacity(0.05))
                .cornerRadius(Theme.Layout.cornerRadiusSM)
            }
            
            // Helpful votes
            if rating.helpfulCount > 0 || rating.notHelpfulCount > 0 {
                Text("\(rating.helpfulCount) people found this helpful")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
}

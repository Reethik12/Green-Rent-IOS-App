//
//  Booking.swift
//  GreenRent
//
//  Booking model for rental transactions
//

import Foundation
import CoreLocation

// MARK: - Booking Model

struct Booking: Identifiable, Codable, Equatable {
    
    // MARK: - Properties
    
    let id: String
    let itemId: String
    let ownerId: String
    let renterId: String
    
    var startDate: Date
    var endDate: Date
    var rentalDays: Int
    
    var pricePerDay: Double
    var totalPrice: Double
    var deposit: Double
    var platformFee: Double
    var finalAmount: Double
    
    var status: BookingStatus
    var paymentMethod: PaymentMethod
    var paymentStatus: PaymentStatus
    var transactionId: String?
    
    var pickupLocation: Location?
    var dropoffLocation: Location?
    var deliveryMethod: DeliveryMethod
    var deliveryPartnerId: String?
    var trackingEnabled: Bool
    
    var notes: String?
    var specialInstructions: String?
    
    var createdAt: Date
    var updatedAt: Date
    var confirmedAt: Date?
    var startedAt: Date?
    var completedAt: Date?
    var cancelledAt: Date?
    var cancelReason: String?
    
    // Relationships (populated separately)
    var item: Item?
    var owner: User?
    var renter: User?
    var deliveryPartner: User?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case itemId = "item_id"
        case ownerId = "owner_id"
        case renterId = "renter_id"
        case startDate = "start_date"
        case endDate = "end_date"
        case rentalDays = "rental_days"
        case pricePerDay = "price_per_day"
        case totalPrice = "total_price"
        case deposit
        case platformFee = "platform_fee"
        case finalAmount = "final_amount"
        case status
        case paymentMethod = "payment_method"
        case paymentStatus = "payment_status"
        case transactionId = "transaction_id"
        case pickupLocation = "pickup_location"
        case dropoffLocation = "dropoff_location"
        case deliveryMethod = "delivery_method"
        case deliveryPartnerId = "delivery_partner_id"
        case trackingEnabled = "tracking_enabled"
        case notes
        case specialInstructions = "special_instructions"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case confirmedAt = "confirmed_at"
        case startedAt = "started_at"
        case completedAt = "completed_at"
        case cancelledAt = "cancelled_at"
        case cancelReason = "cancel_reason"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        itemId: String,
        ownerId: String,
        renterId: String,
        startDate: Date,
        endDate: Date,
        rentalDays: Int,
        pricePerDay: Double,
        totalPrice: Double,
        deposit: Double = 0,
        platformFee: Double = 0,
        finalAmount: Double,
        status: BookingStatus = .pending,
        paymentMethod: PaymentMethod,
        paymentStatus: PaymentStatus = .pending,
        transactionId: String? = nil,
        pickupLocation: Location? = nil,
        dropoffLocation: Location? = nil,
        deliveryMethod: DeliveryMethod = .pickup,
        deliveryPartnerId: String? = nil,
        trackingEnabled: Bool = false,
        notes: String? = nil,
        specialInstructions: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        confirmedAt: Date? = nil,
        startedAt: Date? = nil,
        completedAt: Date? = nil,
        cancelledAt: Date? = nil,
        cancelReason: String? = nil,
        item: Item? = nil,
        owner: User? = nil,
        renter: User? = nil,
        deliveryPartner: User? = nil
    ) {
        self.id = id
        self.itemId = itemId
        self.ownerId = ownerId
        self.renterId = renterId
        self.startDate = startDate
        self.endDate = endDate
        self.rentalDays = rentalDays
        self.pricePerDay = pricePerDay
        self.totalPrice = totalPrice
        self.deposit = deposit
        self.platformFee = platformFee
        self.finalAmount = finalAmount
        self.status = status
        self.paymentMethod = paymentMethod
        self.paymentStatus = paymentStatus
        self.transactionId = transactionId
        self.pickupLocation = pickupLocation
        self.dropoffLocation = dropoffLocation
        self.deliveryMethod = deliveryMethod
        self.deliveryPartnerId = deliveryPartnerId
        self.trackingEnabled = trackingEnabled
        self.notes = notes
        self.specialInstructions = specialInstructions
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.confirmedAt = confirmedAt
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.cancelledAt = cancelledAt
        self.cancelReason = cancelReason
        self.item = item
        self.owner = owner
        self.renter = renter
        self.deliveryPartner = deliveryPartner
    }
    
    // MARK: - Computed Properties
    
    /// Duration string (e.g., "3 days")
    var durationString: String {
        startDate.rentalDuration(to: endDate)
    }
    
    /// Date range string (e.g., "Jan 15 - Jan 18, 2024")
    var dateRangeString: String {
        startDate.bookingDateRange(to: endDate)
    }
    
    /// Is booking active
    var isActive: Bool {
        status == .active || status == .inUse
    }
    
    /// Is booking completed
    var isCompleted: Bool {
        status == .completed
    }
    
    /// Is booking cancelled
    var isCancelled: Bool {
        status == .cancelled
    }
    
    /// Is booking pending
    var isPending: Bool {
        status == .pending || status == .pendingPayment
    }
    
    /// Is booking overdue
    var isOverdue: Bool {
        if status != .active && status != .inUse {
            return false
        }
        return Date() > endDate
    }
    
    /// Overdue days
    var overdueDays: Int {
        guard isOverdue else { return 0 }
        return Date().daysBetween(endDate)
    }
    
    /// Days until start
    var daysUntilStart: Int {
        guard startDate > Date() else { return 0 }
        return Date().daysBetween(startDate)
    }
    
    /// Days remaining
    var daysRemaining: Int {
        guard endDate > Date() else { return 0 }
        return Date().daysBetween(endDate)
    }
    
    /// Total amount breakdown
    var breakdown: PriceBreakdown {
        PriceBreakdown(
            pricePerDay: pricePerDay,
            rentalDays: rentalDays,
            subtotal: totalPrice,
            deposit: deposit,
            platformFee: platformFee,
            total: finalAmount
        )
    }
    
    /// Can be cancelled
    var canBeCancelled: Bool {
        return isPending || (status == .confirmed && daysUntilStart > 1)
    }
    
    /// Can be started (picked up)
    var canBeStarted: Bool {
        return status == .confirmed && Date() >= startDate.startOfDay
    }
    
    /// Can be completed (returned)
    var canBeCompleted: Bool {
        return status == .active || status == .inUse
    }
    
    /// Can be reviewed
    var canBeReviewed: Bool {
        return status == .completed
    }
    
    /// Payment required
    var paymentRequired: Bool {
        return paymentStatus == .pending || paymentStatus == .failed
    }
    
    /// Refund amount (if cancelled early)
    var refundAmount: Double {
        guard isCancelled else { return 0 }
        
        // Calculate refund based on cancellation policy
        let daysBeforeStart = Date().daysBetween(startDate)
        
        if daysBeforeStart > 7 {
            // Full refund (minus platform fee)
            return finalAmount - platformFee
        } else if daysBeforeStart > 3 {
            // 50% refund
            return (finalAmount - platformFee) * 0.5
        } else {
            // No refund
            return 0
        }
    }
}

// MARK: - Booking Status

enum BookingStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case pendingPayment = "pending_payment"
    case confirmed = "confirmed"
    case active = "active"
    case inUse = "in_use"
    case completed = "completed"
    case cancelled = "cancelled"
    case disputed = "disputed"
    case overdue = "overdue"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .pendingPayment:
            return "Pending Payment"
        case .confirmed:
            return "Confirmed"
        case .active:
            return "Active"
        case .inUse:
            return "In Use"
        case .completed:
            return "Completed"
        case .cancelled:
            return "Cancelled"
        case .disputed:
            return "Disputed"
        case .overdue:
            return "Overdue"
        }
    }
    
    var icon: String {
        switch self {
        case .pending:
            return "clock"
        case .pendingPayment:
            return "creditcard"
        case .confirmed:
            return "checkmark.circle"
        case .active:
            return "play.circle"
        case .inUse:
            return "arrow.right.circle"
        case .completed:
            return "checkmark.circle.fill"
        case .cancelled:
            return "xmark.circle"
        case .disputed:
            return "exclamationmark.triangle"
        case .overdue:
            return "exclamationmark.circle"
        }
    }
}

// MARK: - Payment Method

enum PaymentMethod: String, Codable, CaseIterable {
    case upi = "upi"
    case cod = "cod"
    case wallet = "wallet"
    case card = "card"
    
    var displayName: String {
        switch self {
        case .upi:
            return "UPI"
        case .cod:
            return "Cash on Delivery"
        case .wallet:
            return "Wallet"
        case .card:
            return "Card"
        }
    }
    
    var icon: String {
        switch self {
        case .upi:
            return "qrcode"
        case .cod:
            return "banknote"
        case .wallet:
            return "creditcard"
        case .card:
            return "creditcard.fill"
        }
    }
}

// MARK: - Payment Status

enum PaymentStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case processing = "processing"
    case success = "success"
    case failed = "failed"
    case refunded = "refunded"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .processing:
            return "Processing"
        case .success:
            return "Success"
        case .failed:
            return "Failed"
        case .refunded:
            return "Refunded"
        case .cancelled:
            return "Cancelled"
        }
    }
}

// MARK: - Delivery Method

enum DeliveryMethod: String, Codable, CaseIterable {
    case pickup = "pickup"
    case delivery = "delivery"
    case meetup = "meetup"
    
    var displayName: String {
        switch self {
        case .pickup:
            return "Pickup"
        case .delivery:
            return "Delivery"
        case .meetup:
            return "Meet Up"
        }
    }
    
    var icon: String {
        switch self {
        case .pickup:
            return "location.circle"
        case .delivery:
            return "shippingbox"
        case .meetup:
            return "figure.2"
        }
    }
    
    var description: String {
        switch self {
        case .pickup:
            return "Pick up from owner's location"
        case .delivery:
            return "Delivered to your location"
        case .meetup:
            return "Meet at a convenient location"
        }
    }
}

// MARK: - Price Breakdown

struct PriceBreakdown: Codable, Equatable {
    let pricePerDay: Double
    let rentalDays: Int
    let subtotal: Double
    let deposit: Double
    let platformFee: Double
    let total: Double
    
    var discountAmount: Double?
    var deliveryFee: Double?
    
    var items: [(String, Double)] {
        var breakdown: [(String, Double)] = []
        
        breakdown.append(("₹\(Int(pricePerDay))/day × \(rentalDays) days", subtotal))
        
        if let deliveryFee = deliveryFee, deliveryFee > 0 {
            breakdown.append(("Delivery fee", deliveryFee))
        }
        
        if let discount = discountAmount, discount > 0 {
            breakdown.append(("Discount", -discount))
        }
        
        breakdown.append(("Platform fee", platformFee))
        breakdown.append(("Security deposit", deposit))
        
        return breakdown
    }
    
    static func calculate(
        pricePerDay: Double,
        rentalDays: Int,
        deposit: Double = 0,
        deliveryFee: Double = 0,
        discountPercent: Double = 0
    ) -> PriceBreakdown {
        let subtotal = pricePerDay * Double(rentalDays)
        let platformFeePercent = 0.05 // 5% platform fee
        let platformFee = subtotal * platformFeePercent
        
        var total = subtotal + platformFee + deliveryFee
        
        var discountAmount: Double? = nil
        if discountPercent > 0 {
            discountAmount = subtotal * (discountPercent / 100)
            total -= discountAmount!
        }
        
        total += deposit
        
        return PriceBreakdown(
            pricePerDay: pricePerDay,
            rentalDays: rentalDays,
            subtotal: subtotal,
            deposit: deposit,
            platformFee: platformFee,
            total: total,
            discountAmount: discountAmount,
            deliveryFee: deliveryFee > 0 ? deliveryFee : nil
        )
    }
}

// MARK: - Booking Extensions

extension Booking {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Booking? {
        guard let id = dictionary["id"] as? String,
              let itemId = dictionary["item_id"] as? String,
              let ownerId = dictionary["owner_id"] as? String,
              let renterId = dictionary["renter_id"] as? String,
              let startDateString = dictionary["start_date"] as? String,
              let endDateString = dictionary["end_date"] as? String,
              let rentalDays = dictionary["rental_days"] as? Int,
              let pricePerDay = dictionary["price_per_day"] as? Double,
              let totalPrice = dictionary["total_price"] as? Double,
              let finalAmount = dictionary["final_amount"] as? Double,
              let statusString = dictionary["status"] as? String,
              let paymentMethodString = dictionary["payment_method"] as? String,
              let paymentStatusString = dictionary["payment_status"] as? String else {
            return nil
        }
        
        guard let status = BookingStatus(rawValue: statusString),
              let paymentMethod = PaymentMethod(rawValue: paymentMethodString),
              let paymentStatus = PaymentStatus(rawValue: paymentStatusString) else {
            return nil
        }
        
        let startDate = Date.fromSupabase(startDateString) ?? Date()
        let endDate = Date.fromSupabase(endDateString) ?? Date()
        
        let deposit = dictionary["deposit"] as? Double ?? 0
        let platformFee = dictionary["platform_fee"] as? Double ?? 0
        
        let deliveryMethodString = dictionary["delivery_method"] as? String ?? "pickup"
        let deliveryMethod = DeliveryMethod(rawValue: deliveryMethodString) ?? .pickup
        
        return Booking(
            id: id,
            itemId: itemId,
            ownerId: ownerId,
            renterId: renterId,
            startDate: startDate,
            endDate: endDate,
            rentalDays: rentalDays,
            pricePerDay: pricePerDay,
            totalPrice: totalPrice,
            deposit: deposit,
            platformFee: platformFee,
            finalAmount: finalAmount,
            status: status,
            paymentMethod: paymentMethod,
            paymentStatus: paymentStatus,
            transactionId: dictionary["transaction_id"] as? String,
            pickupLocation: Location.from(dictionary: dictionary["pickup_location"] as? [String: Any]),
            dropoffLocation: Location.from(dictionary: dictionary["dropoff_location"] as? [String: Any]),
            deliveryMethod: deliveryMethod,
            deliveryPartnerId: dictionary["delivery_partner_id"] as? String,
            trackingEnabled: dictionary["tracking_enabled"] as? Bool ?? false,
            notes: dictionary["notes"] as? String,
            specialInstructions: dictionary["special_instructions"] as? String,
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date(),
            confirmedAt: Date.fromSupabase(dictionary["confirmed_at"] as? String ?? ""),
            startedAt: Date.fromSupabase(dictionary["started_at"] as? String ?? ""),
            completedAt: Date.fromSupabase(dictionary["completed_at"] as? String ?? ""),
            cancelledAt: Date.fromSupabase(dictionary["cancelled_at"] as? String ?? ""),
            cancelReason: dictionary["cancel_reason"] as? String
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "item_id": itemId,
            "owner_id": ownerId,
            "renter_id": renterId,
            "start_date": startDate.supabaseTimestamp,
            "end_date": endDate.supabaseTimestamp,
            "rental_days": rentalDays,
            "price_per_day": pricePerDay,
            "total_price": totalPrice,
            "deposit": deposit,
            "platform_fee": platformFee,
            "final_amount": finalAmount,
            "status": status.rawValue,
            "payment_method": paymentMethod.rawValue,
            "payment_status": paymentStatus.rawValue,
            "delivery_method": deliveryMethod.rawValue,
            "tracking_enabled": trackingEnabled,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let transactionId = transactionId {
            dict["transaction_id"] = transactionId
        }
        
        if let pickupLocation = pickupLocation {
            dict["pickup_location"] = pickupLocation.toDictionary()
        }
        
        if let dropoffLocation = dropoffLocation {
            dict["dropoff_location"] = dropoffLocation.toDictionary()
        }
        
        if let deliveryPartnerId = deliveryPartnerId {
            dict["delivery_partner_id"] = deliveryPartnerId
        }
        
        if let notes = notes {
            dict["notes"] = notes
        }
        
        if let specialInstructions = specialInstructions {
            dict["special_instructions"] = specialInstructions
        }
        
        if let confirmedAt = confirmedAt {
            dict["confirmed_at"] = confirmedAt.supabaseTimestamp
        }
        
        if let startedAt = startedAt {
            dict["started_at"] = startedAt.supabaseTimestamp
        }
        
        if let completedAt = completedAt {
            dict["completed_at"] = completedAt.supabaseTimestamp
        }
        
        if let cancelledAt = cancelledAt {
            dict["cancelled_at"] = cancelledAt.supabaseTimestamp
        }
        
        if let cancelReason = cancelReason {
            dict["cancel_reason"] = cancelReason
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension Booking {
    
    static var mock: Booking {
        Booking(
            id: "booking_1",
            itemId: "item_1",
            ownerId: "user_1",
            renterId: "user_2",
            startDate: Date().adding(days: 2),
            endDate: Date().adding(days: 5),
            rentalDays: 3,
            pricePerDay: 150,
            totalPrice: 450,
            deposit: 500,
            platformFee: 22.5,
            finalAmount: 972.5,
            status: .confirmed,
            paymentMethod: .upi,
            paymentStatus: .success,
            transactionId: "TXN123456",
            deliveryMethod: .pickup,
            trackingEnabled: true,
            notes: "Please handle with care"
        )
    }
    
    static var mockActive: Booking {
        var booking = mock
        booking.status = .active
        booking.startDate = Date().adding(days: -1)
        booking.startedAt = Date().adding(days: -1)
        return booking
    }
    
    static var mockCompleted: Booking {
        var booking = mock
        booking.status = .completed
        booking.startDate = Date().adding(days: -5)
        booking.endDate = Date().adding(days: -2)
        booking.completedAt = Date().adding(days: -2)
        return booking
    }
    
    static var mockOverdue: Booking {
        var booking = mock
        booking.status = .overdue
        booking.startDate = Date().adding(days: -7)
        booking.endDate = Date().adding(days: -1)
        return booking
    }
}

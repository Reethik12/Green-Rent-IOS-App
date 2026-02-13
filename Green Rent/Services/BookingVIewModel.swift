//
//  BookingViewModel.swift
//  GreenRent
//
//  ViewModel for booking management and rental transactions
//

import Foundation
import SwiftUI
import Combine

// MARK: - Booking View Model

@MainActor
class BookingViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var bookings: [Booking] = []
    @Published var activeBookings: [Booking] = []
    @Published var upcomingBookings: [Booking] = []
    @Published var pastBookings: [Booking] = []
    
    @Published var selectedBooking: Booking?
    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Booking creation
    @Published var selectedItem: Item?
    @Published var startDate = Date()
    @Published var endDate = Date().adding(days: 1)
    @Published var rentalDays = 1
    @Published var selectedPaymentMethod: PaymentMethod = .upi
    @Published var selectedDeliveryMethod: DeliveryMethod = .pickup
    @Published var specialInstructions = ""
    @Published var notes = ""
    
    // Pricing
    @Published var priceBreakdown: PriceBreakdown?
    
    // Payment
    @Published var showPaymentSheet = false
    @Published var showUPIMockSheet = false
    @Published var isProcessingPayment = false
    @Published var paymentSuccess = false
    @Published var selectedUPIApp: String?
    
    // Filters
    @Published var selectedFilter: BookingFilter = .all
    @Published var searchText = ""
    
    // MARK: - Private Properties
    
    private let bookingService = BookingService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Auto-calculate rental days when dates change
        $startDate
            .combineLatest($endDate)
            .map { start, end in
                max(1, start.daysBetween(end))
            }
            .assign(to: &$rentalDays)
        
        // Recalculate price when dates or item changes
        $rentalDays
            .combineLatest($selectedItem)
            .sink { [weak self] days, item in
                guard let self = self, let item = item else { return }
                self.calculatePricing(item: item, days: days)
            }
            .store(in: &cancellables)
        
        // Search debouncing
        $searchText
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterBookings()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    /// Load all bookings for current user
    func loadBookings(refresh: Bool = false) async {
        guard let userId = authService.currentUser?.id else {
            error = "Please sign in to view bookings"
            return
        }
        
        if !refresh && !bookings.isEmpty {
            return // Use cached data
        }
        
        isLoading = true
        error = nil
        
        do {
            let fetchedBookings = try await bookingService.fetchUserBookings(userId: userId)
            
            bookings = fetchedBookings
            categorizeBookings()
            filterBookings()
            
            isLoading = false
            print("✅ Loaded \(bookings.count) bookings")
            
        } catch {
            isLoading = false
            self.error = "Failed to load bookings: \(error.localizedDescription)"
            print("❌ Failed to load bookings: \(error)")
        }
    }
    
    /// Load bookings where user is the owner
    func loadOwnerBookings() async {
        guard let userId = authService.currentUser?.id else {
            error = "Please sign in to view bookings"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let fetchedBookings = try await bookingService.fetchOwnerBookings(ownerId: userId)
            
            bookings = fetchedBookings
            categorizeBookings()
            filterBookings()
            
            isLoading = false
            print("✅ Loaded \(bookings.count) owner bookings")
            
        } catch {
            isLoading = false
            self.error = "Failed to load bookings: \(error.localizedDescription)"
        }
    }
    
    /// Load specific booking by ID
    func loadBooking(bookingId: String) async {
        isLoading = true
        error = nil
        
        do {
            let booking = try await bookingService.fetchBooking(bookingId: bookingId)
            selectedBooking = booking
            isLoading = false
            
        } catch {
            isLoading = false
            self.error = "Failed to load booking details"
        }
    }
    
    // MARK: - Booking Creation
    
    /// Initialize booking for an item
    func initializeBooking(item: Item) {
        selectedItem = item
        startDate = Date().adding(days: 1)
        endDate = Date().adding(days: 2)
        rentalDays = 1
        notes = ""
        specialInstructions = ""
        selectedPaymentMethod = .upi
        selectedDeliveryMethod = item.isDeliveryAvailable ? .delivery : .pickup
        
        calculatePricing(item: item, days: rentalDays)
    }
    
    /// Calculate pricing breakdown
    private func calculatePricing(item: Item, days: Int) {
        priceBreakdown = PriceBreakdown.calculate(
            pricePerDay: item.pricePerDay,
            rentalDays: days,
            deposit: item.deposit,
            deliveryFee: selectedDeliveryMethod == .delivery ? (item.deliveryFee ?? 0) : 0
        )
    }
    
    /// Validate booking dates
    func validateBookingDates() -> Bool {
        guard startDate >= Date().startOfDay else {
            error = "Start date cannot be in the past"
            return false
        }
        
        guard endDate > startDate else {
            error = "End date must be after start date"
            return false
        }
        
        guard let item = selectedItem else {
            error = "No item selected"
            return false
        }
        
        guard rentalDays >= item.minRentalDays else {
            error = "Minimum rental period is \(item.minRentalDays) day(s)"
            return false
        }
        
        guard rentalDays <= item.maxRentalDays else {
            error = "Maximum rental period is \(item.maxRentalDays) days"
            return false
        }
        
        return true
    }
    
    /// Create booking
    func createBooking() async {
        guard let item = selectedItem else {
            error = "No item selected"
            return
        }
        
        guard let userId = authService.currentUser?.id else {
            error = "Please sign in to book"
            return
        }
        
        guard validateBookingDates() else {
            return
        }
        
        guard let breakdown = priceBreakdown else {
            error = "Failed to calculate pricing"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let booking = Booking(
                itemId: item.id,
                ownerId: item.ownerId,
                renterId: userId,
                startDate: startDate,
                endDate: endDate,
                rentalDays: rentalDays,
                pricePerDay: item.pricePerDay,
                totalPrice: breakdown.subtotal,
                deposit: item.deposit,
                platformFee: breakdown.platformFee,
                finalAmount: breakdown.total,
                status: selectedPaymentMethod == .cod ? .confirmed : .pendingPayment,
                paymentMethod: selectedPaymentMethod,
                paymentStatus: selectedPaymentMethod == .cod ? .pending : .pending,
                pickupLocation: item.location,
                deliveryMethod: selectedDeliveryMethod,
                notes: notes.isEmpty ? nil : notes,
                specialInstructions: specialInstructions.isEmpty ? nil : specialInstructions
            )
            
            let createdBooking = try await bookingService.createBooking(booking)
            selectedBooking = createdBooking
            
            isLoading = false
            
            // Handle payment based on method
            if selectedPaymentMethod == .cod {
                successMessage = "Booking confirmed! Pay on delivery."
                await loadBookings(refresh: true)
            } else {
                // Show payment sheet
                showPaymentSheet = true
            }
            
            print("✅ Booking created: \(createdBooking.id)")
            
        } catch {
            isLoading = false
            self.error = "Failed to create booking: \(error.localizedDescription)"
            print("❌ Booking creation failed: \(error)")
        }
    }
    
    // MARK: - Payment
    
    /// Process UPI payment
    func processUPIPayment(upiApp: String) async {
        guard let booking = selectedBooking else {
            error = "No booking selected"
            return
        }
        
        isProcessingPayment = true
        error = nil
        
        // Mock UPI payment flow
        if Constants.Demo.enabled || Constants.Demo.mockPaymentDelay > 0 {
            await Task.sleep(UInt64(Constants.Demo.mockPaymentDelay * 1_000_000_000))
            
            // Simulate 90% success rate
            let success = Double.random(in: 0...1) > 0.1
            
            if success {
                await completePayment(booking: booking, transactionId: "UPI_\(UUID().uuidString.prefix(8))")
            } else {
                isProcessingPayment = false
                error = "UPI payment failed. Please try again."
            }
        } else {
            // Real UPI integration would go here
            isProcessingPayment = false
            error = "UPI payment not configured"
        }
    }
    
    /// Process wallet payment
    func processWalletPayment() async {
        guard let booking = selectedBooking else {
            error = "No booking selected"
            return
        }
        
        guard let user = authService.currentUser else {
            error = "User not found"
            return
        }
        
        guard user.walletBalance >= booking.finalAmount else {
            error = "Insufficient wallet balance"
            return
        }
        
        isProcessingPayment = true
        error = nil
        
        await Task.sleep(1_000_000_000) // 1 second delay
        
        await completePayment(booking: booking, transactionId: "WALLET_\(UUID().uuidString.prefix(8))")
    }
    
    /// Complete payment
    private func completePayment(booking: Booking, transactionId: String) async {
        do {
            let updatedBooking = try await bookingService.updatePaymentStatus(
                bookingId: booking.id,
                status: .success,
                transactionId: transactionId
            )
            
            selectedBooking = updatedBooking
            isProcessingPayment = false
            paymentSuccess = true
            showPaymentSheet = false
            showUPIMockSheet = false
            
            successMessage = "Payment successful! Booking confirmed."
            
            // Refresh bookings
            await loadBookings(refresh: true)
            
            // Send confirmation notification
            scheduleBookingNotification(booking: updatedBooking)
            
        } catch {
            isProcessingPayment = false
            self.error = "Payment processing failed"
        }
    }
    
    // MARK: - Booking Management
    
    /// Cancel booking
    func cancelBooking(booking: Booking, reason: String) async {
        guard booking.canBeCancelled else {
            error = "This booking cannot be cancelled"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await bookingService.cancelBooking(
                bookingId: booking.id,
                reason: reason
            )
            
            isLoading = false
            successMessage = "Booking cancelled successfully"
            
            // Refresh bookings
            await loadBookings(refresh: true)
            
            print("✅ Booking cancelled: \(booking.id)")
            
        } catch {
            isLoading = false
            self.error = "Failed to cancel booking"
        }
    }
    
    /// Start booking (mark as active)
    func startBooking(booking: Booking) async {
        guard booking.canBeStarted else {
            error = "This booking cannot be started yet"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await bookingService.updateBookingStatus(
                bookingId: booking.id,
                status: .active
            )
            
            isLoading = false
            successMessage = "Rental started successfully"
            
            await loadBookings(refresh: true)
            
        } catch {
            isLoading = false
            self.error = "Failed to start booking"
        }
    }
    
    /// Complete booking (mark as returned)
    func completeBooking(booking: Booking) async {
        guard booking.canBeCompleted else {
            error = "This booking cannot be completed yet"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await bookingService.updateBookingStatus(
                bookingId: booking.id,
                status: .completed
            )
            
            isLoading = false
            successMessage = "Booking completed successfully"
            
            await loadBookings(refresh: true)
            
            // Schedule review notification
            scheduleReviewNotification(booking: booking)
            
        } catch {
            isLoading = false
            self.error = "Failed to complete booking"
        }
    }
    
    /// Confirm COD payment received
    func confirmCODPayment(booking: Booking) async {
        isLoading = true
        error = nil
        
        do {
            try await bookingService.updatePaymentStatus(
                bookingId: booking.id,
                status: .success,
                transactionId: "COD_\(UUID().uuidString.prefix(8))"
            )
            
            isLoading = false
            successMessage = "Payment confirmed"
            
            await loadBookings(refresh: true)
            
        } catch {
            isLoading = false
            self.error = "Failed to confirm payment"
        }
    }
    
    // MARK: - Filtering & Sorting
    
    /// Categorize bookings
    private func categorizeBookings() {
        activeBookings = bookings.filter { $0.isActive }
        upcomingBookings = bookings.filter { $0.isPending || ($0.status == .confirmed && $0.startDate > Date()) }
        pastBookings = bookings.filter { $0.isCompleted || $0.isCancelled }
    }
    
    /// Filter bookings based on selected filter
    private func filterBookings() {
        // Filter would be applied here
        // For now, using categorized lists
    }
    
    /// Get filtered bookings
    var filteredBookings: [Booking] {
        var filtered: [Booking]
        
        switch selectedFilter {
        case .all:
            filtered = bookings
        case .active:
            filtered = activeBookings
        case .upcoming:
            filtered = upcomingBookings
        case .completed:
            filtered = pastBookings.filter { $0.isCompleted }
        case .cancelled:
            filtered = pastBookings.filter { $0.isCancelled }
        }
        
        // Apply search
        if !searchText.isEmpty {
            filtered = filtered.filter { booking in
                booking.item?.title.lowercased().contains(searchText.lowercased()) ?? false
            }
        }
        
        return filtered
    }
    
    // MARK: - Notifications
    
    /// Schedule booking confirmation notification
    private func scheduleBookingNotification(booking: Booking) {
        guard let itemTitle = booking.item?.title else { return }
        
        AppDelegate.scheduleLocalNotification(
            title: "Booking Confirmed!",
            body: "Your booking for \(itemTitle) has been confirmed.",
            type: Constants.PushNotifications.bookingUpdate,
            data: ["booking_id": booking.id],
            delay: 1.0
        )
    }
    
    /// Schedule review notification
    private func scheduleReviewNotification(booking: Booking) {
        guard let itemTitle = booking.item?.title else { return }
        
        AppDelegate.scheduleLocalNotification(
            title: "How was your rental?",
            body: "Please rate your experience with \(itemTitle)",
            type: Constants.PushNotifications.reviewRequest,
            data: ["booking_id": booking.id],
            delay: 3600 // 1 hour after completion
        )
    }
    
    // MARK: - Computed Properties
    
    /// Total amount spent by user
    var totalSpent: Double {
        bookings.filter { $0.isCompleted }.reduce(0) { $0 + $1.finalAmount }
    }
    
    /// Total amount earned by user (as owner)
    var totalEarned: Double {
        // This would be calculated separately for owner bookings
        0
    }
    
    /// Booking statistics
    var statistics: BookingStatistics {
        BookingStatistics(
            totalBookings: bookings.count,
            activeBookings: activeBookings.count,
            completedBookings: pastBookings.filter { $0.isCompleted }.count,
            cancelledBookings: pastBookings.filter { $0.isCancelled }.count,
            totalSpent: totalSpent
        )
    }
}

// MARK: - Booking Filter

enum BookingFilter: String, CaseIterable {
    case all = "All"
    case active = "Active"
    case upcoming = "Upcoming"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var icon: String {
        switch self {
        case .all:
            return "list.bullet"
        case .active:
            return "play.circle"
        case .upcoming:
            return "calendar"
        case .completed:
            return "checkmark.circle"
        case .cancelled:
            return "xmark.circle"
        }
    }
}

// MARK: - Booking Statistics

struct BookingStatistics {
    let totalBookings: Int
    let activeBookings: Int
    let completedBookings: Int
    let cancelledBookings: Int
    let totalSpent: Double
    
    var formattedTotalSpent: String {
        "₹\(Int(totalSpent))"
    }
}

// MARK: - Preview Helper

#if DEBUG
extension BookingViewModel {
    static var preview: BookingViewModel {
        let vm = BookingViewModel()
        vm.bookings = MockData.bookings
        vm.activeBookings = MockData.activeBookings
        vm.selectedBooking = MockData.bookingActive
        return vm
    }
}
#endif

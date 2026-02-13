//
//  ProfileViewModel.swift
//  GreenRent
//
//  ViewModel for user profiles, stats and reviews
//

import Foundation
import SwiftUI
import Combine

// MARK: - Profile View Model

@MainActor
class ProfileViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var user: User?
    @Published var isCurrentUserProfile = true
    
    @Published var isLoading = false
    @Published var isRefreshing = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Content
    @Published var listedItems: [Item] = []
    @Published var activeRentals: [Booking] = []
    @Published var pastRentals: [Booking] = []
    
    // Ratings
    @Published var ratingsReceived: [Rating] = []
    @Published var ratingsGiven: [Rating] = []
    @Published var ratingSummary: RatingSummary = RatingSummary(
        averageRating: 0,
        totalRatings: 0,
        fiveStars: 0,
        fourStars: 0,
        threeStars: 0,
        twoStars: 0,
        oneStar: 0
    )
    @Published var selectedRatingFilter: RatingFilter = .all
    
    // UI State
    @Published var selectedProfileTab: ProfileTab = .listings
    @Published var showEditProfileSheet = false
    @Published var showVerificationSheet = false
    @Published var showReportSheet = false
    @Published var reportReason = ""
    @Published var reportDescription = ""
    
    // Editable profile fields (for edit sheet)
    @Published var editableName: String = ""
    @Published var editableBio: String = ""
    @Published var editablePhone: String = ""
    @Published var editableWebsite: String = ""
    @Published var editableAddress: String = ""
    @Published var editableLocation: Location?
    
    // Avatar / documents
    @Published var isUploadingAvatar = false
    @Published var isUploadingDocuments = false
    
    // MARK: - Private Properties
    
    private let authService = AuthService.shared
    private let bookingService = BookingService.shared
    private let ratingService = RatingService.shared
    private let itemService = ItemService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Keep isCurrentUserProfile flag in sync when user changes
        $user
            .map { [weak self] user in
                guard
                    let self,
                    let profileUser = user,
                    let current = self.authService.currentUser
                else { return true }
                return profileUser.id == current.id
            }
            .assign(to: &$isCurrentUserProfile)
    }
    
    // MARK: - Load Profile
    
    /// Load profile for given userId, or current user if nil
    func loadProfile(userId: String? = nil, refresh: Bool = false) async {
        if !refresh, let user = user {
            // Already loaded
            await loadRelatedData(for: user)
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let profileUser: User
            
            if let userId {
                profileUser = try await authService.fetchUserProfile(userId: userId)
            } else if let current = authService.currentUser {
                // Load current user from backend to get fresh data
                profileUser = try await authService.fetchUserProfile(userId: current.id)
            } else {
                isLoading = false
                error = "Please sign in to view profile"
                return
            }
            
            user = profileUser
            isLoading = false
            
            await loadRelatedData(for: profileUser)
            
            print("✅ Loaded profile for user: \(profileUser.id)")
        } catch {
            isLoading = false
            self.error = "Failed to load profile: \(error.localizedDescription)"
            print("❌ Failed to load profile: \(error)")
        }
    }
    
    /// Refresh via pull-to-refresh
    func refresh() async {
        isRefreshing = true
        await loadProfile(userId: user?.id, refresh: true)
        isRefreshing = false
    }
    
    // MARK: - Related Data
    
    private func loadRelatedData(for user: User) async {
        async let listingsTask = loadListedItems(for: user)
        async let bookingsTask = loadBookings(for: user)
        async let ratingsTask = loadRatings(for: user)
        
        _ = await (listingsTask, bookingsTask, ratingsTask)
    }
    
    /// Load items listed by user
    private func loadListedItems(for user: User) async {
        do {
            let items = try await itemService.fetchItems(forOwnerId: user.id)
            listedItems = items
        } catch {
            print("⚠️ Failed to load listed items: \(error)")
        }
    }
    
    /// Load bookings where this user is renter and/or owner
    private func loadBookings(for user: User) async {
        do {
            async let renterBookings = bookingService.fetchUserBookings(userId: user.id)
            async let ownerBookings = bookingService.fetchOwnerBookings(ownerId: user.id)
            
            let (asRenter, asOwner) = try await (renterBookings, ownerBookings)
            let all = asRenter + asOwner
            
            activeRentals = all.filter { $0.isActive || $0.isPending || $0.status == .confirmed }
            pastRentals = all.filter { $0.isCompleted || $0.isCancelled }
        } catch {
            print("⚠️ Failed to load bookings for profile: \(error)")
        }
    }
    
    /// Load ratings received and given by this user
    private func loadRatings(for user: User) async {
        do {
            async let received = ratingService.fetchRatingsReceived(userId: user.id)
            async let given = ratingService.fetchRatingsGiven(userId: user.id)
            
            let (receivedResult, givenResult) = try await (received, given)
            
            ratingsReceived = receivedResult
            ratingsGiven = givenResult
            ratingSummary = RatingSummary.calculate(from: ratingsReceived)
        } catch {
            print("⚠️ Failed to load ratings: \(error)")
        }
    }
    
    // MARK: - Profile Editing
    
    /// Prepare editable fields from current user
    func startEditingProfile() {
        guard let user else { return }
        editableName = user.name
        editableBio = user.bio ?? ""
        editablePhone = user.phone ?? ""
        editableWebsite = user.website ?? ""
        editableAddress = user.address ?? ""
        editableLocation = user.location
        showEditProfileSheet = true
    }
    
    /// Save profile changes
    func saveProfileChanges() async {
        guard var current = user else { return }
        
        // Simple validation
        guard !editableName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            error = "Name cannot be empty"
            return
        }
        
        if !editablePhone.isEmpty,
           let phoneError = ValidationHelper.phoneError(for: editablePhone) {
            error = phoneError
            return
        }
        
        isLoading = true
        error = nil
        
        current.name = editableName.trimmingCharacters(in: .whitespacesAndNewlines)
        current.bio = editableBio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : editableBio
        current.phone = editablePhone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : editablePhone
        current.website = editableWebsite.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : editableWebsite
        current.address = editableAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : editableAddress
        current.location = editableLocation
        
        do {
            try await authService.updateUserProfile(user: current)
            
            // Refresh from backend to ensure we have consistent data
            let refreshed = try await authService.fetchUserProfile(userId: current.id)
            user = refreshed
            isLoading = false
            showEditProfileSheet = false
            successMessage = "Profile updated successfully!"
            
            print("✅ Profile updated for user: \(current.id)")
        } catch {
            isLoading = false
            self.error = "Failed to update profile: \(error.localizedDescription)"
            print("❌ Failed to update profile: \(error)")
        }
    }
    
    // MARK: - Avatar & Documents
    
    /// Update avatar URL after upload
    func updateAvatar(url: String) async {
        guard var current = user else { return }
        
        isUploadingAvatar = true
        error = nil
        
        current.avatarUrl = url
        
        do {
            try await authService.updateUserProfile(user: current)
            let refreshed = try await authService.fetchUserProfile(userId: current.id)
            user = refreshed
            isUploadingAvatar = false
            successMessage = "Profile photo updated!"
        } catch {
            isUploadingAvatar = false
            self.error = "Failed to update avatar"
        }
    }
    
    /// Attach verification documents URLs
    func submitVerification(documents: [String]) async {
        guard var current = user else { return }
        
        isUploadingDocuments = true
        error = nil
        
        current.verificationDocuments = documents
        current.verificationStatus = .pending
        
        do {
            try await authService.updateUserProfile(user: current)
            let refreshed = try await authService.fetchUserProfile(userId: current.id)
            user = refreshed
            isUploadingDocuments = false
            showVerificationSheet = false
            successMessage = "Verification submitted. We'll review it soon."
        } catch {
            isUploadingDocuments = false
            self.error = "Failed to submit verification"
        }
    }
    
    // MARK: - Reporting User
    
    func submitUserReport() async {
        guard
            let reportedUser = user,
            let reporterId = authService.currentUser?.id
        else {
            error = "You must be signed in to report a user"
            return
        }
        
        let trimmedReason = reportReason.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = reportDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedReason.isEmpty else {
            error = "Please provide a reason"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await AdminService.shared.createUserReport(
                reportedUserId: reportedUser.id,
                reporterId: reporterId,
                reason: trimmedReason,
                description: trimmedDescription
            )
            
            isLoading = false
            showReportSheet = false
            reportReason = ""
            reportDescription = ""
            successMessage = "Thanks for your report. Our team will review it."
            
            print("✅ User reported: \(reportedUser.id)")
        } catch {
            isLoading = false
            self.error = "Failed to submit report"
        }
    }
    
    // MARK: - Ratings
    
    /// Filtered ratings received
    var filteredRatingsReceived: [Rating] {
        ratingsReceived.filter { selectedRatingFilter.matches($0) }
    }
    
    /// Average rating text
    var averageRatingText: String {
        if ratingSummary.totalRatings == 0 {
            return "No ratings yet"
        }
        return "\(ratingSummary.formattedAverage) (\(ratingSummary.totalRatings))"
    }
    
    // MARK: - Computed Properties
    
    /// Number of active listings
    var activeListingCount: Int {
        listedItems.filter { $0.status == .published && $0.availability == .available }.count
    }
    
    /// Total completed rentals (as renter or owner)
    var totalCompletedRentals: Int {
        pastRentals.filter { $0.isCompleted }.count
    }
    
    /// Is this profile verified and trusted
    var isHighlyTrusted: Bool {
        guard let user else { return false }
        return user.trustLevel == .excellent || user.trustLevel == .good
    }
}

// MARK: - Profile Tabs

enum ProfileTab: String, CaseIterable {
    case listings = "Listings"
    case rentals = "Rentals"
    case reviews = "Reviews"
    case about = "About"
    
    var icon: String {
        switch self {
        case .listings:
            return "square.grid.2x2"
        case .rentals:
            return "clock.arrow.circlepath"
        case .reviews:
            return "star.bubble"
        case .about:
            return "person.text.rectangle"
        }
    }
}

// MARK: - RatingService API used by ProfileViewModel

class RatingService {
    static let shared = RatingService()
    private init() {}
    
    /// Ratings received by user (as owner / renter / item owner)
    func fetchRatingsReceived(userId: String) async throws -> [Rating] {
        // Real implementation: Supabase query for reviewee_id == userId
        // For now, using mock data
        return MockData.ratings.filter { $0.revieweeId == userId }
    }
    
    /// Ratings given by user
    func fetchRatingsGiven(userId: String) async throws -> [Rating] {
        // Real implementation: Supabase query for reviewer_id == userId
        return MockData.ratings.filter { $0.reviewerId == userId }
    }
}

// MARK: - ItemService profile helper

extension ItemService {
    
    /// Fetch items for a given owner
    func fetchItems(forOwnerId ownerId: String) async throws -> [Item] {
        // Real implementation: Supabase query on items table
        // For now, mock
        return MockData.items(ownedBy: ownerId)
    }
}

// MARK: - AdminService profile helper

extension AdminService {
    
    /// Create user report from profile screen
    func createUserReport(
        reportedUserId: String,
        reporterId: String,
        reason: String,
        description: String
    ) async throws {
        // Real implementation: insert into user_reports table
        // For now, just log
        print("📨 User report created for \(reportedUserId) by \(reporterId): \(reason)")
    }
}

// MARK: - Preview Helper

#if DEBUG
extension ProfileViewModel {
    static var preview: ProfileViewModel {
        let vm = ProfileViewModel()
        vm.user = MockData.currentUser
        vm.listedItems = MockData.items(ownedBy: MockData.currentUser.id)
        vm.ratingsReceived = MockData.ratings
        vm.ratingSummary = RatingSummary.calculate(from: MockData.ratings)
        vm.activeRentals = MockData.activeBookings
        vm.pastRentals = MockData.bookings
        return vm
    }
}
#endif

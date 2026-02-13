//
//  ListingDetailViewModel.swift
//  GreenRent
//
//  ViewModel for listing detail screen (item info, owner, reviews, actions)
//

import Foundation
import SwiftUI
import Combine

// MARK: - Listing Detail View Model

@MainActor
class ListingDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var item: Item?
    @Published var owner: User?
    
    // Reviews
    @Published var ratings: [Rating] = []
    
    // Related content
    @Published var similarItems: [Item] = []
    
    // UI / State
    @Published var isLoading = false
    @Published var isRefreshing = false
    @Published var error: String?
    @Published var successMessage: String?
    
    @Published var selectedImageIndex = 0
    @Published var showFullDescription = false
    
    // Favourite
    @Published var isFavorite = false
    @Published var isUpdatingFavorite = false
    
    // Reporting
    @Published var showReportSheet = false
    @Published var reportReason: String = ""
    @Published var reportDescription: String = ""
    @Published var isReporting = false
    
    // Booking helpers (lightweight – main logic in BookingViewModel)
    @Published var selectedRentalDays: Int = 1
    @Published var priceBreakdown: PriceBreakdown?
    
    // Chat / Contact
    @Published var activeChat: Chat?
    @Published var isOpeningChat = false
    
    // MARK: - Private Properties
    
    private let itemService = ItemService.shared
    private let ratingService = RatingService.shared
    private let bookingService = BookingService.shared
    private let chatService = ChatService.shared
    private let authService = AuthService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init(item: Item? = nil) {
        self.item = item
        self.owner = item?.owner
        setupBindings()
        
        if let item = item {
            Task {
                await initialLoad(for: item)
            }
        }
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Recalculate pricing when item or rental days change
        $selectedRentalDays
            .combineLatest($item)
            .sink { [weak self] days, item in
                guard let self, let item else { return }
                self.calculatePricing(for: item, days: days)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Initial Load / Refresh
    
    private func initialLoad(for item: Item) async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.incrementViewCount() }
            group.addTask { await self.loadOwnerIfNeeded(for: item) }
            group.addTask { await self.loadRatings(for: item.id) }
            group.addTask { await self.loadSimilarItems(for: item) }
            group.addTask { await self.syncFavoriteState(for: item.id) }
        }
        
        calculatePricing(for: item, days: selectedRentalDays)
    }
    
    /// Full refresh for listing detail
    func refresh() async {
        guard let itemId = item?.id else { return }
        
        isRefreshing = true
        error = nil
        
        async let itemTask = reloadItem(id: itemId)
        async let ratingsTask = loadRatings(for: itemId)
        async let similarTask = item.map { loadSimilarItems(for: $0) }
        
        do {
            _ = try await (itemTask, ratingsTask, similarTask)
            isRefreshing = false
            print("✅ Listing detail refreshed")
        } catch {
            isRefreshing = false
            self.error = "Failed to refresh listing: \(error.localizedDescription)"
        }
    }
    
    /// Load listing from backend (when opened from deep link / ID)
    func loadListing(id: String) async {
        isLoading = true
        error = nil
        
        do {
            let loadedItem = try await itemService.fetchItem(id: id)
            self.item = loadedItem
            self.owner = loadedItem.owner
            
            isLoading = false
            
            await initialLoad(for: loadedItem)
            
            print("✅ Loaded listing: \(id)")
        } catch {
            isLoading = false
            self.error = "Failed to load listing"
            print("❌ Failed to load listing: \(error)")
        }
    }
    
    private func reloadItem(id: String) async throws {
        let loadedItem = try await itemService.fetchItem(id: id)
        self.item = loadedItem
        self.owner = loadedItem.owner
        await syncFavoriteState(for: id)
    }
    
    // MARK: - Owner / Ratings / Similar
    
    private func loadOwnerIfNeeded(for item: Item) async {
        guard owner == nil else { return }
        // Assume ItemService returns owner in item.owner; if not, we’d fetch here.
        owner = item.owner
    }
    
    private func loadRatings(for itemId: String) async {
        do {
            let result = try await ratingService.fetchRatings(forItemId: itemId)
            self.ratings = result
            print("✅ Loaded \(result.count) ratings for item \(itemId)")
        } catch {
            print("❌ Failed to load ratings: \(error)")
        }
    }
    
    private func loadSimilarItems(for item: Item) async {
        do {
            let result = try await itemService.fetchSimilarItems(
                itemId: item.id,
                categoryId: item.categoryId,
                location: item.location
            )
            self.similarItems = result.filter { $0.id != item.id }
        } catch {
            print("❌ Failed to load similar items: \(error)")
        }
    }
    
    // MARK: - Favorite
    
    private func syncFavoriteState(for itemId: String) async {
        guard let userId = authService.currentUser?.id else {
            isFavorite = false
            return
        }
        
        do {
            let fav = try await itemService.isItemFavorite(itemId: itemId, userId: userId)
            isFavorite = fav
        } catch {
            print("⚠️ Failed to sync favorite state: \(error)")
        }
    }
    
    func toggleFavorite() async {
        guard let item else { return }
        guard let userId = authService.currentUser?.id else {
            error = "Please sign in to save favourites"
            return
        }
        
        isUpdatingFavorite = true
        error = nil
        
        do {
            let newValue = try await itemService.toggleFavorite(
                itemId: item.id,
                userId: userId
            )
            isFavorite = newValue
            
            // Optimistically adjust favorite count
            if newValue {
                self.item?.favoriteCount += 1
            } else {
                self.item?.favoriteCount = max(0, self.item?.favoriteCount ?? 0 - 1)
            }
            
            isUpdatingFavorite = false
            print("✅ Favorite toggled: \(newValue)")
        } catch {
            isUpdatingFavorite = false
            self.error = "Failed to update favourite"
        }
    }
    
    // MARK: - Reporting
    
    func submitReport() async {
        guard let item = item else { return }
        
        let trimmedReason = reportReason.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = reportDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedReason.isEmpty else {
            error = "Please select a reason"
            return
        }
        
        isReporting = true
        error = nil
        
        do {
            try await itemService.reportItem(
                itemId: item.id,
                reason: trimmedReason,
                description: trimmedDescription.isEmpty ? nil : trimmedDescription
            )
            
            isReporting = false
            showReportSheet = false
            reportReason = ""
            reportDescription = ""
            successMessage = "Report submitted. Our team will review it soon."
            
            print("✅ Item reported: \(item.id)")
        } catch {
            isReporting = false
            self.error = "Failed to submit report"
        }
    }
    
    // MARK: - Booking Helpers
    
    private func calculatePricing(for item: Item, days: Int) {
        let deliveryFee = item.isDeliveryAvailable ? (item.deliveryFee ?? 0) : 0
        
        priceBreakdown = PriceBreakdown.calculate(
            pricePerDay: item.pricePerDay,
            rentalDays: days,
            deposit: item.deposit,
            deliveryFee: deliveryFee
        )
    }
    
    /// Quick helper for BookingViewModel.initializeBooking(item:)
    func suggestedStartDate() -> Date {
        Date().adding(days: 1)
    }
    
    func suggestedEndDate() -> Date {
        Date().adding(days: max(2, 1 + selectedRentalDays))
    }
    
    // MARK: - Chat / Contact Owner
    
    func contactOwner() async {
        guard let item = item else { return }
        guard let currentUser = authService.currentUser else {
            error = "Please sign in to contact the owner"
            return
        }
        
        guard currentUser.id != item.ownerId else {
            error = "You are the owner of this item"
            return
        }
        
        isOpeningChat = true
        error = nil
        
        do {
            let chat = try await chatService.getOrCreateChat(
                currentUserId: currentUser.id,
                otherUserId: item.ownerId,
                itemId: item.id
            )
            activeChat = chat
            isOpeningChat = false
            
            print("✅ Chat ready: \(chat.id)")
        } catch {
            isOpeningChat = false
            self.error = "Failed to open chat"
        }
    }
    
    // MARK: - View Count
    
    private func incrementViewCount() async {
        guard let item = item else { return }
        
        do {
            try await itemService.incrementViewCount(itemId: item.id)
            self.item?.viewCount += 1
        } catch {
            print("⚠️ Failed to increment view count: \(error)")
        }
    }
    
    // MARK: - Computed Properties
    
    /// Summary of ratings using RatingSummary helper
    var ratingSummary: RatingSummary {
        RatingSummary.calculate(from: ratings)
    }
    
    /// Top 3 helpful reviews
    var topReviews: [Rating] {
        ratings
            .sorted { lhs, rhs in
                if lhs.isHelpful == rhs.isHelpful {
                    return lhs.createdAt > rhs.createdAt
                }
                return lhs.isHelpful && !rhs.isHelpful
            }
            .prefix(3)
            .map { $0 }
    }
    
    /// Distance between current user and item location, formatted
    var distanceFromUser: String? {
        guard
            let userLocation = authService.currentUser?.location,
            let itemLocation = item?.location
        else {
            return nil
        }
        
        let km = userLocation.distance(to: itemLocation)
        return LocationManager.shared.formatDistance(km)
    }
    
    /// Whether current user is the owner
    var isOwnedByCurrentUser: Bool {
        guard let item, let currentUser = authService.currentUser else { return false }
        return item.ownerId == currentUser.id
    }
    
    /// Can the current user book this item?
    var canBook: Bool {
        guard let item else { return false }
        guard !isOwnedByCurrentUser else { return false }
        return item.status == .published && item.availability == .available
    }
    
    /// Can the current user message the owner?
    var canMessageOwner: Bool {
        guard let _ = item else { return false }
        guard let _ = authService.currentUser else { return false }
        return !isOwnedByCurrentUser
    }
    
    /// Whether listing has long description
    var hasLongDescription: Bool {
        guard let description = item?.description else { return false }
        return description.count > 200
    }
    
    /// Primary image URL / name
    var primaryImage: String? {
        item?.images.first
    }
    
    /// All image identifiers
    var allImages: [String] {
        item?.images ?? []
    }
    
    /// Tags for chips
    var tags: [String] {
        item?.tags ?? []
    }
    
    /// Owner display name
    var ownerName: String {
        owner?.name ?? "Owner"
    }
    
    /// Owner rating display (e.g., "4.8 (24)")
    var ownerRatingText: String {
        guard let owner = owner else { return "No ratings yet" }
        return owner.formattedRating
    }
    
    /// Formatted price per day
    var formattedPricePerDay: String {
        guard let item else { return "₹0/day" }
        return "₹\(Int(item.pricePerDay))/day"
    }
    
    /// Formatted deposit
    var formattedDeposit: String {
        guard let item else { return "No deposit" }
        return item.deposit > 0 ? "₹\(Int(item.deposit)) deposit" : "No deposit"
    }
}

// MARK: - Rating Service Protocol (subset)

protocol RatingServiceListingProtocol {
    func fetchRatings(forItemId itemId: String) async throws -> [Rating]
}

extension RatingService: RatingServiceListingProtocol { }

// MARK: - Item Service Listing API (subset)

extension ItemService {
    
    func fetchItem(id: String) async throws -> Item {
        // Real implementation should call Supabase / backend
        // Placeholder for now using MockData
        if let item = MockData.items.first(where: { $0.id == id }) {
            return item
        }
        throw NSError(domain: "ItemService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Item not found"])
    }
    
    func fetchSimilarItems(
        itemId: String,
        categoryId: String,
        location: Location?
    ) async throws -> [Item] {
        var base = MockData.items.filter { $0.categoryId == categoryId && $0.id != itemId }
        
        if let location {
            base.sort {
                $0.location.distance(to: location) < $1.location.distance(to: location)
            }
        }
        
        return base
    }
    
    func isItemFavorite(itemId: String, userId: String) async throws -> Bool {
        // Real implementation: query favourites table
        // Placeholder: mark PS5 as favourite for demo
        return itemId == MockData.ps5.id && userId == MockData.currentUser.id
    }
    
    func toggleFavorite(itemId: String, userId: String) async throws -> Bool {
        // Real implementation: upsert/delete favourite record
        // Placeholder: randomly succeed and flip
        return Bool.random()
    }
    
    func reportItem(itemId: String, reason: String, description: String?) async throws {
        // Real implementation: insert into item_reports
        print("📩 Report item: \(itemId), reason: \(reason), description: \(description ?? "-")")
    }
    
    func incrementViewCount(itemId: String) async throws {
        // Real implementation: RPC / update view_count
        print("👀 View count increment for item: \(itemId)")
    }
}

// MARK: - Chat Service Listing API (subset)

extension ChatService {
    func getOrCreateChat(
        currentUserId: String,
        otherUserId: String,
        itemId: String
    ) async throws -> Chat {
        // Real implementation: query / create chat row in Supabase
        // For now use mock chat
        if let chat = MockData.chats.first {
            return chat
        }
        throw NSError(domain: "ChatService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to open chat"])
    }
}

// MARK: - Preview Helper

#if DEBUG
extension ListingDetailViewModel {
    static var preview: ListingDetailViewModel {
        let vm = ListingDetailViewModel(item: MockData.ps5)
        vm.owner = MockData.user3
        vm.ratings = MockData.ratings
        vm.similarItems = MockData.items
        vm.isFavorite = true
        vm.selectedRentalDays = 3
        vm.priceBreakdown = PriceBreakdown.calculate(
            pricePerDay: MockData.ps5.pricePerDay,
            rentalDays: 3,
            deposit: MockData.ps5.deposit,
            deliveryFee: MockData.ps5.deliveryFee ?? 0
        )
        return vm
    }
}
#endif

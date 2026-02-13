//
//  HomeViewModel.swift
//  GreenRent
//
//  ViewModel for home feed, discovery, and dashboard
//

import Foundation
import SwiftUI
import Combine

// MARK: - Home View Model

@MainActor
class HomeViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var isLoading = false
    @Published var isRefreshing = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Sections
    @Published var featuredItems: [Item] = []
    @Published var recommendedItems: [Item] = []
    @Published var nearbyItems: [Item] = []
    @Published var latestItems: [Item] = []
    @Published var popularItems: [Item] = []
    
    // Categories & filters
    @Published var categories: [Category] = Category.predefined
    @Published var selectedCategory: Category?
    @Published var selectedSortOption: ItemSortOption = .relevance
    @Published var selectedHomeTab: HomeTab = .rent
    
    // Search
    @Published var searchText: String = ""
    @Published var isSearching = false
    @Published var searchResults: [Item] = []
    
    // Dashboard / Badges
    @Published var homeStats: HomeStatistics = .empty
    @Published var activeBookingsCount: Int = 0
    @Published var unreadMessagesCount: Int = 0
    @Published var walletBalance: Double = 0
    
    // UI State
    @Published var showFiltersSheet = false
    @Published var showLocationSheet = false
    @Published var selectedRadius: Double = 10
    @Published var currentLocation: Location?
    
    // MARK: - Private Properties
    
    private let itemService = ItemService.shared
    private let bookingService = BookingService.shared
    private let authService = AuthService.shared
    private let chatService = ChatService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
        setupInitialState()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Observe current user changes to refresh home data
        authService.$currentUser
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.currentLocation = user?.location ?? self?.currentLocation
                Task { await self?.refreshHome() }
            }
            .store(in: &cancellables)
        
        // Search debouncing
        $searchText
            .removeDuplicates()
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] query in
                Task { await self?.performSearch(query: query) }
            }
            .store(in: &cancellables)
        
        // Category / Sort changes
        Publishers.CombineLatest($selectedCategory, $selectedSortOption)
            .debounce(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .sink { [weak self] _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func setupInitialState() {
        if let userLocation = authService.currentUser?.location {
            currentLocation = userLocation
        } else {
            currentLocation = Location.default
        }
    }
    
    // MARK: - Data Loading
    
    /// Load complete home feed (initial load)
    func loadHome() async {
        // Avoid reloading if already loaded and not explicit refresh
        if !featuredItems.isEmpty || !latestItems.isEmpty { return }
        
        await refreshHome()
    }
    
    /// Refresh all home data
    func refreshHome() async {
        isRefreshing = true
        error = nil
        
        async let sections = loadHomeSections()
        async let stats = loadHomeStats()
        async let badges = loadBadges()
        
        do {
            _ = try await (sections, stats, badges)
            isRefreshing = false
            print("✅ Home data refreshed")
        } catch {
            isRefreshing = false
            self.error = "Failed to refresh home: \(error.localizedDescription)"
            print("❌ Failed to refresh home: \(error)")
        }
    }
    
    /// Load sections: featured, latest, nearby, recommended, popular
    private func loadHomeSections() async throws {
        isLoading = true
        
        do {
            async let featured = itemService.fetchFeaturedItems(limit: 10)
            async let latest = itemService.fetchLatestItems(limit: 20)
            async let popular = itemService.fetchPopularItems(limit: 15)
            async let recommended = loadRecommendedItems()
            async let nearby = loadNearbyItems()
            
            let (featuredResult,
                 latestResult,
                 popularResult,
                 recommendedResult,
                 nearbyResult) = try await (featured, latest, popular, recommended, nearby)
            
            featuredItems = featuredResult
            latestItems = latestResult
            popularItems = popularResult
            recommendedItems = recommendedResult
            nearbyItems = nearbyResult
            
            applyFilters()
            
            isLoading = false
        } catch {
            isLoading = false
            throw error
        }
    }
    
    /// Load recommended items based on user profile
    private func loadRecommendedItems() async throws -> [Item] {
        guard let userId = authService.currentUser?.id else {
            return []
        }
        return try await itemService.fetchRecommendedItems(for: userId, limit: 10)
    }
    
    /// Load nearby items based on current location
    private func loadNearbyItems() async throws -> [Item] {
        guard let location = currentLocation else {
            return []
        }
        return try await itemService.fetchNearbyItems(
            location: location,
            radius: selectedRadius,
            limit: 20
        )
    }
    
    /// Load statistics for home dashboard
    private func loadHomeStats() async throws {
        guard let user = authService.currentUser else {
            homeStats = .empty
            return
        }
        
        async let userBookings = bookingService.fetchUserBookings(userId: user.id)
        async let ownerBookings = bookingService.fetchOwnerBookings(ownerId: user.id)
        async let earnings = bookingService.fetchEarningsSummary(ownerId: user.id)
        
        do {
            let (userBookingsResult, ownerBookingsResult, earningsResult) = try await (
                userBookings, ownerBookings, earnings
            )
            
            let active = userBookingsResult.filter { $0.isActive }.count
            let upcoming = userBookingsResult.filter { $0.isPending || $0.status == .confirmed }.count
            let completed = userBookingsResult.filter { $0.isCompleted }.count
            
            let ownerActive = ownerBookingsResult.filter { $0.isActive }.count
            let ownerCompleted = ownerBookingsResult.filter { $0.isCompleted }.count
            
            homeStats = HomeStatistics(
                activeRentals: active,
                upcomingRentals: upcoming,
                completedRentals: completed,
                activeListings: earningsResult.activeListings,
                totalListings: earningsResult.totalListings,
                totalEarnings: earningsResult.totalEarnings,
                pendingPayouts: earningsResult.pendingPayouts,
                ownerActiveRentals: ownerActive,
                ownerCompletedRentals: ownerCompleted
            )
        } catch {
            throw error
        }
    }
    
    /// Load badges for bottom bar (unread messages, active bookings, wallet)
    private func loadBadges() async throws {
        guard let user = authService.currentUser else {
            activeBookingsCount = 0
            unreadMessagesCount = 0
            walletBalance = 0
            return
        }
        
        async let bookings = bookingService.fetchUserBookings(userId: user.id)
        async let unread = chatService.fetchUnreadMessagesCount(userId: user.id)
        
        do {
            let (bookingsResult, unreadResult) = try await (bookings, unread)
            
            activeBookingsCount = bookingsResult.filter { $0.isActive }.count
            unreadMessagesCount = unreadResult
            walletBalance = user.walletBalance
        } catch {
            throw error
        }
    }
    
    // MARK: - Search
    
    private func performSearch(query: String) async {
        error = nil
        
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            isSearching = false
            searchResults = []
            return
        }
        
        isSearching = true
        
        do {
            let results = try await itemService.searchItems(
                query: trimmed,
                categoryId: selectedCategory?.id,
                sort: selectedSortOption
            )
            searchResults = results
            isSearching = false
        } catch {
            isSearching = false
            self.error = "Failed to search items: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Filters & Sorting
    
    private func applyFilters() {
        // This method is mainly for in-memory adjustments of already loaded sections.
        // Server-side searching/sorting is handled in services.
        // For now, we mainly use it for local "recommended" / "latest" etc if needed.
    }
    
    func clearFilters() {
        selectedCategory = nil
        selectedSortOption = .relevance
        searchText = ""
        searchResults = []
        isSearching = false
    }
    
    // MARK: - Helpers
    
    /// Get items for a specific section, respecting filters/search
    func items(for section: HomeSection) -> [Item] {
        if isSearching {
            return searchResults
        }
        
        let base: [Item]
        
        switch section {
        case .recommended:
            base = recommendedItems
        case .featured:
            base = featuredItems
        case .nearby:
            base = nearbyItems
        case .latest:
            base = latestItems
        case .popular:
            base = popularItems
        }
        
        // Apply client-side category filter as a fallback
        let filtered = selectedCategory != nil
            ? base.filter { $0.categoryId == selectedCategory?.id }
            : base
        
        return sortItems(filtered, by: selectedSortOption)
    }
    
    private func sortItems(_ items: [Item], by option: ItemSortOption) -> [Item] {
        switch option {
        case .relevance:
            return items
        case .priceLowToHigh:
            return items.sorted { $0.pricePerDay < $1.pricePerDay }
        case .priceHighToLow:
            return items.sorted { $0.pricePerDay > $1.pricePerDay }
        case .rating:
            return items.sorted { $0.averageRating > $1.averageRating }
        case .newest:
            return items.sorted { ($0.publishedAt ?? $0.createdAt) > ($1.publishedAt ?? $1.createdAt) }
        case .distance:
            guard let location = currentLocation else { return items }
            return items.sorted {
                $0.location.distance(to: location) < $1.location.distance(to: location)
            }
        }
    }
    
    /// Section visibility helpers
    func hasItems(for section: HomeSection) -> Bool {
        !items(for: section).isEmpty
    }
    
    // MARK: - Computed Properties
    
    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        case 17..<22:
            return "Good evening"
        default:
            return "Welcome back"
        }
    }
    
    var userFirstName: String {
        authService.currentUser?.firstName ?? "Guest"
    }
    
    var greetingSubtitle: String {
        if homeStats.activeRentals > 0 {
            return "You have \(homeStats.activeRentals) active rental\(homeStats.activeRentals == 1 ? "" : "s")"
        } else if homeStats.activeListings > 0 {
            return "Your listings are live and visible to renters"
        } else {
            return "Start renting or list an item to earn"
        }
    }
    
    var formattedWalletBalance: String {
        "₹\(Int(walletBalance))"
    }
    
    var hasWalletBalance: Bool {
        walletBalance > 0
    }
    
    var hasActiveBookings: Bool {
        activeBookingsCount > 0
    }
    
    var hasUnreadMessages: Bool {
        unreadMessagesCount > 0
    }
}

// MARK: - Home Tab

enum HomeTab: String, CaseIterable {
    case rent = "Rent"
    case lend = "Lend"
    
    var icon: String {
        switch self {
        case .rent:
            return "house"
        case .lend:
            return "tray.and.arrow.up"
        }
    }
    
    var description: String {
        switch self {
        case .rent:
            return "Discover items to rent near you"
        case .lend:
            return "List your items and start earning"
        }
    }
}

// MARK: - Home Section

enum HomeSection: String, CaseIterable, Identifiable {
    case recommended
    case featured
    case nearby
    case latest
    case popular
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .recommended:
            return "Recommended for you"
        case .featured:
            return "Featured"
        case .nearby:
            return "Nearby rentals"
        case .latest:
            return "Just added"
        case .popular:
            return "Popular now"
        }
    }
    
    var subtitle: String? {
        switch self {
        case .recommended:
            return "Based on your recent activity and interests"
        case .featured:
            return "Handpicked high-quality rentals"
        case .nearby:
            return "Within your selected radius"
        case .latest:
            return "New listings added recently"
        case .popular:
            return "Trending rentals among users"
        }
    }
    
    var icon: String {
        switch self {
        case .recommended:
            return "sparkles"
        case .featured:
            return "star.circle"
        case .nearby:
            return "mappin.and.ellipse"
        case .latest:
            return "clock"
        case .popular:
            return "flame"
        }
    }
}

// MARK: - Sort Options

enum ItemSortOption: String, CaseIterable, Identifiable {
    case relevance = "Relevance"
    case priceLowToHigh = "Price: Low to High"
    case priceHighToLow = "Price: High to Low"
    case rating = "Top Rated"
    case newest = "Newest"
    case distance = "Closest"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .relevance:
            return "line.3.horizontal.decrease.circle"
        case .priceLowToHigh:
            return "arrow.down.circle"
        case .priceHighToLow:
            return "arrow.up.circle"
        case .rating:
            return "star.fill"
        case .newest:
            return "clock.badge.checkmark"
        case .distance:
            return "location.circle"
        }
    }
}

// MARK: - Home Statistics

struct HomeStatistics {
    let activeRentals: Int
    let upcomingRentals: Int
    let completedRentals: Int
    
    let activeListings: Int
    let totalListings: Int
    
    let totalEarnings: Double
    let pendingPayouts: Double
    
    let ownerActiveRentals: Int
    let ownerCompletedRentals: Int
    
    static let empty = HomeStatistics(
        activeRentals: 0,
        upcomingRentals: 0,
        completedRentals: 0,
        activeListings: 0,
        totalListings: 0,
        totalEarnings: 0,
        pendingPayouts: 0,
        ownerActiveRentals: 0,
        ownerCompletedRentals: 0
    )
    
    var formattedTotalEarnings: String {
        "₹\(Int(totalEarnings))"
    }
    
    var formattedPendingPayouts: String {
        "₹\(Int(pendingPayouts))"
    }
}

// MARK: - Booking Earnings Summary (Service DTO)

struct EarningsSummary {
    let totalEarnings: Double
    let pendingPayouts: Double
    let activeListings: Int
    let totalListings: Int
}

// MARK: - Booking Service Protocol (subset used here)

protocol BookingServiceHomeProtocol {
    func fetchUserBookings(userId: String) async throws -> [Booking]
    func fetchOwnerBookings(ownerId: String) async throws -> [Booking]
    func fetchEarningsSummary(ownerId: String) async throws -> EarningsSummary
}

// Extend existing BookingService to conform for home usage
extension BookingService: BookingServiceHomeProtocol { }

// MARK: - Chat Service Protocol (subset used here)

protocol ChatServiceHomeProtocol {
    func fetchUnreadMessagesCount(userId: String) async throws -> Int
}

// Extend existing ChatService to conform for home usage
extension ChatService: ChatServiceHomeProtocol { }

// MARK: - Item Service Home API

extension ItemService {
    
    func fetchFeaturedItems(limit: Int) async throws -> [Item] {
        // Implement real backend call. For now, placeholder.
        return Array(MockData.items.prefix(limit))
    }
    
    func fetchLatestItems(limit: Int) async throws -> [Item] {
        // Sort by published date desc
        let sorted = MockData.items.sorted {
            ($0.publishedAt ?? $0.createdAt) > ($1.publishedAt ?? $1.createdAt)
        }
        return Array(sorted.prefix(limit))
    }
    
    func fetchPopularItems(limit: Int) async throws -> [Item] {
        let sorted = MockData.items.sorted { $0.bookingCount > $1.bookingCount }
        return Array(sorted.prefix(limit))
    }
    
    func fetchRecommendedItems(for userId: String, limit: Int) async throws -> [Item] {
        // Simple placeholder: mix featured + popular
        let combined = Array((try await fetchFeaturedItems(limit: limit)) +
                             (try await fetchPopularItems(limit: limit)))
        return Array(Set(combined)).prefix(limit).map { $0 }
    }
    
    func fetchNearbyItems(location: Location, radius: Double, limit: Int) async throws -> [Item] {
        let nearby = MockData.nearbyItems(to: location, radius: radius)
        return Array(nearby.prefix(limit))
    }
    
    func searchItems(
        query: String,
        categoryId: String?,
        sort: ItemSortOption
    ) async throws -> [Item] {
        var results = MockData.searchItems(query: query)
        
        if let categoryId = categoryId {
            results = results.filter { $0.categoryId == categoryId }
        }
        
        let vm = HomeViewModel()
        return vm.sortItems(results, by: sort)
    }
}

// MARK: - Preview Helper

#if DEBUG
extension HomeViewModel {
    static var preview: HomeViewModel {
        let vm = HomeViewModel()
        vm.featuredItems = MockData.items
        vm.latestItems = MockData.items
        vm.popularItems = MockData.items
        vm.nearbyItems = MockData.items
        vm.recommendedItems = MockData.items
        
        vm.homeStats = HomeStatistics(
            activeRentals: 1,
            upcomingRentals: 2,
            completedRentals: 5,
            activeListings: 3,
            totalListings: 6,
            totalEarnings: 12500,
            pendingPayouts: 1500,
            ownerActiveRentals: 1,
            ownerCompletedRentals: 4
        )
        
        vm.activeBookingsCount = 1
        vm.unreadMessagesCount = 3
        vm.walletBalance = 2500
        vm.currentLocation = Location.tNagar
        
        return vm
    }
}
#endif

//
//  AdminViewModel.swift
//  GreenRent
//
//  ViewModel for admin panel functionality
//

import Foundation
import SwiftUI
import Combine

// MARK: - Admin View Model

@MainActor
class AdminViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Dashboard Data
    @Published var dashboardStats: DashboardStatistics?
    
    // Users
    @Published var allUsers: [User] = []
    @Published var selectedUser: User?
    @Published var userSearchText = ""
    @Published var userFilter: UserFilter = .all
    
    // Items
    @Published var pendingItems: [Item] = []
    @Published var reportedItems: [Item] = []
    @Published var selectedItem: Item?
    @Published var itemSearchText = ""
    @Published var itemFilter: ItemFilter = .pending
    
    // Bookings
    @Published var allBookings: [Booking] = []
    @Published var disputedBookings: [Booking] = []
    @Published var selectedBooking: Booking?
    
    // Reports
    @Published var itemReports: [ItemReport] = []
    @Published var userReports: [UserReport] = []
    @Published var selectedItemReport: ItemReport?
    @Published var selectedUserReport: UserReport?
    @Published var reportFilter: ReportFilter = .pending
    
    // Actions
    @Published var showUserActionSheet = false
    @Published var showItemActionSheet = false
    @Published var showReportActionSheet = false
    @Published var actionReason = ""
    @Published var showReasonDialog = false
    
    // Charts & Analytics
    @Published var revenueData: [RevenueData] = []
    @Published var userGrowthData: [GrowthData] = []
    @Published var categoryData: [CategoryData] = []
    
    // MARK: - Private Properties
    
    private let adminService = AdminService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // User search debouncing
        $userSearchText
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterUsers()
            }
            .store(in: &cancellables)
        
        // Item search debouncing
        $itemSearchText
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterItems()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    /// Load complete admin dashboard
    func loadDashboard() async {
        isLoading = true
        error = nil
        
        async let stats = loadStatistics()
        async let users = loadUsers()
        async let items = loadPendingItems()
        async let reports = loadReports()
        async let bookings = loadBookings()
        
        do {
            _ = try await (stats, users, items, reports, bookings)
            isLoading = false
            print("✅ Admin dashboard loaded")
        } catch {
            isLoading = false
            self.error = "Failed to load dashboard: \(error.localizedDescription)"
        }
    }
    
    /// Load dashboard statistics
    func loadStatistics() async throws {
        do {
            let stats = try await adminService.fetchDashboardStatistics()
            dashboardStats = stats
            print("✅ Dashboard statistics loaded")
        } catch {
            print("❌ Failed to load statistics: \(error)")
            throw error
        }
    }
    
    // MARK: - User Management
    
    /// Load all users
    func loadUsers() async throws {
        do {
            let users = try await adminService.fetchAllUsers()
            allUsers = users
            filterUsers()
            print("✅ Loaded \(users.count) users")
        } catch {
            print("❌ Failed to load users: \(error)")
            throw error
        }
    }
    
    /// Filter users based on search and filter
    private func filterUsers() {
        // Apply filter first
        var filtered = allUsers
        
        switch userFilter {
        case .all:
            break
        case .verified:
            filtered = filtered.filter { $0.isVerified }
        case .unverified:
            filtered = filtered.filter { !$0.isVerified }
        case .premium:
            filtered = filtered.filter { $0.isPremium }
        case .suspended:
            filtered = filtered.filter { $0.verificationStatus == .rejected }
        }
        
        // Apply search
        if !userSearchText.isEmpty {
            let lowercased = userSearchText.lowercased()
            filtered = filtered.filter { user in
                user.name.lowercased().contains(lowercased) ||
                user.email.lowercased().contains(lowercased) ||
                (user.phone?.contains(lowercased) ?? false)
            }
        }
        
        // Update would trigger UI refresh
    }
    
    /// Verify user
    func verifyUser(_ userId: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.verifyUser(userId: userId)
            isLoading = false
            successMessage = "User verified successfully"
            
            // Refresh users
            try await loadUsers()
            
            print("✅ User verified: \(userId)")
        } catch {
            isLoading = false
            self.error = "Failed to verify user: \(error.localizedDescription)"
        }
    }
    
    /// Suspend user
    func suspendUser(_ userId: String, reason: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.suspendUser(userId: userId, reason: reason)
            isLoading = false
            successMessage = "User suspended"
            
            // Refresh users
            try await loadUsers()
            
            print("✅ User suspended: \(userId)")
        } catch {
            isLoading = false
            self.error = "Failed to suspend user: \(error.localizedDescription)"
        }
    }
    
    /// Activate suspended user
    func activateUser(_ userId: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.activateUser(userId: userId)
            isLoading = false
            successMessage = "User activated"
            
            // Refresh users
            try await loadUsers()
            
            print("✅ User activated: \(userId)")
        } catch {
            isLoading = false
            self.error = "Failed to activate user: \(error.localizedDescription)"
        }
    }
    
    /// Delete user
    func deleteUser(_ userId: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.deleteUser(userId: userId)
            isLoading = false
            successMessage = "User deleted"
            
            // Refresh users
            try await loadUsers()
            
            print("✅ User deleted: \(userId)")
        } catch {
            isLoading = false
            self.error = "Failed to delete user: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Item Management
    
    /// Load pending items
    func loadPendingItems() async throws {
        do {
            let items = try await adminService.fetchPendingItems()
            pendingItems = items
            filterItems()
            print("✅ Loaded \(items.count) pending items")
        } catch {
            print("❌ Failed to load pending items: \(error)")
            throw error
        }
    }
    
    /// Filter items
    private func filterItems() {
        var filtered = pendingItems
        
        switch itemFilter {
        case .pending:
            filtered = filtered.filter { $0.status == .pendingReview }
        case .reported:
            filtered = reportedItems
        case .suspended:
            filtered = filtered.filter { $0.status == .suspended }
        }
        
        // Apply search
        if !itemSearchText.isEmpty {
            let lowercased = itemSearchText.lowercased()
            filtered = filtered.filter { item in
                item.title.lowercased().contains(lowercased) ||
                item.description.lowercased().contains(lowercased)
            }
        }
    }
    
    /// Approve item
    func approveItem(_ itemId: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.approveItem(itemId: itemId)
            isLoading = false
            successMessage = "Item approved and published"
            
            // Refresh items
            try await loadPendingItems()
            
            print("✅ Item approved: \(itemId)")
        } catch {
            isLoading = false
            self.error = "Failed to approve item: \(error.localizedDescription)"
        }
    }
    
    /// Reject item
    func rejectItem(_ itemId: String, reason: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.rejectItem(itemId: itemId, reason: reason)
            isLoading = false
            successMessage = "Item rejected"
            
            // Refresh items
            try await loadPendingItems()
            
            print("✅ Item rejected: \(itemId)")
        } catch {
            isLoading = false
            self.error = "Failed to reject item: \(error.localizedDescription)"
        }
    }
    
    /// Mark item as fraudulent
    func markItemAsFraudulent(_ itemId: String, reason: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.markItemAsFraudulent(itemId: itemId, reason: reason)
            isLoading = false
            successMessage = "Item marked as fraudulent"
            
            // Refresh items
            try await loadPendingItems()
            
            print("✅ Item marked as fraudulent: \(itemId)")
        } catch {
            isLoading = false
            self.error = "Failed to mark item as fraudulent: \(error.localizedDescription)"
        }
    }
    
    /// Delete item
    func deleteItem(_ itemId: String, reason: String) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.deleteItem(itemId: itemId, reason: reason)
            isLoading = false
            successMessage = "Item deleted"
            
            // Refresh items
            try await loadPendingItems()
            
            print("✅ Item deleted: \(itemId)")
        } catch {
            isLoading = false
            self.error = "Failed to delete item: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Booking Management
    
    /// Load all bookings
    func loadBookings() async throws {
        do {
            let bookings = try await adminService.fetchAllBookings()
            allBookings = bookings
            disputedBookings = bookings.filter { $0.status == .disputed }
            print("✅ Loaded \(bookings.count) bookings")
        } catch {
            print("❌ Failed to load bookings: \(error)")
            throw error
        }
    }
    
    /// Resolve disputed booking
    func resolveDispute(bookingId: String, resolution: String, refundAmount: Double?) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.resolveDispute(
                bookingId: bookingId,
                resolution: resolution,
                refundAmount: refundAmount
            )
            isLoading = false
            successMessage = "Dispute resolved"
            
            // Refresh bookings
            try await loadBookings()
            
            print("✅ Dispute resolved: \(bookingId)")
        } catch {
            isLoading = false
            self.error = "Failed to resolve dispute: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Reports Management
    
    /// Load reports
    func loadReports() async throws {
        do {
            async let items = adminService.fetchItemReports()
            async let users = adminService.fetchUserReports()
            
            let (itemReportsResult, userReportsResult) = try await (items, users)
            
            itemReports = itemReportsResult
            userReports = userReportsResult
            
            print("✅ Loaded \(itemReports.count) item reports and \(userReports.count) user reports")
        } catch {
            print("❌ Failed to load reports: \(error)")
            throw error
        }
    }
    
    /// Resolve item report
    func resolveItemReport(_ reportId: String, action: ReportAction) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.resolveItemReport(reportId: reportId, action: action)
            isLoading = false
            successMessage = "Report resolved"
            
            // Refresh reports
            try await loadReports()
            
            print("✅ Item report resolved: \(reportId)")
        } catch {
            isLoading = false
            self.error = "Failed to resolve report: \(error.localizedDescription)"
        }
    }
    
    /// Resolve user report
    func resolveUserReport(_ reportId: String, action: ReportAction) async {
        isLoading = true
        error = nil
        
        do {
            try await adminService.resolveUserReport(reportId: reportId, action: action)
            isLoading = false
            successMessage = "Report resolved"
            
            // Refresh reports
            try await loadReports()
            
            print("✅ User report resolved: \(reportId)")
        } catch {
            isLoading = false
            self.error = "Failed to resolve report: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Analytics
    
    /// Load revenue data
    func loadRevenueData(period: AnalyticsPeriod) async {
        do {
            let data = try await adminService.fetchRevenueData(period: period)
            revenueData = data
            print("✅ Revenue data loaded")
        } catch {
            print("❌ Failed to load revenue data: \(error)")
        }
    }
    
    /// Load user growth data
    func loadUserGrowthData(period: AnalyticsPeriod) async {
        do {
            let data = try await adminService.fetchUserGrowthData(period: period)
            userGrowthData = data
            print("✅ User growth data loaded")
        } catch {
            print("❌ Failed to load user growth data: \(error)")
        }
    }
    
    /// Load category distribution
    func loadCategoryData() async {
        do {
            let data = try await adminService.fetchCategoryData()
            categoryData = data
            print("✅ Category data loaded")
        } catch {
            print("❌ Failed to load category data: \(error)")
        }
    }
    
    // MARK: - Computed Properties
    
    /// Filtered users
    var filteredUsers: [User] {
        var filtered = allUsers
        
        switch userFilter {
        case .all:
            break
        case .verified:
            filtered = filtered.filter { $0.isVerified }
        case .unverified:
            filtered = filtered.filter { !$0.isVerified }
        case .premium:
            filtered = filtered.filter { $0.isPremium }
        case .suspended:
            filtered = filtered.filter { $0.verificationStatus == .rejected }
        }
        
        if !userSearchText.isEmpty {
            let lowercased = userSearchText.lowercased()
            filtered = filtered.filter { user in
                user.name.lowercased().contains(lowercased) ||
                user.email.lowercased().contains(lowercased)
            }
        }
        
        return filtered
    }
    
    /// Filtered items
    var filteredItems: [Item] {
        var filtered = pendingItems
        
        switch itemFilter {
        case .pending:
            filtered = filtered.filter { $0.status == .pendingReview }
        case .reported:
            filtered = reportedItems
        case .suspended:
            filtered = filtered.filter { $0.status == .suspended }
        }
        
        if !itemSearchText.isEmpty {
            let lowercased = itemSearchText.lowercased()
            filtered = filtered.filter { item in
                item.title.lowercased().contains(lowercased)
            }
        }
        
        return filtered
    }
    
    /// Filtered reports
    var filteredItemReports: [ItemReport] {
        switch reportFilter {
        case .all:
            return itemReports
        case .pending:
            return itemReports.filter { $0.status == .pending }
        case .underReview:
            return itemReports.filter { $0.status == .underReview }
        case .resolved:
            return itemReports.filter { $0.status == .resolved }
        }
    }
    
    var filteredUserReports: [UserReport] {
        switch reportFilter {
        case .all:
            return userReports
        case .pending:
            return userReports.filter { $0.status == .pending }
        case .underReview:
            return userReports.filter { $0.status == .underReview }
        case .resolved:
            return userReports.filter { $0.status == .resolved }
        }
    }
}

// MARK: - Dashboard Statistics

struct DashboardStatistics: Codable {
    let totalUsers: Int
    let verifiedUsers: Int
    let premiumUsers: Int
    let totalItems: Int
    let pendingItems: Int
    let activeItems: Int
    let totalBookings: Int
    let activeBookings: Int
    let completedBookings: Int
    let totalRevenue: Double
    let platformRevenue: Double
    let pendingReports: Int
    let resolvedReports: Int
    
    var userGrowthRate: Double {
        // Calculate growth rate
        0
    }
    
    var itemGrowthRate: Double {
        // Calculate growth rate
        0
    }
    
    var formattedTotalRevenue: String {
        "₹\(Int(totalRevenue))"
    }
    
    var formattedPlatformRevenue: String {
        "₹\(Int(platformRevenue))"
    }
}

// MARK: - Filters

enum UserFilter: String, CaseIterable {
    case all = "All"
    case verified = "Verified"
    case unverified = "Unverified"
    case premium = "Premium"
    case suspended = "Suspended"
}

enum ItemFilter: String, CaseIterable {
    case pending = "Pending"
    case reported = "Reported"
    case suspended = "Suspended"
}

enum ReportFilter: String, CaseIterable {
    case all = "All"
    case pending = "Pending"
    case underReview = "Under Review"
    case resolved = "Resolved"
}

// MARK: - Report Models

struct ItemReport: Identifiable, Codable {
    let id: String
    let itemId: String
    let reporterId: String
    let reason: String
    let description: String
    let createdAt: Date
    var status: ReportStatus
    
    var item: Item?
    var reporter: User?
}

struct UserReport: Identifiable, Codable {
    let id: String
    let reportedUserId: String
    let reporterId: String
    let reason: String
    let description: String
    let createdAt: Date
    var status: ReportStatus
    
    var reportedUser: User?
    var reporter: User?
}

enum ReportStatus: String, Codable {
    case pending = "pending"
    case underReview = "under_review"
    case resolved = "resolved"
    case dismissed = "dismissed"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .underReview:
            return "Under Review"
        case .resolved:
            return "Resolved"
        case .dismissed:
            return "Dismissed"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return Theme.Colors.warning
        case .underReview:
            return Theme.Colors.info
        case .resolved:
            return Theme.Colors.success
        case .dismissed:
            return Theme.Colors.textSecondary
        }
    }
}

enum ReportAction {
    case approve
    case suspend
    case delete
    case dismiss
    case warn
}

// MARK: - Analytics Models

struct RevenueData: Identifiable {
    let id = UUID()
    let date: Date
    let revenue: Double
    let platformFee: Double
    let bookings: Int
}

struct GrowthData: Identifiable {
    let id = UUID()
    let date: Date
    let count: Int
    let label: String
}

struct CategoryData: Identifiable {
    let id = UUID()
    let category: String
    let count: Int
    let revenue: Double
    
    var percentage: Double {
        // Calculate from total
        0
    }
}

enum AnalyticsPeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case quarter = "Quarter"
    case year = "Year"
    
    var days: Int {
        switch self {
        case .week:
            return 7
        case .month:
            return 30
        case .quarter:
            return 90
        case .year:
            return 365
        }
    }
}

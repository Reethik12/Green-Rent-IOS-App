//
//  AdminReviewView.swift
//  GreenRent
//
//  Admin panel review screen for users, listings, reports & bookings
//

import SwiftUI

// MARK: - Admin Review View

struct AdminReviewView: View {
    
    // MARK: - State
    
    @StateObject private var viewModel: AdminViewModel
    
    @State private var selectedTab: AdminReviewTab = .items
    
    // For simple reason inputs
    @State private var reasonText: String = ""
    @State private var showReasonSheet = false
    @State private var reasonContext: AdminReasonContext?
    
    // MARK: - Init
    
    init(viewModel: AdminViewModel = AdminViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: Theme.Spacing.md) {
                    header
                    
                    if let stats = viewModel.dashboardStats {
                        dashboardSummary(stats: stats)
                            .padding(.horizontal, Theme.Spacing.md)
                    }
                    
                    tabPicker
                        .padding(.horizontal, Theme.Spacing.md)
                    
                    content
                }
            }
            .navigationTitle("Admin Review")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadDashboard()
            }
            .overlay(alignment: .top) {
                VStack(spacing: 4) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .padding(8)
                            .background(Theme.Colors.surface)
                            .cornerRadius(Theme.Layout.cornerRadiusSM)
                            .padding(.top, 8)
                    }
                    
                    if let error = viewModel.error {
                        banner(text: error, isError: true)
                    }
                    
                    if let message = viewModel.successMessage {
                        banner(text: message, isError: false)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }
            .sheet(isPresented: $showReasonSheet) {
                reasonSheet
            }
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Review & Moderate")
                    .font(Theme.Typography.title2)
                
                Text("Manage listings, users, reports and bookings")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            Button {
                Task { await viewModel.loadDashboard() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.subheadline)
                    .padding(8)
                    .background(Theme.Colors.surface)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Dashboard Summary
    
    private func dashboardSummary(stats: DashboardStatistics) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                summaryCard(
                    title: "Users",
                    value: "\(stats.totalUsers)",
                    subtitle: "\(stats.verifiedUsers) verified",
                    icon: "person.2.fill"
                )
                
                summaryCard(
                    title: "Listings",
                    value: "\(stats.totalItems)",
                    subtitle: "\(stats.pendingItems) pending",
                    icon: "shippingbox.fill"
                )
                
                summaryCard(
                    title: "Bookings",
                    value: "\(stats.totalBookings)",
                    subtitle: "\(stats.activeBookings) active",
                    icon: "calendar.badge.clock"
                )
                
                summaryCard(
                    title: "Reports",
                    value: "\(stats.pendingReports)",
                    subtitle: "\(stats.resolvedReports) resolved",
                    icon: "exclamationmark.bubble.fill"
                )
            }
        }
    }
    
    private func summaryCard(
        title: String,
        value: String,
        subtitle: String,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(Theme.Colors.primary)
                Text(title)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Text(value)
                .font(Theme.Typography.title2)
            
            Text(subtitle)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Tabs
    
    private var tabPicker: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(AdminReviewTab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.caption2)
                        Text(tab.rawValue)
                            .font(Theme.Typography.caption)
                    }
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        selectedTab == tab
                        ? Theme.Colors.primary.opacity(0.1)
                        : Theme.Colors.surface
                    )
                    .foregroundColor(
                        selectedTab == tab
                        ? Theme.Colors.primary
                        : Theme.Colors.textSecondary
                    )
                    .cornerRadius(Theme.Layout.cornerRadiusSM)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Content
    
    private var content: some View {
        Group {
            switch selectedTab {
            case .items:
                itemsSection
            case .users:
                usersSection
            case .reports:
                reportsSection
            case .bookings:
                bookingsSection
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.lg)
    }
    
    // MARK: - Items Section
    
    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Pending & Suspended Listings")
                    .font(Theme.Typography.subheadline)
                
                Spacer()
                
                Picker("", selection: $viewModel.itemFilter) {
                    ForEach(ItemFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 220)
            }
            
            TextField("Search listings", text: $viewModel.itemSearchText)
                .themedTextField()
            
            if viewModel.filteredItems.isEmpty {
                emptyState(
                    title: "No listings to review",
                    message: "New listings that need review will appear here."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.sm) {
                        ForEach(viewModel.filteredItems) { item in
                            itemRow(item)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                }
            }
        }
    }
    
    private func itemRow(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Theme.Colors.surfaceSecondary)
                    .frame(width: 56, height: 56)
                    .overlay {
                        Text(item.title.prefix(2).uppercased())
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(item.title)
                            .font(Theme.Typography.body)
                            .lineLimit(2)
                        Spacer()
                        statusBadge(text: item.status.displayName)
                    }
                    
                    if let ownerName = item.owner?.name {
                        Text("By \(ownerName)")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 8) {
                        Label("₹\(Int(item.pricePerDay))/day", systemImage: "indianrupeesign.circle")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        if let city = item.location?.city {
                            Label(city, systemImage: "mappin.circle")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
            }
            
            HStack(spacing: 8) {
                Button {
                    Task { await viewModel.approveItem(item.id) }
                } label: {
                    Text("Approve")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.success.opacity(0.1))
                        .foregroundColor(Theme.Colors.success)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Button {
                    reasonContext = .rejectItem(item)
                    reasonText = ""
                    showReasonSheet = true
                } label: {
                    Text("Reject")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.warning.opacity(0.1))
                        .foregroundColor(Theme.Colors.warning)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Button {
                    reasonContext = .fraudItem(item)
                    reasonText = ""
                    showReasonSheet = true
                } label: {
                    Text("Mark Fraud")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.error.opacity(0.1))
                        .foregroundColor(Theme.Colors.error)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Spacer()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Users Section
    
    private var usersSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("User Accounts")
                    .font(Theme.Typography.subheadline)
                
                Spacer()
                
                Picker("", selection: $viewModel.userFilter) {
                    ForEach(UserFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 260)
            }
            
            TextField("Search users", text: $viewModel.userSearchText)
                .themedTextField()
            
            if viewModel.filteredUsers.isEmpty {
                emptyState(
                    title: "No users to review",
                    message: "Filter and search to find specific users."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.sm) {
                        ForEach(viewModel.filteredUsers) { user in
                            userRow(user)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                }
            }
        }
    }
    
    private func userRow(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: Theme.Spacing.sm) {
                Circle()
                    .fill(Theme.Colors.surfaceSecondary)
                    .frame(width: 44, height: 44)
                    .overlay {
                        Text(user.initials)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.primary)
                    }
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(user.name)
                            .font(Theme.Typography.body)
                            .lineLimit(1)
                        
                        if user.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.caption2)
                                .foregroundColor(Theme.Colors.success)
                        }
                        
                        if user.isPremium {
                            Image(systemName: "crown.fill")
                                .font(.caption2)
                                .foregroundColor(Color.premiumBadge)
                        }
                    }
                    
                    Text(user.email)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        if user.ratingCount > 0 {
                            Label(user.formattedRating, systemImage: "star.fill")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.ratingFilled)
                        }
                        
                        if let location = user.locationString {
                            Label(location, systemImage: "mappin.circle")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(user.verificationStatus.displayName)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(user.verificationStatus.color)
                    
                    Text("Trust \(user.trustScore)/100")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            HStack(spacing: 8) {
                if !user.isVerified {
                    Button {
                        Task { await viewModel.verifyUser(user.id) }
                    } label: {
                        Text("Verify")
                            .font(Theme.Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.Colors.success.opacity(0.1))
                            .foregroundColor(Theme.Colors.success)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
                
                if user.verificationStatus != .rejected {
                    Button {
                        reasonContext = .suspendUser(user)
                        reasonText = ""
                        showReasonSheet = true
                    } label: {
                        Text("Suspend")
                            .font(Theme.Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.Colors.warning.opacity(0.1))
                            .foregroundColor(Theme.Colors.warning)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                } else {
                    Button {
                        Task { await viewModel.activateUser(user.id) }
                    } label: {
                        Text("Activate")
                            .font(Theme.Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.Colors.info.opacity(0.1))
                            .foregroundColor(Theme.Colors.info)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
                
                Button {
                    reasonContext = .deleteUser(user)
                    reasonText = ""
                    showReasonSheet = true
                } label: {
                    Text("Delete")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.error.opacity(0.1))
                        .foregroundColor(Theme.Colors.error)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Spacer()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Reports Section
    
    private var reportsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Reports & Moderation")
                    .font(Theme.Typography.subheadline)
                
                Spacer()
                
                Picker("", selection: $viewModel.reportFilter) {
                    ForEach(ReportFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 260)
            }
            
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if viewModel.filteredItemReports.isEmpty &&
                        viewModel.filteredUserReports.isEmpty {
                        emptyState(
                            title: "No reports",
                            message: "When users report suspicious listings or accounts, they will appear here."
                        )
                    } else {
                        if !viewModel.filteredItemReports.isEmpty {
                            Text("Item Reports")
                                .font(Theme.Typography.footnote)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            LazyVStack(spacing: Theme.Spacing.sm) {
                                ForEach(viewModel.filteredItemReports) { report in
                                    itemReportRow(report)
                                }
                            }
                        }
                        
                        if !viewModel.filteredUserReports.isEmpty {
                            Text("User Reports")
                                .font(Theme.Typography.footnote)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .padding(.top, Theme.Spacing.md)
                            
                            LazyVStack(spacing: Theme.Spacing.sm) {
                                ForEach(viewModel.filteredUserReports) { report in
                                    userReportRow(report)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, Theme.Spacing.sm)
            }
        }
    }
    
    private func itemReportRow(_ report: ItemReport) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Theme.Colors.surfaceSecondary)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image(systemName: "shippingbox.fill")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.primary)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(report.reason)
                            .font(Theme.Typography.body)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(report.status.displayName)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(report.status.color)
                    }
                    
                    if let title = report.item?.title {
                        Text(title)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                    }
                    
                    Text(report.description)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(3)
                }
            }
            
            HStack(spacing: 8) {
                Button {
                    Task { await viewModel.resolveItemReport(report.id, action: .dismiss) }
                } label: {
                    Text("Dismiss")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surfaceSecondary)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Button {
                    reasonContext = .fraudItem(report.item)
                    reasonText = ""
                    showReasonSheet = true
                } label: {
                    Text("Mark Fraud")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.error.opacity(0.1))
                        .foregroundColor(Theme.Colors.error)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Button {
                    Task { await viewModel.resolveItemReport(report.id, action: .approve) }
                } label: {
                    Text("Resolve")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.success.opacity(0.1))
                        .foregroundColor(Theme.Colors.success)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Spacer()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    private func userReportRow(_ report: UserReport) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Circle()
                    .fill(Theme.Colors.surfaceSecondary)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.error)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(report.reason)
                            .font(Theme.Typography.body)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(report.status.displayName)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(report.status.color)
                    }
                    
                    if let name = report.reportedUser?.name {
                        Text(name)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Text(report.description)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(3)
                }
            }
            
            HStack(spacing: 8) {
                Button {
                    Task { await viewModel.resolveUserReport(report.id, action: .dismiss) }
                } label: {
                    Text("Dismiss")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surfaceSecondary)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                if let user = report.reportedUser {
                    Button {
                        reasonContext = .suspendUser(user)
                        reasonText = ""
                        showReasonSheet = true
                    } label: {
                        Text("Suspend")
                            .font(Theme.Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.Colors.warning.opacity(0.1))
                            .foregroundColor(Theme.Colors.warning)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
                
                Button {
                    Task { await viewModel.resolveUserReport(report.id, action: .approve) }
                } label: {
                    Text("Resolve")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.success.opacity(0.1))
                        .foregroundColor(Theme.Colors.success)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Spacer()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Bookings Section
    
    private var bookingsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Disputed Bookings")
                    .font(Theme.Typography.subheadline)
                Spacer()
            }
            
            if viewModel.disputedBookings.isEmpty {
                emptyState(
                    title: "No disputes",
                    message: "Any bookings flagged for admin review will appear here."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.sm) {
                        ForEach(viewModel.disputedBookings) { booking in
                            bookingRow(booking)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                }
            }
        }
    }
    
    private func bookingRow(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(booking.item?.title ?? "Unknown item")
                        .font(Theme.Typography.body)
                        .lineLimit(2)
                    
                    Text("\(booking.startDate.formattedDate) → \(booking.endDate.formattedDate)")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    HStack(spacing: 8) {
                        Text("₹\(Int(booking.finalAmount))")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        if let owner = booking.owner?.firstName,
                           let renter = booking.renter?.firstName {
                            Text("\(owner) ↔ \(renter)")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                Text("Disputed")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.warning)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Theme.Colors.warning.opacity(0.08))
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
            }
            
            HStack(spacing: 8) {
                Button {
                    reasonContext = .resolveDispute(booking)
                    reasonText = ""
                    showReasonSheet = true
                } label: {
                    Text("Resolve")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.success.opacity(0.1))
                        .foregroundColor(Theme.Colors.success)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
                
                Spacer()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Reason Sheet
    
    private var reasonSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(reasonContext?.title ?? "Reason")
                    .font(Theme.Typography.headline)
                
                Text(reasonContext?.message ?? "Add an optional note for this admin action.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                TextField("Enter reason (optional, but recommended)", text: $reasonText, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding(Theme.Spacing.sm)
                    .background(Theme.Colors.surfaceSecondary)
                    .cornerRadius(Theme.Layout.cornerRadius)
                
                Spacer()
                
                HStack {
                    Button("Cancel") {
                        showReasonSheet = false
                        reasonText = ""
                        reasonContext = nil
                    }
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    
                    Spacer()
                    
                    Button("Confirm") {
                        Task { await performReasonAction() }
                    }
                    .font(Theme.Typography.body)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Theme.Colors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        showReasonSheet = false
                        reasonText = ""
                        reasonContext = nil
                    }
                }
            }
        }
    }
    
    private func performReasonAction() async {
        guard let ctx = reasonContext else { return }
        let reason = reasonText.isEmpty ? "Admin action" : reasonText
        
        switch ctx {
        case .suspendUser(let user):
            await viewModel.suspendUser(user.id, reason: reason)
        case .deleteUser(let user):
            await viewModel.deleteUser(user.id)
        case .rejectItem(let item):
            await viewModel.rejectItem(item.id, reason: reason)
        case .fraudItem(let item):
            await viewModel.markItemAsFraudulent(item.id, reason: reason)
        case .resolveDispute(let booking):
            // For now, no refund calculation UI – pass nil
            await viewModel.resolveDispute(
                bookingId: booking.id,
                resolution: reason,
                refundAmount: nil
            )
        }
        
        showReasonSheet = false
        reasonText = ""
        reasonContext = nil
    }
    
    // MARK: - Helpers
    
    private func banner(text: String, isError: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "exclamationmark.triangle" : "checkmark.circle")
                .font(.caption)
            Text(text)
                .font(Theme.Typography.caption)
                .lineLimit(2)
            Spacer()
        }
        .padding(8)
        .background(
            (isError ? Theme.Colors.error : Theme.Colors.success)
                .opacity(0.1)
        )
        .foregroundColor(isError ? Theme.Colors.error : Theme.Colors.success)
        .cornerRadius(Theme.Layout.cornerRadiusSM)
        .padding(.top, 8)
    }
    
    private func emptyState(title: String, message: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: "tray")
                .font(.title2)
                .foregroundColor(Theme.Colors.textSecondary)
            Text(title)
                .font(Theme.Typography.subheadline)
            Text(message)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 160)
        .padding()
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    private func statusBadge(text: String) -> some View {
        Text(text)
            .font(Theme.Typography.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Theme.Colors.info.opacity(0.08))
            .foregroundColor(Theme.Colors.info)
            .cornerRadius(Theme.Layout.cornerRadiusCircular)
    }
}

// MARK: - Admin Review Tab

enum AdminReviewTab: String, CaseIterable {
    case items = "Items"
    case users = "Users"
    case reports = "Reports"
    case bookings = "Bookings"
    
    var icon: String {
        switch self {
        case .items:
            return "shippingbox"
        case .users:
            return "person.2"
        case .reports:
            return "exclamationmark.bubble"
        case .bookings:
            return "calendar"
        }
    }
}

// MARK: - Reason Context

private enum AdminReasonContext {
    case suspendUser(User)
    case deleteUser(User)
    case rejectItem(Item)
    case fraudItem(Item?)
    case resolveDispute(Booking)
    
    var title: String {
        switch self {
        case .suspendUser:
            return "Suspend user"
        case .deleteUser:
            return "Delete user"
        case .rejectItem:
            return "Reject listing"
        case .fraudItem:
            return "Mark listing as fraudulent"
        case .resolveDispute:
            return "Resolve dispute"
        }
    }
    
    var message: String {
        switch self {
        case .suspendUser(let user):
            return "Add a reason for suspending \(user.name). This may be visible to support staff."
        case .deleteUser(let user):
            return "Add a note for deleting \(user.name)'s account. This action is irreversible."
        case .rejectItem(let item):
            return "Add a rejection reason for '\(item.title)'. This may help the owner fix issues."
        case .fraudItem(let item):
            let title = item?.title ?? "this listing"
            return "Add details about why '\(title)' is considered fraudulent."
        case .resolveDispute(let booking):
            let title = booking.item?.title ?? "this booking"
            return "Describe how you are resolving the dispute for '\(title)'."
        }
    }
}

// MARK: - Previews

#if DEBUG
struct AdminReviewView_Previews: PreviewProvider {
    static var previews: some View {
        let vm = AdminViewModel()
        // Seed with mock data
        vm.allUsers = MockData.users
        vm.pendingItems = MockData.items
        vm.reportedItems = []
        vm.allBookings = MockData.bookings
        vm.disputedBookings = []
        vm.dashboardStats = DashboardStatistics(
            totalUsers: 120,
            verifiedUsers: 80,
            premiumUsers: 15,
            totalItems: 240,
            pendingItems: 6,
            activeItems: 210,
            totalBookings: 320,
            activeBookings: 22,
            completedBookings: 280,
            totalRevenue: 185000,
            platformRevenue: 22000,
            pendingReports: 3,
            resolvedReports: 18
        )
        
        return AdminReviewView(viewModel: vm)
            .previewDisplayName("Admin Review")
    }
}
#endif

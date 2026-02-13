//
//  MyListingsView.swift
//  GreenRent
//
//  List of items listed by the current user
//

import SwiftUI

struct MyListingsView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var isInitialLoad = true
    @State private var searchText = ""
    @State private var selectedFilter: ListingFilter = .all
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header
                    
                    if let error = homeVM.error {
                        ScrollView {
                            VStack(spacing: Theme.Spacing.lg) {
                                ErrorView(message: error)
                                
                                GRButton(
                                    title: "Retry",
                                    style: .primary,
                                    size: .medium,
                                    icon: "arrow.clockwise"
                                ) {
                                    Task {
                                        await homeVM.loadMyListings(force: true)
                                    }
                                }
                            }
                            .padding()
                        }
                    } else if homeVM.myListings.isEmpty && !homeVM.isLoading {
                        emptyState
                    } else {
                        content
                    }
                }
                
                if homeVM.isLoading && isInitialLoad {
                    LoadingView(message: "Loading your listings…")
                }
            }
            .task {
                if isInitialLoad {
                    await homeVM.loadMyListings(force: false)
                    isInitialLoad = false
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Theme.Colors.surface)
                        )
                }
                
                Spacer()
                
                Text("My Listings")
                    .font(Theme.Typography.headline)
                
                Spacer()
                
                NavigationLink {
                    CreateListingView()
                        .environmentObject(homeVM)
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Theme.Colors.primary)
                        )
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.lg)
            
            // Search + filter chips
            VStack(spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.sm) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        TextField("Search your listings", text: $searchText)
                            .font(Theme.Typography.caption)
                            .textInputAutocapitalization(.sentences)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                            .fill(Theme.Colors.surface)
                    )
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(ListingFilter.allCases, id: \.self) { filter in
                            filterChip(for: filter)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .background(Theme.Colors.background)
    }
    
    // MARK: - Content
    
    private var content: some View {
        VStack(spacing: 0) {
            statsCard
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.top, Theme.Spacing.sm)
            
            Divider()
                .padding(.top, Theme.Spacing.sm)
                .padding(.horizontal, Theme.Spacing.lg)
            
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: Theme.Spacing.sm) {
                    ForEach(filteredListings) { item in
                        NavigationLink {
                            ListingDetailView(item: item)
                                .environmentObject(homeVM)
                        } label: {
                            listingCard(item)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if filteredListings.isEmpty {
                        emptyFilterState
                            .padding(.top, Theme.Spacing.xl)
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
            }
            .refreshable {
                await homeVM.loadMyListings(force: true)
            }
        }
    }
    
    // MARK: - Filter Chip
    
    private func filterChip(for filter: ListingFilter) -> some View {
        let isSelected = selectedFilter == filter
        
        return Button {
            selectedFilter = filter
        } label: {
            HStack(spacing: 6) {
                Image(systemName: filter.icon)
                    .font(.caption2)
                
                Text(filter.rawValue)
                    .font(Theme.Typography.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                    .fill(isSelected ? Theme.Colors.primary.opacity(0.12) : Theme.Colors.surface)
            )
            .foregroundColor(isSelected ? Theme.Colors.primary : Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - Stats Card
    
    private var statsCard: some View {
        let stats = computeStats()
        
        return GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Listing Summary")
                            .font(Theme.Typography.subheadline)
                        
                        Text("\(stats.total) total listings")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text("₹\(Int(stats.estimatedMonthly))")
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.primary)
                }
                
                HStack(spacing: Theme.Spacing.lg) {
                    statPill(
                        icon: "checkmark.circle.fill",
                        label: "Active",
                        value: stats.active,
                        color: Theme.Colors.success
                    )
                    
                    statPill(
                        icon: "clock.fill",
                        label: "Pending",
                        value: stats.pendingReview,
                        color: Theme.Colors.warning
                    )
                    
                    statPill(
                        icon: "xmark.octagon.fill",
                        label: "Suspended",
                        value: stats.suspended,
                        color: Theme.Colors.error
                    )
                }
            }
        }
    }
    
    private func statPill(icon: String, label: String, value: Int, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(color)
            
            Text("\(value)")
                .font(Theme.Typography.caption)
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.text)
            
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Theme.Colors.surfaceSecondary)
        )
    }
    
    private func computeStats() -> ListingStats {
        let items = homeVM.myListings
        
        let active = items.filter { $0.status == .published && $0.availability == .available }.count
        let pending = items.filter { $0.status == .pendingReview }.count
        let suspended = items.filter { $0.status == .suspended }.count
        
        // Very rough estimate based on past booking count
        let estimatedMonthly = items.reduce(0.0) { partial, item in
            partial + (Double(item.bookingCount) * item.pricePerDay)
        }
        
        return ListingStats(
            total: items.count,
            active: active,
            pendingReview: pending,
            suspended: suspended,
            estimatedMonthly: estimatedMonthly
        )
    }
    
    // MARK: - Listing Card
    
    private func listingCard(_ item: Item) -> some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    // Thumbnail placeholder
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                        .fill(Theme.Colors.surfaceSecondary)
                        .frame(width: 64, height: 64)
                        .overlay(
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.title3)
                                .foregroundColor(Theme.Colors.primary.opacity(0.8))
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .top) {
                            Text(item.title)
                                .font(Theme.Typography.body)
                                .lineLimit(2)
                            
                            Spacer()
                            
                            statusBadge(for: item)
                        }
                        
                        HStack(spacing: 6) {
                            Image(systemName: "indianrupeesign.circle")
                                .font(.caption2)
                                .foregroundColor(Theme.Colors.primary)
                            
                            Text("₹\(Int(item.pricePerDay))/day")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.primary)
                            
                            if let pricePerWeek = item.pricePerWeek {
                                Text("· ₹\(Int(pricePerWeek))/week")
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        
                        if let location = item.location?.shortAddress {
                            HStack(spacing: 6) {
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                                
                                Text(location)
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                
                HStack(spacing: Theme.Spacing.lg) {
                    statRow(
                        icon: "eye",
                        label: "Views",
                        value: item.viewCount
                    )
                    
                    statRow(
                        icon: "heart",
                        label: "Favourites",
                        value: item.favoriteCount
                    )
                    
                    statRow(
                        icon: "clock.arrow.circlepath",
                        label: "Bookings",
                        value: item.bookingCount
                    )
                }
                
                if let rating = item.averageRating, item.ratingCount > 0 {
                    HStack(spacing: 4) {
                        RatingView(rating: rating, maxRating: 5, size: .small)
                        
                        Text(String(format: "%.1f", rating))
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Text("(\(item.ratingCount))")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
    }
    
    private func statusBadge(for item: Item) -> some View {
        let (text, color, icon) = statusInfo(for: item)
        
        return HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            
            Text(text)
                .font(Theme.Typography.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
        )
        .foregroundColor(color)
    }
    
    private func statusInfo(for item: Item) -> (String, Color, String) {
        switch item.status {
        case .draft:
            return ("Draft", Theme.Colors.textSecondary, "pencil")
        case .pendingReview:
            return ("Pending review", Theme.Colors.warning, "clock.fill")
        case .published:
            if item.availability == .available {
                return ("Active", Theme.Colors.success, "checkmark.circle.fill")
            } else {
                return ("Unavailable", Theme.Colors.warning, "pause.circle.fill")
            }
        case .suspended:
            return ("Suspended", Theme.Colors.error, "xmark.octagon.fill")
        default:
            return ("Unknown", Theme.Colors.textSecondary, "questionmark.circle.fill")
        }
    }
    
    private func statRow(icon: String, label: String, value: Int) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Text("\(value)")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.text)
            
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - Filtered Listings
    
    private var filteredListings: [Item] {
        var items = homeVM.myListings
        
        switch selectedFilter {
        case .all:
            break
        case .active:
            items = items.filter { $0.status == .published && $0.availability == .available }
        case .pendingReview:
            items = items.filter { $0.status == .pendingReview }
        case .suspended:
            items = items.filter { $0.status == .suspended }
        }
        
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            items = items.filter { item in
                item.title.lowercased().contains(query) ||
                item.description.lowercased().contains(query) ||
                (item.location?.shortAddress.lowercased().contains(query) ?? false)
            }
        }
        
        return items
    }
    
    // MARK: - Empty States
    
    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer()
            
            Image(systemName: "shippingbox.and.arrow.backward")
                .font(.system(size: 42))
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
            
            Text("You haven't listed anything yet")
                .font(Theme.Typography.subheadline)
            
            Text("Turn your rarely used items into extra income by listing them on GreenRent.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
            
            GRButton(
                title: "Create your first listing",
                style: .primary,
                size: .large,
                icon: "plus"
            ) {
                // Could navigate to CreateListingView using a coordinator or parent router
            }
            .padding(.top, Theme.Spacing.sm)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyFilterState: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.title2)
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
            
            Text("No listings in this filter")
                .font(Theme.Typography.subheadline)
            
            Text("Try switching to another tab or clearing your search.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Listing Filter

enum ListingFilter: String, CaseIterable {
    case all = "All"
    case active = "Active"
    case pendingReview = "Pending"
    case suspended = "Suspended"
    
    var icon: String {
        switch self {
        case .all:
            return "list.bullet"
        case .active:
            return "checkmark.circle"
        case .pendingReview:
            return "clock"
        case .suspended:
            return "xmark.octagon"
        }
    }
}

// MARK: - Listing Stats

private struct ListingStats {
    let total: Int
    let active: Int
    let pendingReview: Int
    let suspended: Int
    let estimatedMonthly: Double
}

// MARK: - Preview

#Preview("MyListingsView") {
    MyListingsView()
        .environmentObject(HomeViewModel.preview)
        .background(Theme.Colors.background)
}

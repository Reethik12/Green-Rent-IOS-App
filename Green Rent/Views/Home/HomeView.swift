//
//  HomeView.swift
//  GreenRent
//
//  Main home screen showing recommended, nearby and recent listings
//

import SwiftUI
import MapKit

struct HomeView: View {
    
    // MARK: - State
    
    @StateObject private var viewModel = HomeViewModel()
    
    // MARK: - Environment
    
    @EnvironmentObject var authViewModel: AuthViewModel
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    headerSection
                    
                    Divider()
                        .padding(.bottom, Theme.Spacing.xs)
                    
                    contentSection
                }
                
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.isFilterSheetPresented) {
                FilterSheetView(
                    filters: $viewModel.filters,
                    categories: viewModel.categories,
                    onApply: {
                        viewModel.applyFilters()
                    },
                    onClear: {
                        viewModel.clearFilters()
                    }
                )
                .presentationDetents([.medium, .large])
            }
            .task {
                await viewModel.loadHome()
            }
            .overlay(alignment: .top) {
                if let error = viewModel.error {
                    ErrorView(
                        message: error,
                        retryAction: {
                            Task { await viewModel.loadHome(refresh: true) }
                        }
                    )
                    .padding(.top, 44)
                }
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            
            // Top row: greeting + profile
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hi, \(authViewModel.currentUser?.firstName ?? "there") 👋")
                        .font(Theme.Typography.title3)
                    
                    Text("Rent eco-friendly, share what you own")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                NavigationLink {
                    ProfileView()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Theme.Colors.surfaceSecondary)
                            .frame(width: 40, height: 40)
                        
                        if let user = authViewModel.currentUser, user.hasAvatar {
                            Text(user.initials)
                                .font(Theme.Typography.subheadline)
                                .foregroundColor(Theme.Colors.primary)
                        } else {
                            Image(systemName: "person.circle.fill")
                                .font(.title2)
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                }
            }
            
            // Search + filter row
            HStack(spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    TextField("Search items, categories…", text: $viewModel.searchText)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
                
                Button {
                    viewModel.isFilterSheetPresented = true
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                            .fill(viewModel.filters.hasActiveFilters ? Theme.Colors.primary : Theme.Colors.surface)
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: viewModel.filters.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(viewModel.filters.hasActiveFilters ? .white : Theme.Colors.text)
                    }
                }
                .buttonStyle(.plain)
            }
            
            // Category chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.xs) {
                    CategoryChipsView(
                        categories: viewModel.categories,
                        selectedCategory: $viewModel.selectedCategory,
                        allowNone: true
                    )
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.lg)
        .background(Theme.Colors.background)
    }
    
    // MARK: - Content
    
    private var contentSection: some View {
        VStack(spacing: 0) {
            segmentedControl
            
            Divider()
            
            if viewModel.allSectionsEmpty && !viewModel.isLoading {
                emptyState
                    .padding(.top, Theme.Spacing.xl)
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.lg, pinnedViews: []) {
                        if !viewModel.recommendedItems.isEmpty {
                            listingSection(
                                title: "Recommended for you",
                                subtitle: "Based on distance, rating and demand",
                                items: viewModel.recommendedItems
                            )
                        }
                        
                        if !viewModel.nearbyItems.isEmpty {
                            listingSection(
                                title: "Nearby items",
                                subtitle: "Within \(viewModel.nearbyRadiusText)",
                                items: viewModel.nearbyItems
                            )
                        }
                        
                        if !viewModel.recentItems.isEmpty {
                            listingSection(
                                title: "Recently added",
                                subtitle: "Fresh listings from the community",
                                items: viewModel.recentItems
                            )
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.lg)
                    .refreshable {
                        await viewModel.loadHome(refresh: true)
                    }
                }
            }
        }
    }
    
    // MARK: - Segmented control
    
    private var segmentedControl: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(HomeSegment.allCases, id: \.self) { segment in
                let isSelected = viewModel.selectedSegment == segment
                
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.selectedSegment = segment
                    }
                } label: {
                    Text(segment.title)
                        .font(Theme.Typography.caption)
                        .fontWeight(isSelected ? .semibold : .regular)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                                .fill(isSelected ? Theme.Colors.primary : Theme.Colors.surfaceSecondary)
                        )
                        .foregroundColor(isSelected ? .white : Theme.Colors.textSecondary)
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
            
            Button {
                withAnimation(.spring(response: 0.25)) {
                    viewModel.isMapPresented = true
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "map")
                    Text("Map")
                }
                .font(Theme.Typography.caption)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.surfaceSecondary)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
                .foregroundColor(Theme.Colors.text)
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $viewModel.isMapPresented) {
                MapView(
                    items: viewModel.allVisibleItems,
                    selectedItem: $viewModel.mapSelectedItem
                )
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Colors.background)
    }
    
    // MARK: - Listing section
    
    private func listingSection(
        title: String,
        subtitle: String,
        items: [Item]
    ) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typography.subheadline)
                    
                    Text(subtitle)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if title == "Nearby items" {
                    Button {
                        viewModel.isFilterSheetPresented = true
                    } label: {
                        Text("Adjust radius")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            LazyVStack(spacing: Theme.Spacing.md) {
                ForEach(items) { item in
                    NavigationLink {
                        ListingDetailView(item: item)
                    } label: {
                        ListingRowView(
                            item: item,
                            distanceText: viewModel.distanceText(for: item),
                            isFavorite: viewModel.isFavorite(item: item),
                            onFavoriteTapped: {
                                viewModel.toggleFavorite(item: item)
                            }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Empty state
    
    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "leaf.circle")
                .font(.system(size: 48))
                .foregroundColor(Theme.Colors.primary)
            
            Text("No listings match your filters")
                .font(Theme.Typography.subheadline)
            
            Text("Try adjusting filters, changing category or searching with a different keyword.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.lg)
            
            GRButton(title: "Clear filters") {
                viewModel.clearFilters()
                Task { await viewModel.loadHome(refresh: true) }
            }
            .padding(.top, Theme.Spacing.sm)
        }
    }
}

// MARK: - Listing row

struct ListingRowView: View {
    
    let item: Item
    let distanceText: String?
    
    let isFavorite: Bool
    let onFavoriteTapped: () -> Void
    
    var body: some View {
        GRCard {
            HStack(spacing: Theme.Spacing.md) {
                // Thumbnail
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                        .fill(Theme.Colors.surfaceSecondary)
                        .frame(width: 90, height: 90)
                    
                    // Replace with AsyncImage later
                    if let firstImage = item.thumbnails.first ?? item.images.first {
                        Text(firstImage.prefix(2).uppercased())
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    } else {
                        Image(systemName: "photo")
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        Text(item.title)
                            .font(Theme.Typography.body)
                            .lineLimit(2)
                        
                        Spacer()
                        
                        Button(action: onFavoriteTapped) {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.system(size: 16))
                                .foregroundColor(isFavorite ? Theme.Colors.error : Theme.Colors.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    HStack(spacing: 6) {
                        if let category = item.category {
                            Text(category.name)
                                .font(Theme.Typography.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.Colors.surfaceSecondary)
                                .cornerRadius(Theme.Layout.cornerRadiusCircular)
                        }
                        
                        if let distanceText {
                            HStack(spacing: 3) {
                                Image(systemName: "mappin.and.ellipse")
                                Text(distanceText)
                            }
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Spacer()
                    
                    HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                        Text("₹\(Int(item.pricePerDay))/day")
                            .font(Theme.Typography.subheadline)
                        
                        if let rating = item.averageRating, rating > 0 {
                            HStack(spacing: 3) {
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(Theme.Colors.ratingFilled)
                                Text(String(format: "%.1f", rating))
                                    .font(Theme.Typography.caption)
                                if let count = item.ratingCount, count > 0 {
                                    Text("(\(count))")
                                        .font(Theme.Typography.caption2)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            }
                        }
                        
                        Spacer()
                        
                        if item.isPremium {
                            HStack(spacing: 4) {
                                Image(systemName: "sparkles")
                                Text("Premium")
                            }
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.primary.opacity(0.08))
                            .foregroundColor(Theme.Colors.primary)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                        } else if item.isFeatured {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                Text("Featured")
                            }
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.success.opacity(0.08))
                            .foregroundColor(Theme.Colors.success)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Home View") {
    HomeView()
        .environmentObject(AuthViewModel.preview)
}

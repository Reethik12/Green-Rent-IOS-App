//
//  FilterSheetView.swift
//  GreenRent
//
//  Bottom sheet for filtering listings on the home screen
//

import SwiftUI

// MARK: - Filter Sheet View

struct FilterSheetView: View {
    
    // MARK: - Bindings
    
    @Binding var filters: ListingFilter
    
    // MARK: - Props
    
    let categories: [Category]
    var onApply: (() -> Void)?
    var onClear: (() -> Void)?
    
    // MARK: - Local State
    
    @State private var tempMinPrice: String = ""
    @State private var tempMaxPrice: String = ""
    @State private var tempMaxDistance: Double = 10
    @State private var tempMinRating: Int? = nil
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Theme.Colors.border)
                .frame(width: 40, height: 4)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.md)
            
            // Header
            HStack {
                Text("Filters")
                    .font(Theme.Typography.title3)
                
                Spacer()
                
                Button {
                    resetFilters()
                    onClear?()
                } label: {
                    Text("Reset")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.primary)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            
            Divider()
                .padding(.top, Theme.Spacing.sm)
            
            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    
                    // Category
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Category")
                            .font(Theme.Typography.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        CategoryChipsView(
                            categories: categories,
                            selectedCategory: $filters.category,
                            allowNone: true
                        )
                    }
                    
                    // Price Range
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Price per day (₹)")
                            .font(Theme.Typography.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        HStack(spacing: Theme.Spacing.sm) {
                            GRTextField(
                                title: "Min",
                                text: $tempMinPrice,
                                keyboardType: .numberPad
                            )
                            
                            GRTextField(
                                title: "Max",
                                text: $tempMaxPrice,
                                keyboardType: .numberPad
                            )
                        }
                        
                        if let min = filters.minPrice, let max = filters.maxPrice, min > max {
                            Text("Min price cannot be greater than max price")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.error)
                        }
                    }
                    
                    // Distance
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        HStack {
                            Text("Distance")
                                .font(Theme.Typography.subheadline)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Spacer()
                            
                            Text(filters.maxDistanceText)
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        Slider(
                            value: $tempMaxDistance,
                            in: 2...50,
                            step: 1
                        ) {
                            Text("Max distance")
                        } minimumValueLabel: {
                            Text("2 km")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        } maximumValueLabel: {
                            Text("50 km")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    // Rating
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        HStack {
                            Text("Minimum rating")
                                .font(Theme.Typography.subheadline)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Spacer()
                            
                            if let rating = tempMinRating {
                                Text("\(rating)+ stars")
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            } else {
                                Text("Any")
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        
                        HStack(spacing: Theme.Spacing.sm) {
                            ratingChip(label: "Any", stars: nil)
                            
                            ForEach(3...5, id: \.self) { value in
                                ratingChip(label: "\(value)+", stars: value)
                            }
                        }
                    }
                    
                    // Toggles
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Listing options")
                            .font(Theme.Typography.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Toggle(isOn: $filters.onlyVerifiedOwners) {
                            Label("Verified owners only", systemImage: "checkmark.seal")
                                .font(Theme.Typography.body)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.primary))
                        
                        Toggle(isOn: $filters.onlyAvailableNow) {
                            Label("Available in selected dates", systemImage: "calendar")
                                .font(Theme.Typography.body)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.primary))
                        
                        Toggle(isOn: $filters.deliveryOnly) {
                            Label("Delivery available", systemImage: "bicycle")
                                .font(Theme.Typography.body)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.primary))
                        
                        Toggle(isOn: $filters.premiumOnly) {
                            Label("Premium & featured listings", systemImage: "sparkles")
                                .font(Theme.Typography.body)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.primary))
                    }
                    
                    // Sort
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Sort by")
                            .font(Theme.Typography.subheadline)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Picker("Sort by", selection: $filters.sortOption) {
                            ForEach(ListingSortOption.allCases, id: \.self) { option in
                                Text(option.displayName)
                                    .tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.Colors.surfaceSecondary)
                        .cornerRadius(Theme.Layout.cornerRadiusSM)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.lg)
            }
            
            // Footer buttons
            VStack(spacing: Theme.Spacing.sm) {
                GRButton(title: "Apply filters", style: .primary) {
                    applyFilters()
                    onApply?()
                }
                
                GRButton(title: "Clear filters", style: .ghost) {
                    resetFilters()
                    onClear?()
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.Colors.background)
            .shadow(radius: 8)
        }
        .onAppear(perform: syncTempValuesFromFilters)
        .background(Theme.Colors.background.ignoresSafeArea())
    }
    
    // MARK: - Helpers
    
    private func syncTempValuesFromFilters() {
        if let min = filters.minPrice {
            tempMinPrice = String(Int(min))
        }
        if let max = filters.maxPrice {
            tempMaxPrice = String(Int(max))
        }
        tempMaxDistance = filters.maxDistance ?? 10
        tempMinRating = filters.minRating
    }
    
    private func applyFilters() {
        // Price
        if let min = Double(tempMinPrice), min > 0 {
            filters.minPrice = min
        } else {
            filters.minPrice = nil
        }
        
        if let max = Double(tempMaxPrice), max > 0 {
            filters.maxPrice = max
        } else {
            filters.maxPrice = nil
        }
        
        // Distance
        filters.maxDistance = tempMaxDistance
        
        // Rating
        filters.minRating = tempMinRating
    }
    
    private func resetFilters() {
        filters = ListingFilter()
        syncTempValuesFromFilters()
    }
    
    // Rating chip
    private func ratingChip(label: String, stars: Int?) -> some View {
        let isSelected = tempMinRating == stars
        
        return Button {
            withAnimation(.spring(response: 0.25)) {
                tempMinRating = stars
            }
        } label: {
            HStack(spacing: 4) {
                if let stars = stars {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                    Text(label)
                        .font(Theme.Typography.caption)
                    Text("& up")
                        .font(Theme.Typography.caption2)
                } else {
                    Text(label)
                        .font(Theme.Typography.caption)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Theme.Colors.primary : Theme.Colors.surfaceSecondary)
            .foregroundColor(isSelected ? .white : Theme.Colors.text)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Listing Filter Model

struct ListingFilter: Equatable {
    var category: Category? = nil
    var minPrice: Double? = nil
    var maxPrice: Double? = nil
    var maxDistance: Double? = nil
    var minRating: Int? = nil
    var onlyVerifiedOwners: Bool = false
    var onlyAvailableNow: Bool = false
    var deliveryOnly: Bool = false
    var premiumOnly: Bool = false
    var sortOption: ListingSortOption = .recommended
    
    var hasActiveFilters: Bool {
        category != nil ||
        minPrice != nil ||
        maxPrice != nil ||
        maxDistance != nil ||
        minRating != nil ||
        onlyVerifiedOwners ||
        onlyAvailableNow ||
        deliveryOnly ||
        premiumOnly ||
        sortOption != .recommended
    }
    
    var maxDistanceText: String {
        guard let maxDistance = maxDistance else { return "Any distance" }
        return "\(Int(maxDistance)) km"
    }
}

// MARK: - Sort Option

enum ListingSortOption: String, CaseIterable, Codable {
    case recommended
    case priceLowToHigh
    case priceHighToLow
    case ratingHighToLow
    case newestFirst
    case distanceNearest
    
    var displayName: String {
        switch self {
        case .recommended:
            return "Recommended"
        case .priceLowToHigh:
            return "Price: Low to High"
        case .priceHighToLow:
            return "Price: High to Low"
        case .ratingHighToLow:
            return "Rating: High to Low"
        case .newestFirst:
            return "Newest First"
        case .distanceNearest:
            return "Nearest First"
        }
    }
}

// MARK: - Preview

#Preview("Filter Sheet") {
    @State var filters = ListingFilter()
    
    return FilterSheetView(
        filters: $filters,
        categories: Category.predefined
    )
    .background(Theme.Colors.background)
}

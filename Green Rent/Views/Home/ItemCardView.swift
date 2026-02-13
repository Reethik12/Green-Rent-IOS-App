//
//  ItemCardView.swift
//  GreenRent
//
//  Reusable card for displaying an item in grid / horizontal lists
//

import SwiftUI

struct ItemCardView: View {
    
    // MARK: - Props
    
    let item: Item
    let distanceText: String?
    let isFavorite: Bool
    let onFavoriteTapped: () -> Void
    
    // Optional: compact mode for horizontal carousels
    var isCompact: Bool = false
    
    // MARK: - Body
    
    var body: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                thumbnailSection
                titleSection
                metaSection
                priceSection
            }
        }
    }
    
    // MARK: - Sections
    
    private var thumbnailSection: some View {
        ZStack(alignment: .topTrailing) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Theme.Colors.surfaceSecondary)
                    .aspectRatio(4/3, contentMode: .fit)
                
                // Replace with AsyncImage when hooking to real images
                if let firstImage = item.thumbnails.first ?? item.images.first {
                    Text(firstImage.prefix(2).uppercased())
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .padding(Theme.Spacing.xs)
                } else {
                    Image(systemName: "photo")
                        .font(.title3)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if item.isPremium || item.isFeatured {
                    HStack(spacing: 4) {
                        Image(systemName: item.isPremium ? "sparkles" : "star.fill")
                        Text(item.isPremium ? "Premium" : "Featured")
                    }
                    .font(Theme.Typography.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        LinearGradient(
                            colors: [
                                Theme.Colors.primary.opacity(0.9),
                                Theme.Colors.primary.opacity(0.7)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    .padding(Theme.Spacing.sm)
                }
            }
            
            Button(action: onFavoriteTapped) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.surface.opacity(0.9))
                        .frame(width: 30, height: 30)
                    
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 15))
                        .foregroundColor(isFavorite ? Theme.Colors.error : Theme.Colors.textSecondary)
                }
                .padding(Theme.Spacing.sm)
            }
            .buttonStyle(.plain)
        }
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
                .font(isCompact ? Theme.Typography.subheadline : Theme.Typography.body)
                .lineLimit(2)
            
            if let category = item.category {
                Text(category.name)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    private var metaSection: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if let rating = item.averageRating, rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(Theme.Colors.ratingFilled)
                    Text(String(format: "%.1f", rating))
                        .font(Theme.Typography.caption2)
                    if let count = item.ratingCount, count > 0 {
                        Text("(\(count))")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
            
            if let distanceText {
                HStack(spacing: 3) {
                    Image(systemName: "mappin.and.ellipse")
                    Text(distanceText)
                }
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
        }
    }
    
    private var priceSection: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text("₹\(Int(item.pricePerDay))/day")
                    .font(Theme.Typography.subheadline)
                
                if let weekly = item.pricePerWeek {
                    Text("Weekly: ₹\(Int(weekly))")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            if item.isDeliveryAvailable {
                HStack(spacing: 4) {
                    Image(systemName: "bicycle")
                    Text("Delivery")
                }
                .font(Theme.Typography.caption2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.Colors.surfaceSecondary)
                .foregroundColor(Theme.Colors.textSecondary)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
            }
        }
        .padding(.top, 2)
    }
}

// MARK: - Preview

#Preview("Item Card") {
    ScrollView {
        VStack(spacing: Theme.Spacing.md) {
            ItemCardView(
                item: MockData.camera,
                distanceText: "2.3 km",
                isFavorite: true,
                onFavoriteTapped: {}
            )
            
            ItemCardView(
                item: MockData.ps5,
                distanceText: "5.8 km",
                isFavorite: false,
                onFavoriteTapped: {},
                isCompact: true
            )
        }
        .padding()
        .background(Theme.Colors.background)
    }
}

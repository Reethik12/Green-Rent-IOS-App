//
//  ListingPreviewView.swift
//  GreenRent
//
//  Compact preview card for a listing (used in create flow and home)
//

import SwiftUI

struct ListingPreviewView: View {
    
    // MARK: - Props
    
    let item: Item
    let isDraft: Bool
    
    // Optional compact mode (e.g. inside lists)
    let isCompact: Bool
    
    init(
        item: Item,
        isDraft: Bool = false,
        isCompact: Bool = false
    ) {
        self.item = item
        self.isDraft = isDraft
        self.isCompact = isCompact
    }
    
    // MARK: - Body
    
    var body: some View {
        GRCard {
            HStack(spacing: Theme.Spacing.md) {
                
                // Image
                thumbnailView
                    .frame(width: isCompact ? 90 : 110, height: isCompact ? 90 : 110)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM))
                
                // Content
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    
                    headerRow
                    
                    if let subtitle = subtitleText {
                        Text(subtitle)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                    }
                    
                    if let location = item.location?.shortAddress ?? item.address {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Text(location)
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .lineLimit(1)
                        }
                    }
                    
                    RatingView(
                        rating: item.averageRating,
                        ratingCount: item.ratingCount
                    )
                    .padding(.top, Theme.Spacing.xxxs)
                    
                    Spacer(minLength: 0)
                    
                    footerRow
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var thumbnailView: some View {
        ZStack(alignment: .topLeading) {
            // Main image
            Group {
                if let firstImage = item.thumbnails.first ?? item.images.first {
                    // Replace with your AsyncImage implementation
                    Rectangle()
                        .fill(Theme.Colors.surface)
                        .overlay(
                            Text("Image")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        )
                        .overlay(
                            Text(firstImage)
                                .font(Theme.Typography.caption2)
                                .foregroundColor(.clear) // Placeholder for actual image URL
                        )
                } else {
                    // Placeholder image
                    ZStack {
                        Rectangle()
                            .fill(Theme.Colors.surface)
                        
                        VStack(spacing: 4) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.title3)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Text("No photos")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
            }
            
            // Badges
            VStack(alignment: .leading, spacing: 4) {
                if item.isFeatured {
                    badge(text: "Featured", systemImage: "sparkles")
                } else if isDraft {
                    badge(text: "Draft", systemImage: "doc.badge.ellipsis")
                }
                
                if item.isPremium {
                    badge(text: "Premium", systemImage: "crown.fill")
                }
            }
            .padding(6)
        }
    }
    
    private var headerRow: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(isCompact ? Theme.Typography.subheadline : Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.text)
                    .lineLimit(2)
                
                if let category = item.category?.name {
                    Text(category)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            pricePill
        }
    }
    
    private var footerRow: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if item.isVerified {
                footerChip(
                    text: "Verified",
                    systemImage: "checkmark.seal.fill",
                    color: Theme.Colors.success
                )
            }
            
            if item.isDeliveryAvailable {
                footerChip(
                    text: "Delivery",
                    systemImage: "bicycle",
                    color: Theme.Colors.info
                )
            }
            
            if item.deposit > 0 {
                footerChip(
                    text: "Deposit ₹\(Int(item.deposit))",
                    systemImage: "shield.checkerboard",
                    color: Theme.Colors.primary
                )
            }
            
            Spacer()
            
            if item.bookingCount > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("\(item.bookingCount) rentals")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
        .padding(.top, Theme.Spacing.xs)
    }
    
    private func badge(text: String, systemImage: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.caption2)
            Text(text)
                .font(Theme.Typography.caption2)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.Colors.primary.opacity(0.9))
        .foregroundColor(.white)
        .clipShape(Capsule())
    }
    
    private var pricePill: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("₹\(Int(item.pricePerDay)) / day")
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.primary)
            
            if let pricePerWeek = item.pricePerWeek {
                Text("₹\(Int(pricePerWeek)) / week")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Theme.Colors.primary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular))
    }
    
    private func footerChip(
        text: String,
        systemImage: String,
        color: Color
    ) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.caption2)
            Text(text)
                .font(Theme.Typography.caption2)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.08))
        .foregroundColor(color)
        .clipShape(Capsule())
    }
    
    private var subtitleText: String? {
        if let condition = item.condition {
            return condition.displayName
        }
        return nil
    }
}

// MARK: - Preview

#Preview("Listing Preview - Draft") {
    ListingPreviewWrapper(
        item: MockData.camera,
        isDraft: true
    )
}

#Preview("Listing Preview - Published") {
    ListingPreviewWrapper(
        item: MockData.ps5,
        isDraft: false
    )
}

private struct ListingPreviewWrapper: View {
    let item: Item
    var isDraft: Bool = false
    
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ListingPreviewView(item: item, isDraft: isDraft)
            
            Spacer()
        }
        .padding()
        .background(Theme.Colors.background)
    }
}

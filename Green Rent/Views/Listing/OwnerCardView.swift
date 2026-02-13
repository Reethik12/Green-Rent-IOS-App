//
//  OwnerCardView.swift
//  GreenRent
//
//  Reusable card for showing owner / host info
//

import SwiftUI

struct OwnerCardView: View {
    
    // MARK: - Props
    
    let owner: User
    var showActions: Bool = true
    var onViewProfile: (() -> Void)?
    var onMessage: (() -> Void)?
    
    // MARK: - Body
    
    var body: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                headerSection
                if let bio = owner.bio, !bio.isEmpty {
                    bioSection(bio)
                }
                statsSection
                if showActions {
                    actionsSection
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        HStack(spacing: Theme.Spacing.md) {
            avatarView
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(owner.name)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                        .lineLimit(1)
                    
                    ForEach(owner.badges, id: \.text) { badge in
                        Image(systemName: badge.icon)
                            .font(.caption2)
                            .foregroundColor(badge.color)
                    }
                }
                
                if owner.ratingCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(Theme.Colors.ratingFilled)
                        
                        Text(String(format: "%.1f", owner.rating))
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.text)
                        
                        Text("(\(owner.ratingCount) reviews)")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                } else {
                    Text("No ratings yet")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                HStack(spacing: 6) {
                    if let location = owner.locationString {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.caption2)
                                .foregroundColor(Theme.Colors.primary)
                            Text(location)
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                                .lineLimit(1)
                        }
                    }
                    
                    if !owner.memberSinceString.isEmpty {
                        Circle()
                            .frame(width: 3, height: 3)
                            .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
                        
                        Text("Member for \(owner.memberSinceString)")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private func bioSection(_ bio: String) -> some View {
        Text(bio)
            .font(Theme.Typography.caption)
            .foregroundColor(Theme.Colors.textSecondary)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
    }
    
    private var statsSection: some View {
        HStack(spacing: Theme.Spacing.lg) {
            statColumn(
                value: "\(owner.itemsListed)",
                label: "Items listed"
            )
            statColumn(
                value: "\(owner.completedBookings)",
                label: "Completed rentals"
            )
            statColumn(
                value: "\(owner.trustScore)",
                label: "Trust score"
            )
        }
    }
    
    private var actionsSection: some View {
        HStack(spacing: Theme.Spacing.sm) {
            GRButton(
                style: .secondarySm,
                title: "View profile"
            ) {
                onViewProfile?()
            }
            
            GRButton(
                style: .outlineSm,
                title: "Message"
            ) {
                onMessage?()
            }
        }
    }
    
    // MARK: - Subviews
    
    private var avatarView: some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.surfaceSecondary)
                .frame(width: 52, height: 52)
            
            if owner.hasAvatar {
                // In real app, replace with AsyncImage
                Text(owner.initials)
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.primary)
            } else {
                Text(owner.initials)
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.primary)
            }
        }
    }
    
    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.Typography.body)
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.text)
            
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("Owner Card") {
    VStack(spacing: Theme.Spacing.md) {
        OwnerCardView(owner: User.mock)
        OwnerCardView(owner: User.mockPremium, showActions: false)
    }
    .padding()
    .background(Theme.Colors.background)
}

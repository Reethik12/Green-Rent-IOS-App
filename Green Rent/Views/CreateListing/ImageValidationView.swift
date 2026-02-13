//
//  ImageValidatonView.swift
//  GreenRent
//
//  Visual checklist to validate listing photos
//

import SwiftUI

struct ImageValidatonView: View {
    
    // MARK: - Props
    
    let imagesCount: Int
    let minImages: Int
    let recommendedImages: Int
    
    // Optional: show as blocking error or just info
    let isCritical: Bool
    
    // MARK: - Init
    
    init(
        imagesCount: Int,
        minImages: Int = 3,
        recommendedImages: Int = 5,
        isCritical: Bool = true
    ) {
        self.imagesCount = imagesCount
        self.minImages = minImages
        self.recommendedImages = recommendedImages
        self.isCritical = isCritical
    }
    
    // MARK: - Derived state
    
    private var hasMinimumImages: Bool {
        imagesCount >= minImages
    }
    
    private var hasRecommendedImages: Bool {
        imagesCount >= recommendedImages
    }
    
    private var statusTitle: String {
        if hasRecommendedImages {
            return "Great photos!"
        } else if hasMinimumImages {
            return "Good start"
        } else {
            return "Add more photos"
        }
    }
    
    private var statusSubtitle: String {
        if hasRecommendedImages {
            return "Your listing will look attractive to renters."
        } else if hasMinimumImages {
            return "Add a few more photos to get more bookings."
        } else {
            return "Listings with more photos get more views and trust."
        }
    }
    
    private var statusIcon: String {
        if hasRecommendedImages {
            return "checkmark.seal.fill"
        } else if hasMinimumImages {
            return "exclamationmark.circle"
        } else {
            return "photo.on.rectangle.angled"
        }
    }
    
    private var statusColor: Color {
        if hasRecommendedImages {
            return Theme.Colors.success
        } else if hasMinimumImages {
            return Theme.Colors.warning
        } else {
            return isCritical ? Theme.Colors.error : Theme.Colors.warning
        }
    }
    
    private var rules: [ImageRule] {
        [
            ImageRule(
                title: "Minimum \(minImages) photos",
                subtitle: "Show the item clearly from different angles.",
                isSatisfied: hasMinimumImages
            ),
            ImageRule(
                title: "\(recommendedImages)+ photos recommended",
                subtitle: "More photos increase trust and bookings.",
                isSatisfied: hasRecommendedImages
            ),
            ImageRule(
                title: "Bright and clear",
                subtitle: "Use good lighting and avoid blurry photos.",
                // We can’t detect quality, so only depend on having some photos
                isSatisfied: imagesCount >= 1
            ),
            ImageRule(
                title: "Show important details",
                subtitle: "Include close-ups of buttons, screens, labels, or wear.",
                isSatisfied: imagesCount >= 2
            )
        ]
    }
    
    // MARK: - Body
    
    var body: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                
                // Header status row
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(statusColor.opacity(0.12))
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: statusIcon)
                            .font(.subheadline)
                            .foregroundColor(statusColor)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(statusTitle)
                            .font(Theme.Typography.subheadline)
                            .foregroundColor(Theme.Colors.text)
                        
                        Text(statusSubtitle)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(imagesCount)")
                            .font(Theme.Typography.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.Colors.text)
                        
                        Text("photos")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                // Progress bar
                progressView
                
                // Rules list
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(rules) { rule in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Image(systemName: rule.isSatisfied ? "checkmark.circle.fill" : "circle")
                                .font(.footnote)
                                .foregroundColor(rule.isSatisfied ? Theme.Colors.success : Theme.Colors.textSecondary)
                                .padding(.top, 1)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rule.title)
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.Colors.text)
                                
                                Text(rule.subtitle)
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var progressView: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            GeometryReader { geometry in
                let width = geometry.size.width
                let ratio = min(1.0, max(0.0, Double(imagesCount) / Double(recommendedImages)))
                let filledWidth = width * ratio
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                        .fill(Theme.Colors.surfaceBorder)
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                        .fill(statusColor)
                        .frame(width: filledWidth, height: 6)
                        .animation(.easeOut(duration: 0.25), value: filledWidth)
                }
            }
            .frame(height: 6)
            
            HStack {
                Text("Photos quality checklist")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Spacer()
                
                Text("\(min(imagesCount, recommendedImages))/\(recommendedImages) goal")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
}

// MARK: - Helper Model

private struct ImageRule: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let isSatisfied: Bool
}

// MARK: - Preview

#Preview("Image Validation - Empty") {
    ImageValidatonPreviewWrapper(imagesCount: 0)
}

#Preview("Image Validation - Minimum") {
    ImageValidatonPreviewWrapper(imagesCount: 3)
}

#Preview("Image Validation - Recommended") {
    ImageValidatonPreviewWrapper(imagesCount: 7)
}

private struct ImageValidatonPreviewWrapper: View {
    let imagesCount: Int
    
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ImageValidatonView(
                imagesCount: imagesCount,
                minImages: 3,
                recommendedImages: 6
            )
            
            Spacer()
        }
        .padding()
        .background(Theme.Colors.background)
    }
}

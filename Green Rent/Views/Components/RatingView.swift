//
//  RatingView.swift
//  GreenRent
//
//  Rating list + summary for items / users
//

import SwiftUI

struct RatingView: View {
    
    // MARK: - Inputs
    
    let title: String
    let ratings: [Rating]
    let summary: RatingSummary
    var onWriteReview: (() -> Void)? = nil
    
    // MARK: - State
    
    @State private var selectedFilter: RatingFilter = .all
    @State private var sortByNewest = true
    
    // MARK: - Computed
    
    private var filteredRatings: [Rating] {
        let filtered = ratings.filter { selectedFilter.matches($0) }
        
        return filtered.sorted { lhs, rhs in
            if sortByNewest {
                return lhs.createdAt > rhs.createdAt
            } else {
                return lhs.createdAt < rhs.createdAt
            }
        }
    }
    
    private var hasRatings: Bool {
        !ratings.isEmpty
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            header
            
            if hasRatings {
                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        summaryHeader
                            .padding(.top, Theme.Spacing.md)
                        
                        filterBar
                            .padding(.horizontal, Theme.Spacing.md)
                        
                        sortToggle
                            .padding(.horizontal, Theme.Spacing.md)
                        
                        VStack(spacing: Theme.Spacing.sm) {
                            ForEach(filteredRatings, id: \.id) { rating in
                                RatingCellView(rating: rating)
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.lg)
                    }
                }
            } else {
                emptyState
            }
        }
        .background(Theme.Colors.background.ignoresSafeArea())
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            Text(title)
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.text)
            
            Spacer()
            
            if let onWriteReview = onWriteReview {
                GRButton(
                    title: "Write a review",
                    style: .secondarySmall,
                    icon: "square.and.pencil"
                ) {
                    onWriteReview()
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Summary
    
    private var summaryHeader: some View {
        GRCard {
            VStack(spacing: Theme.Spacing.md) {
                HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(summary.formattedAverage)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.text)
                        
                        HStack(spacing: 2) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(round(summary.averageRating)) ? "star.fill" : "star")
                                    .font(.caption)
                                    .foregroundColor(
                                        index < Int(round(summary.averageRating))
                                        ? Theme.Colors.ratingFilled
                                        : Theme.Colors.ratingEmpty
                                    )
                            }
                        }
                        
                        Text("\(summary.totalRatings) rating\(summary.totalRatings == 1 ? "" : "s")")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        ForEach(summary.distribution, id: \.stars) { entry in
                            RatingDistributionRow(
                                stars: entry.stars,
                                count: entry.count,
                                percentage: entry.percentage
                            )
                        }
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
    }
    
    // MARK: - Filters
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(RatingFilter.allCases, id: \.self) { filter in
                    let isSelected = filter == selectedFilter
                    
                    Button {
                        selectedFilter = filter
                    } label: {
                        HStack(spacing: 4) {
                            Text(filter.rawValue)
                                .font(Theme.Typography.caption)
                            
                            if filter == .verified {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.caption2)
                            } else if filter == .withImages {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.caption2)
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(
                            isSelected
                            ? Theme.Colors.primary.opacity(0.15)
                            : Theme.Colors.surface
                        )
                        .foregroundColor(
                            isSelected
                            ? Theme.Colors.primary
                            : Theme.Colors.textSecondary
                        )
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
            }
            .padding(.vertical, Theme.Spacing.sm)
        }
    }
    
    private var sortToggle: some View {
        HStack {
            Spacer()
            
            Button {
                sortByNewest.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: sortByNewest ? "arrow.down.to.line.compact" : "arrow.up.to.line.compact")
                        .font(.caption)
                    Text(sortByNewest ? "Newest first" : "Oldest first")
                        .font(Theme.Typography.caption)
                }
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.surface)
                .foregroundColor(Theme.Colors.textSecondary)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
            }
        }
        .padding(.bottom, Theme.Spacing.sm)
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer()
            
            Image(systemName: "star")
                .font(.system(size: 40))
                .foregroundColor(Theme.Colors.ratingEmpty)
            
            Text("No reviews yet")
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.text)
            
            Text("Once people start renting, their feedback will appear here.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.lg)
            
            if let onWriteReview = onWriteReview {
                GRButton(
                    title: "Be the first to review",
                    style: .primarySmall
                ) {
                    onWriteReview()
                }
                .padding(.top, Theme.Spacing.sm)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
    }
}

// MARK: - Rating Cell

struct RatingCellView: View {
    let rating: Rating
    
    var body: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                header
                starsRow
                
                if let comment = rating.displayComment {
                    Text(comment)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                if let positivePoints = rating.positivePoints, !positivePoints.isEmpty {
                    tagRow(
                        title: "What went well",
                        icon: "hand.thumbsup",
                        color: Theme.Colors.success,
                        tags: positivePoints
                    )
                }
                
                if let negativePoints = rating.negativePoints, !negativePoints.isEmpty {
                    tagRow(
                        title: "Can be improved",
                        icon: "hand.thumbsdown",
                        color: Theme.Colors.error,
                        tags: negativePoints
                    )
                }
                
                if rating.hasOwnerResponse, let response = rating.ownerResponse {
                    ownerResponseView(response: response)
                }
                
                footer
            }
        }
    }
    
    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Circle()
                .fill(Theme.Colors.surfaceBorder)
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Reviewer")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                HStack(spacing: 4) {
                    Text(rating.formattedDate)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    if rating.isVerifiedRental {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption2)
                            .foregroundColor(Theme.Colors.success)
                        Text("Verified rental")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.success)
                    }
                }
            }
            
            Spacer()
        }
    }
    
    private var starsRow: some View {
        HStack(spacing: 4) {
            ForEach(rating.starArray.indices, id: \.self) { index in
                Image(systemName: rating.starArray[index] ? "star.fill" : "star")
                    .font(.caption)
                    .foregroundColor(
                        rating.starArray[index]
                        ? Theme.Colors.ratingFilled
                        : Theme.Colors.ratingEmpty
                    )
            }
            
            Text(rating.ratingText)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.leading, 4)
        }
    }
    
    @ViewBuilder
    private func tagRow(
        title: String,
        icon: String,
        color: Color,
        tags: [String]
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundColor(color)
                Text(title)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            FlexibleTagView(
                tags: tags,
                color: color
            )
        }
    }
    
    @ViewBuilder
    private func ownerResponseView(response: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "person.crop.circle.badge.checkmark")
                    .font(.caption2)
                    .foregroundColor(Theme.Colors.primary)
                Text("Owner response")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.primary)
            }
            
            Text(response)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.text)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.primary.opacity(0.04))
        .cornerRadius(Theme.Layout.cornerRadiusSM)
    }
    
    private var footer: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if rating.helpfulCount > 0 || rating.notHelpfulCount > 0 {
                Text("\(rating.helpfulCount) found this helpful")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            if rating.isHelpful {
                Spacer()
                Image(systemName: "hand.thumbsup.fill")
                    .font(.caption2)
                    .foregroundColor(Theme.Colors.success)
                Text("Helpful review")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.success)
            }
        }
        .padding(.top, Theme.Spacing.xs)
    }
}

// MARK: - Distribution Row

struct RatingDistributionRow: View {
    let stars: Int
    let count: Int
    let percentage: Double
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 2) {
                Text("\(stars)")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundColor(Theme.Colors.ratingFilled)
            }
            .frame(width: 44, alignment: .leading)
            
            GeometryReader { geometry in
                let totalWidth = geometry.size.width
                let filledWidth = totalWidth * CGFloat(percentage / 100)
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Colors.surfaceBorder.opacity(0.6))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Colors.ratingFilled.opacity(0.9))
                        .frame(width: max(filledWidth, percentage > 0 ? 4 : 0))
                }
            }
            .frame(height: 6)
            
            Text("\(count)")
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
                .frame(width: 30, alignment: .trailing)
        }
        .frame(height: 16)
    }
}

// MARK: - Flexible Tag View

private struct FlexibleTagView: View {
    let tags: [String]
    let color: Color
    
    var body: some View {
        FlexibleView(
            data: tags,
            spacing: Theme.Spacing.xs,
            alignment: .leading
        ) { tag in
            Text(tag)
                .font(Theme.Typography.caption2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(color.opacity(0.08))
                .foregroundColor(color)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
        }
    }
}

// MARK: - Generic Flexible Layout

struct FlexibleView<Data: Collection, Content: View>: View where Data.Element: Hashable {
    let data: Data
    let spacing: CGFloat
    let alignment: HorizontalAlignment
    let content: (Data.Element) -> Content
    
    init(
        data: Data,
        spacing: CGFloat,
        alignment: HorizontalAlignment,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.data = data
        self.spacing = spacing
        self.alignment = alignment
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: alignment, spacing: spacing) {
            ForEach(generateRows(), id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(row, id: \.self) { element in
                        content(element)
                    }
                }
            }
        }
    }
    
    private func generateRows() -> [[Data.Element]] {
        var rows: [[Data.Element]] = [[]]
        var currentRowWidth: CGFloat = 0
        
        let screenWidth = UIScreen.main.bounds.width
        let maxWidth = screenWidth - (Theme.Spacing.md * 2)
        
        for element in data {
            let elementWidth: CGFloat = estimateWidth(for: element)
            
            if currentRowWidth + elementWidth + spacing > maxWidth {
                rows.append([element])
                currentRowWidth = elementWidth
            } else {
                rows[rows.count - 1].append(element)
                currentRowWidth += elementWidth + spacing
            }
        }
        
        return rows
    }
    
    private func estimateWidth(for element: Data.Element) -> CGFloat {
        let label = UILabel()
        label.text = "\(element)"
        label.font = UIFont.systemFont(ofSize: 12)
        label.sizeToFit()
        return label.frame.width + 16
    }
}

// MARK: - Previews

#Preview("Item Ratings") {
    let ratings = MockData.ratings
    let summary = RatingSummary.calculate(from: ratings)
    
    return NavigationStack {
        RatingView(
            title: "Item reviews",
            ratings: ratings,
            summary: summary,
            onWriteReview: {}
        )
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.inline)
    }
}

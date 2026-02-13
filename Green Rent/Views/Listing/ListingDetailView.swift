//
//  ListingDetailView.swift
//  GreenRent
//
//  Detailed view for a single item listing
//

import SwiftUI
import MapKit

struct ListingDetailView: View {
    
    // MARK: - Init
    
    @StateObject private var viewModel: ListingDetailViewModel
    @StateObject private var bookingViewModel = BookingViewModel()
    
    @State private var showBookingSheet = false
    @State private var showFullDescription = false
    @State private var showShareSheet = false
    
    init(item: Item) {
        _viewModel = StateObject(wrappedValue: ListingDetailViewModel(item: item))
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    headerImagesSection
                    mainInfoSection
                    priceSection
                    descriptionSection
                    detailsSection
                    locationSection
                    ownerSection
                    statsSection
                }
                .padding(.bottom, 80) // space for bottom bar
            }
            
            bottomBar
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.Colors.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            toolbarContent
        }
        .sheet(isPresented: $showBookingSheet) {
            BookingView(item: viewModel.item)
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityViewController(activityItems: [viewModel.shareMessage])
        }
        .alert(isPresented: Binding<Bool>(
            get: { viewModel.error != nil },
            set: { _ in viewModel.error = nil }
        )) {
            Alert(
                title: Text("Something went wrong"),
                message: Text(viewModel.error ?? "Unknown error"),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    // MARK: - Sections
    
    private var headerImagesSection: some View {
        ZStack(alignment: .topTrailing) {
            ImageCarouselView(images: viewModel.item.images)
            
            VStack(alignment: .trailing, spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.sm) {
                    if viewModel.item.isVerified {
                        Label("Verified", systemImage: "checkmark.seal.fill")
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }
                    
                    Button {
                        withAnimation(.spring) {
                            viewModel.toggleFavorite()
                        }
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .font(.title3)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding(Theme.Spacing.md)
                
                Spacer()
            }
        }
    }
    
    private var mainInfoSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(viewModel.item.title)
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.Colors.text)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: Theme.Spacing.sm) {
                if viewModel.item.ratingCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.ratingFilled)
                        
                        Text(String(format: "%.1f", viewModel.item.averageRating))
                            .font(Theme.Typography.caption)
                        
                        Text("(\(viewModel.item.ratingCount))")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                } else {
                    Text("No ratings yet")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if let category = viewModel.item.category {
                    Circle()
                        .frame(width: 3, height: 3)
                        .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
                    
                    Text(category.name)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            if let location = viewModel.item.location {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                        .foregroundColor(Theme.Colors.primary)
                    
                    Text(location.shortAddress)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    private var priceSection: some View {
        GRCard {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("₹\(Int(viewModel.item.pricePerDay))")
                            .font(Theme.Typography.title3)
                        
                        Text("/ day")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 8) {
                        if let week = viewModel.item.pricePerWeek {
                            Text("₹\(Int(week))/week")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        
                        if let month = viewModel.item.pricePerMonth {
                            Circle()
                                .frame(width: 3, height: 3)
                                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
                            
                            Text("₹\(Int(month))/month")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if let deposit = viewModel.item.deposit, deposit > 0 {
                        Text("Refundable deposit")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Text("₹\(Int(deposit))")
                            .font(Theme.Typography.body)
                    }
                    
                    if viewModel.item.isPremium {
                        Label("Premium listing", systemImage: "sparkles")
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Theme.Colors.primary.opacity(0.08))
                            .foregroundColor(Theme.Colors.primary)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }
    
    private var descriptionSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Description")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                if !viewModel.item.description.isEmpty {
                    Text(viewModel.item.description)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(showFullDescription ? nil : 4)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if viewModel.item.description.count > 180 {
                        Button {
                            withAnimation(.easeInOut) {
                                showFullDescription.toggle()
                            }
                        } label: {
                            Text(showFullDescription ? "Show less" : "Read more")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.primary)
                        }
                    }
                } else {
                    Text("No description provided.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if !viewModel.item.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.Spacing.xs) {
                            ForEach(viewModel.item.tags, id: \.self) { tag in
                                Text(tag.capitalized)
                                    .font(Theme.Typography.caption2)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Theme.Colors.chipBackground)
                                    .foregroundColor(Theme.Colors.chipText)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.top, Theme.Spacing.xs)
                }
            }
        }
    }
    
    private var detailsSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Details")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HStack {
                        detailRow(label: "Condition", value: viewModel.item.condition.displayName)
                        Spacer()
                        detailRow(label: "Min days", value: "\(viewModel.item.minRentalDays)")
                        Spacer()
                        detailRow(label: "Max days", value: "\(viewModel.item.maxRentalDays)")
                    }
                    
                    if let specs = viewModel.item.specifications, !specs.isEmpty {
                        Divider()
                            .padding(.vertical, Theme.Spacing.xs)
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            ForEach(specs.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                                HStack(alignment: .firstTextBaseline) {
                                    Text(key)
                                        .font(Theme.Typography.caption2)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                        .frame(width: 120, alignment: .leading)
                                    
                                    Text(value)
                                        .font(Theme.Typography.caption)
                                        .foregroundColor(Theme.Colors.text)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
            Text(value)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
        }
    }
    
    private var locationSection: some View {
        guard let location = viewModel.item.location else {
            return AnyView(EmptyView())
        }
        
        return AnyView(
            GRCard {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Location")
                        .font(Theme.Typography.subheadline)
                        .foregroundColor(Theme.Colors.text)
                    
                    Text(viewModel.item.address ?? location.fullAddress)
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    MapSnapshotView(location: location)
                        .frame(height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusMD, style: .continuous))
                }
            }
        )
    }
    
    private var ownerSection: some View {
        guard let owner = viewModel.item.owner else {
            return AnyView(EmptyView())
        }
        
        return AnyView(
            GRCard {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HStack(spacing: Theme.Spacing.md) {
                        ZStack {
                            Circle()
                                .fill(Theme.Colors.surfaceSecondary)
                                .frame(width: 52, height: 52)
                            
                            Text(owner.initials)
                                .font(Theme.Typography.subheadline)
                                .foregroundColor(Theme.Colors.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(owner.name)
                                .font(Theme.Typography.body)
                            
                            if owner.ratingCount > 0 {
                                HStack(spacing: 4) {
                                    Image(systemName: "star.fill")
                                        .font(.caption2)
                                        .foregroundColor(Theme.Colors.ratingFilled)
                                    Text(String(format: "%.1f", owner.rating))
                                        .font(Theme.Typography.caption)
                                    Text("• \(owner.completedBookings) rentals")
                                        .font(Theme.Typography.caption2)
                                        .foregroundColor(Theme.Colors.textSecondary)
                                }
                            } else {
                                Text("New owner")
                                    .font(Theme.Typography.caption2)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        
                        Spacer()
                        
                        GRButton(style: .secondarySm, title: "View profile") {
                            // Navigation can be handled by parent
                        }
                    }
                    
                    if let bio = owner.bio, !bio.isEmpty {
                        Text(bio)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: Theme.Spacing.sm) {
                        if owner.isVerified {
                            Label("Verified", systemImage: "checkmark.seal.fill")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.success)
                        }
                        
                        if owner.isPremium {
                            Label("Premium host", systemImage: "crown.fill")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Color.premiumBadge)
                        }
                    }
                }
            }
        )
    }
    
    private var statsSection: some View {
        GRCard {
            HStack(spacing: Theme.Spacing.lg) {
                statColumn(title: "Views", value: "\(viewModel.item.viewCount)")
                statColumn(title: "Bookings", value: "\(viewModel.item.bookingCount)")
                statColumn(title: "Favourites", value: "\(viewModel.item.favoriteCount)")
            }
        }
    }
    
    private func statColumn(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
            Text(title)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Bottom Bar
    
    private var bottomBar: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Theme.Colors.border)
            
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("From")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text("₹\(Int(viewModel.item.pricePerDay))/day")
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.text)
                }
                
                Spacer()
                
                GRButton(style: .primaryLg, title: "Request to book") {
                    bookingViewModel.initializeBooking(item: viewModel.item)
                    showBookingSheet = true
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.Colors.background.ignoresSafeArea(edges: .bottom))
        }
    }
    
    // MARK: - Toolbar
    
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .navigationBarTrailing) {
            Button {
                showShareSheet = true
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            
            Button {
                withAnimation(.spring) {
                    viewModel.toggleFavorite()
                }
            } label: {
                Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
            }
        }
    }
}

// MARK: - Map Snapshot

private struct MapSnapshotView: View {
    let location: Location
    
    var body: some View {
        Map(
            initialPosition: .region(location.region)
        )
        .disabled(true)
    }
}

// MARK: - Share Helper

struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) { }
}

// MARK: - Preview

#Preview("Listing Detail") {
    NavigationStack {
        ListingDetailView(item: MockData.camera)
    }
}

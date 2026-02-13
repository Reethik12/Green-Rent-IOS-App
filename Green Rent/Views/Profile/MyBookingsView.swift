//
//  MyBookingsView.swift
//  GreenRent
//
//  List of user bookings (active, upcoming, past)
//

import SwiftUI

struct MyBookingsView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var bookingVM: BookingViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var isInitialLoad = true
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header
                    
                    if let error = bookingVM.error {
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
                                        await bookingVM.loadBookings(refresh: true)
                                    }
                                }
                            }
                            .padding()
                        }
                    } else if bookingVM.bookings.isEmpty && !bookingVM.isLoading {
                        emptyState
                    } else {
                        content
                    }
                }
                
                if bookingVM.isLoading && isInitialLoad {
                    LoadingView(message: "Loading your bookings…")
                }
            }
            .task {
                if isInitialLoad {
                    await bookingVM.loadBookings(refresh: false)
                    isInitialLoad = false
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // MARK: - Sections
    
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
                
                Text("My Bookings")
                    .font(Theme.Typography.headline)
                
                Spacer()
                
                // Placeholder for alignment
                Color.clear
                    .frame(width: 32, height: 32)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.lg)
            
            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(BookingFilter.allCases, id: \.self) { filter in
                        filterChip(for: filter)
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.sm)
            }
        }
        .background(Theme.Colors.background)
    }
    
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
                    ForEach(bookingVM.filteredBookings) { booking in
                        NavigationLink {
                            BookingView(booking: booking)
                                .environmentObject(bookingVM)
                        } label: {
                            bookingCard(booking)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if bookingVM.filteredBookings.isEmpty {
                        emptyFilterState
                            .padding(.top, Theme.Spacing.xl)
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
            }
            .refreshable {
                await bookingVM.loadBookings(refresh: true)
            }
        }
    }
    
    // MARK: - Filter Chip
    
    private func filterChip(for filter: BookingFilter) -> some View {
        let isSelected = bookingVM.selectedFilter == filter
        
        return Button {
            bookingVM.selectedFilter = filter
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
        let stats = bookingVM.statistics
        
        return GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Booking Summary")
                            .font(Theme.Typography.subheadline)
                        
                        Text("\(stats.totalBookings) total bookings")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text(stats.formattedTotalSpent)
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.primary)
                }
                
                HStack(spacing: Theme.Spacing.lg) {
                    statPill(
                        icon: "play.circle.fill",
                        label: "Active",
                        value: stats.activeBookings,
                        color: Theme.Colors.info
                    )
                    
                    statPill(
                        icon: "checkmark.circle.fill",
                        label: "Completed",
                        value: stats.completedBookings,
                        color: Theme.Colors.success
                    )
                    
                    statPill(
                        icon: "xmark.circle.fill",
                        label: "Cancelled",
                        value: stats.cancelledBookings,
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
    
    // MARK: - Booking Card
    
    private func bookingCard(_ booking: Booking) -> some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    // Thumbnail placeholder
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                        .fill(Theme.Colors.surfaceSecondary)
                        .frame(width: 56, height: 56)
                        .overlay(
                            Image(systemName: "shippingbox.fill")
                                .font(.title3)
                                .foregroundColor(Theme.Colors.primary.opacity(0.8))
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(booking.item?.title ?? "Unknown item")
                            .font(Theme.Typography.body)
                            .lineLimit(2)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Text("\(booking.startDate.formatted("dd MMM")) - \(booking.endDate.formatted("dd MMM"))")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Text("·")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                            
                            Text("\(booking.rentalDays) day\(booking.rentalDays > 1 ? "s" : "")")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Spacer()
                    
                    statusBadge(for: booking)
                }
                
                HStack {
                    Text("Total paid")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Spacer()
                    
                    Text("₹\(Int(booking.finalAmount))")
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                }
                
                if let location = booking.item?.location?.shortAddress {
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
    }
    
    private func statusBadge(for booking: Booking) -> some View {
        let (text, color, icon) = statusInfo(for: booking)
        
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
    
    private func statusInfo(for booking: Booking) -> (String, Color, String) {
        switch booking.status {
        case .pendingPayment:
            return ("Pending payment", Theme.Colors.warning, "clock.fill")
        case .confirmed:
            return ("Confirmed", Theme.Colors.info, "checkmark.circle.fill")
        case .active:
            return ("Active", Theme.Colors.primary, "play.circle.fill")
        case .completed:
            return ("Completed", Theme.Colors.success, "checkmark.seal.fill")
        case .cancelled:
            return ("Cancelled", Theme.Colors.error, "xmark.circle.fill")
        case .disputed:
            return ("In dispute", Theme.Colors.error, "exclamationmark.triangle.fill")
        @unknown default:
            return ("Unknown", Theme.Colors.textSecondary, "questionmark.circle.fill")
        }
    }
    
    // MARK: - Empty States
    
    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer()
            
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 42))
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
            
            Text("No bookings yet")
                .font(Theme.Typography.subheadline)
            
            Text("When you rent an item on GreenRent, your bookings will appear here.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyFilterState: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.title2)
                .foregroundColor(Theme.Colors.textSecondary.opacity(0.6))
            
            Text("No bookings in this filter")
                .font(Theme.Typography.subheadline)
            
            Text("Try switching to another tab to see your other bookings.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("MyBookingsView") {
    MyBookingsView()
        .environmentObject(BookingViewModel.preview)
        .background(Theme.Colors.background)
}

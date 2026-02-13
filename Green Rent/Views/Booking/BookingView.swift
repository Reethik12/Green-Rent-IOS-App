//
//  BookingView.swift
//  GreenRent
//
//  Booking list & management screen for renters/owners
//

import SwiftUI

struct BookingView: View {
    
    // MARK: - Local Mode (as renter / as owner)
    
    private enum BookingRole: String, CaseIterable {
        case renter = "As Renter"
        case owner = "As Owner"
        
        var icon: String {
            switch self {
            case .renter: return "person.crop.circle.badge.clock"
            case .owner:  return "person.2.crop.square.stack"
            }
        }
    }
    
    // MARK: - State
    
    @StateObject private var viewModel: BookingViewModel
    @State private var role: BookingRole = .renter
    
    // Modals
    @State private var showCancelReasonSheet = false
    @State private var cancelReason = ""
    @State private var bookingToCancel: Booking?
    
    // MARK: - Init
    
    init(viewModel: BookingViewModel = BookingViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: Theme.Spacing.md) {
                    header
                    
                    rolePicker
                        .padding(.horizontal, Theme.Spacing.md)
                    
                    statsBar
                        .padding(.horizontal, Theme.Spacing.md)
                    
                    filterBar
                        .padding(.horizontal, Theme.Spacing.md)
                    
                    searchField
                        .padding(.horizontal, Theme.Spacing.md)
                    
                    content
                }
            }
            .navigationTitle("Bookings")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await loadForCurrentRole()
            }
            .onChange(of: role) { _ in
                Task { await loadForCurrentRole() }
            }
            .overlay(alignment: .top) {
                VStack(spacing: 4) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .padding(8)
                            .background(Theme.Colors.surface)
                            .cornerRadius(Theme.Layout.cornerRadiusSM)
                            .padding(.top, 8)
                    }
                    
                    if let error = viewModel.error {
                        banner(text: error, isError: true)
                    }
                    
                    if let message = viewModel.successMessage {
                        banner(text: message, isError: false)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }
            .sheet(isPresented: $viewModel.showPaymentSheet) {
                BookingPaymentSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $showCancelReasonSheet) {
                cancelReasonSheet
            }
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your rentals & lends")
                    .font(Theme.Typography.title2)
                
                Text("Track upcoming, active and past bookings")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            Button {
                Task { await loadForCurrentRole(refresh: true) }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.subheadline)
                    .padding(8)
                    .background(Theme.Colors.surface)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Role Picker
    
    private var rolePicker: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(BookingRole.allCases, id: \.self) { mode in
                Button {
                    role = mode
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: mode.icon)
                            .font(.caption2)
                        Text(mode.rawValue)
                            .font(Theme.Typography.caption)
                    }
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        role == mode
                        ? Theme.Colors.primary.opacity(0.1)
                        : Theme.Colors.surface
                    )
                    .foregroundColor(
                        role == mode
                        ? Theme.Colors.primary
                        : Theme.Colors.textSecondary
                    )
                    .cornerRadius(Theme.Layout.cornerRadiusSM)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Stats Bar
    
    private var statsBar: some View {
        let stats = viewModel.statistics
        
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                statCard(
                    title: "Total",
                    value: "\(stats.totalBookings)",
                    icon: "list.bullet.rectangle"
                )
                statCard(
                    title: "Active",
                    value: "\(stats.activeBookings)",
                    icon: "play.circle"
                )
                statCard(
                    title: "Completed",
                    value: "\(stats.completedBookings)",
                    icon: "checkmark.circle"
                )
                statCard(
                    title: "Cancelled",
                    value: "\(stats.cancelledBookings)",
                    icon: "xmark.circle"
                )
                
                if role == .renter {
                    statCard(
                        title: "Total spent",
                        value: stats.formattedTotalSpent,
                        icon: "indianrupeesign.circle"
                    )
                }
            }
        }
    }
    
    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(Theme.Colors.primary)
                Text(title)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            Text(value)
                .font(Theme.Typography.subheadline)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Filter & Search
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(BookingFilter.allCases, id: \.self) { filter in
                    Button {
                        viewModel.selectedFilter = filter
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: filter.icon)
                                .font(.caption2)
                            Text(filter.rawValue)
                                .font(Theme.Typography.caption2)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            viewModel.selectedFilter == filter
                            ? Theme.Colors.primary.opacity(0.12)
                            : Theme.Colors.surface
                        )
                        .foregroundColor(
                            viewModel.selectedFilter == filter
                            ? Theme.Colors.primary
                            : Theme.Colors.textSecondary
                        )
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var searchField: some View {
        TextField("Search by item name…", text: $viewModel.searchText)
            .themedTextField()
    }
    
    // MARK: - Content
    
    private var content: some View {
        Group {
            if viewModel.filteredBookings.isEmpty {
                emptyState
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.lg)
            } else {
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.sm) {
                        ForEach(viewModel.filteredBookings) { booking in
                            BookingCard(
                                booking: booking,
                                isOwnerView: role == .owner,
                                cancelAction: { booking in
                                    bookingToCancel = booking
                                    cancelReason = ""
                                    showCancelReasonSheet = true
                                },
                                startAction: { booking in
                                    Task { await viewModel.startBooking(booking: booking) }
                                },
                                completeAction: { booking in
                                    Task { await viewModel.completeBooking(booking: booking) }
                                },
                                confirmCODAction: { booking in
                                    Task { await viewModel.confirmCODPayment(booking: booking) }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm)
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.title2)
                .foregroundColor(Theme.Colors.textSecondary)
            Text("No bookings yet")
                .font(Theme.Typography.subheadline)
            Text(role == .renter
                 ? "Start renting items from nearby owners to see them here."
                 : "Your incoming rental requests will appear here when renters book your items.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .padding()
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Cancel Reason Sheet
    
    private var cancelReasonSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Cancel booking")
                    .font(Theme.Typography.headline)
                
                Text("Share a short reason (optional). This helps the other person understand what happened.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                TextField("Type your reason…", text: $cancelReason, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding(Theme.Spacing.sm)
                    .background(Theme.Colors.surfaceSecondary)
                    .cornerRadius(Theme.Layout.cornerRadius)
                
                Spacer()
                
                HStack {
                    Button("Close") {
                        showCancelReasonSheet = false
                        cancelReason = ""
                        bookingToCancel = nil
                    }
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    
                    Spacer()
                    
                    Button("Confirm cancel") {
                        Task {
                            if let booking = bookingToCancel {
                                await viewModel.cancelBooking(
                                    booking: booking,
                                    reason: cancelReason.isEmpty ? "User cancelled booking" : cancelReason
                                )
                            }
                            showCancelReasonSheet = false
                            cancelReason = ""
                            bookingToCancel = nil
                        }
                    }
                    .font(Theme.Typography.body)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Theme.Colors.error)
                    .foregroundColor(.white)
                    .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        showCancelReasonSheet = false
                        cancelReason = ""
                        bookingToCancel = nil
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func loadForCurrentRole(refresh: Bool = false) async {
        switch role {
        case .renter:
            await viewModel.loadBookings(refresh: refresh)
        case .owner:
            await viewModel.loadOwnerBookings()
        }
    }
    
    private func banner(text: String, isError: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "exclamationmark.triangle" : "checkmark.circle")
                .font(.caption)
            Text(text)
                .font(Theme.Typography.caption)
                .lineLimit(2)
            Spacer()
        }
        .padding(8)
        .background(
            (isError ? Theme.Colors.error : Theme.Colors.success)
                .opacity(0.1)
        )
        .foregroundColor(isError ? Theme.Colors.error : Theme.Colors.success)
        .cornerRadius(Theme.Layout.cornerRadiusSM)
        .padding(.top, 8)
    }
}

// MARK: - Booking Card

private struct BookingCard: View {
    let booking: Booking
    let isOwnerView: Bool
    
    let cancelAction: (Booking) -> Void
    let startAction: (Booking) -> Void
    let completeAction: (Booking) -> Void
    let confirmCODAction: (Booking) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            header
            metaRow
            actionRow
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    private var header: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                .fill(Theme.Colors.surfaceSecondary)
                .frame(width: 56, height: 56)
                .overlay {
                    Text(booking.item?.title.prefix(2).uppercased() ?? "GR")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(booking.item?.title ?? "Item unavailable")
                        .font(Theme.Typography.body)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    statusBadge
                }
                
                Text(dateRange)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    private var metaRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Label("₹\(Int(booking.finalAmount))", systemImage: "indianrupeesign.circle")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("•")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("\(booking.rentalDays) day\(booking.rentalDays == 1 ? "" : "s")")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            HStack(spacing: 8) {
                Label(paymentText, systemImage: paymentIcon)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                if let otherParty = otherPartyName {
                    Text("•")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text(otherParty)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    private var actionRow: some View {
        HStack(spacing: 8) {
            if booking.canBeCancelled {
                Button {
                    cancelAction(booking)
                } label: {
                    Text("Cancel")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surfaceSecondary)
                        .foregroundColor(Theme.Colors.error)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            if booking.canBeStarted {
                Button {
                    startAction(booking)
                } label: {
                    Text("Start rental")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.primary.opacity(0.1))
                        .foregroundColor(Theme.Colors.primary)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            if booking.canBeCompleted {
                Button {
                    completeAction(booking)
                } label: {
                    Text("Mark as returned")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.success.opacity(0.1))
                        .foregroundColor(Theme.Colors.success)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            if booking.paymentMethod == .cod,
               booking.paymentStatus != .success,
               isOwnerView {
                Button {
                    confirmCODAction(booking)
                } label: {
                    Text("Confirm payment")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.info.opacity(0.1))
                        .foregroundColor(Theme.Colors.info)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Helpers
    
    private var dateRange: String {
        let start = booking.startDate.formatted("dd MMM")
        let end = booking.endDate.formatted("dd MMM yyyy")
        return "\(start) → \(end)"
    }
    
    private var statusBadge: some View {
        let (label, color) = bookingStatusAppearance(booking.status)
        
        return Text(label)
            .font(Theme.Typography.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.12))
            .foregroundColor(color)
            .cornerRadius(Theme.Layout.cornerRadiusCircular)
    }
    
    private var paymentText: String {
        switch booking.paymentStatus {
        case .success:
            return "Paid • \(booking.paymentMethod.displayName)"
        case .pending:
            return "Payment pending • \(booking.paymentMethod.displayName)"
        case .failed:
            return "Payment failed"
        default:
            return "Payment • \(booking.paymentMethod.displayName)"
        }
    }
    
    private var paymentIcon: String {
        switch booking.paymentMethod {
        case .upi:    return "banknote"
        case .wallet: return "wallet.pass"
        case .cod:    return "banknote.fill"
        default:      return "creditcard"
        }
    }
    
    private var otherPartyName: String? {
        if isOwnerView {
            return booking.renter?.firstName
        } else {
            return booking.owner?.firstName
        }
    }
    
    private func bookingStatusAppearance(_ status: BookingStatus) -> (String, Color) {
        switch status {
        case .pendingPayment:
            return ("Pending payment", Theme.Colors.warning)
        case .confirmed:
            return ("Confirmed", Theme.Colors.info)
        case .active:
            return ("Active", Theme.Colors.primary)
        case .completed:
            return ("Completed", Theme.Colors.success)
        case .cancelled:
            return ("Cancelled", Theme.Colors.textSecondary)
        case .disputed:
            return ("Disputed", Theme.Colors.error)
        default:
            return ("\(status.rawValue)", Theme.Colors.textSecondary)
        }
    }
}

// MARK: - Payment Sheet

struct BookingPaymentSheet: View {
    @ObservedObject var viewModel: BookingViewModel
    
    @State private var selectedUPIApp: String = "Google Pay"
    private let upiApps = ["Google Pay", "PhonePe", "Paytm", "Other UPI"]
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                if let booking = viewModel.selectedBooking {
                    header(for: booking)
                    
                    if viewModel.selectedPaymentMethod == .upi {
                        upiSection
                    } else if viewModel.selectedPaymentMethod == .wallet {
                        walletSection(for: booking)
                    }
                } else {
                    Text("No booking selected for payment.")
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if viewModel.isProcessingPayment {
                    HStack {
                        ProgressView()
                        Text("Processing payment…")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .padding(.bottom, Theme.Spacing.sm)
                }
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        viewModel.showPaymentSheet = false
                    }
                }
            }
        }
    }
    
    private func header(for booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Complete payment")
                .font(Theme.Typography.headline)
            
            Text(booking.item?.title ?? "Item")
                .font(Theme.Typography.subheadline)
            
            Text("Amount: ₹\(Int(booking.finalAmount))")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    private var upiSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Pay with UPI")
                .font(Theme.Typography.subheadline)
            
            Picker("UPI app", selection: $selectedUPIApp) {
                ForEach(upiApps, id: \.self) { app in
                    Text(app).tag(app)
                }
            }
            .pickerStyle(.segmented)
            
            Button {
                Task {
                    await viewModel.processUPIPayment(upiApp: selectedUPIApp)
                }
            } label: {
                HStack {
                    Spacer()
                    Text("Pay with \(selectedUPIApp)")
                        .font(Theme.Typography.body)
                    Spacer()
                }
                .padding(.vertical, 10)
                .background(Theme.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(Theme.Layout.cornerRadius)
            }
            .disabled(viewModel.isProcessingPayment)
        }
    }
    
    private func walletSection(for booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Pay with wallet")
                .font(Theme.Typography.subheadline)
            
            Text("Amount: ₹\(Int(booking.finalAmount))")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
            
            Button {
                Task {
                    await viewModel.processWalletPayment()
                }
            } label: {
                HStack {
                    Spacer()
                    Text("Pay from wallet")
                        .font(Theme.Typography.body)
                    Spacer()
                }
                .padding(.vertical, 10)
                .background(Theme.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(Theme.Layout.cornerRadius)
            }
            .disabled(viewModel.isProcessingPayment)
        }
    }
}

// MARK: - Preview

#if DEBUG
struct BookingView_Previews: PreviewProvider {
    static var previews: some View {
        let vm = BookingViewModel()
        vm.bookings = MockData.bookings
        vm.activeBookings = MockData.activeBookings
        vm.selectedBooking = MockData.bookingActive
        
        return BookingView(viewModel: vm)
            .previewDisplayName("Bookings")
    }
}
#endif

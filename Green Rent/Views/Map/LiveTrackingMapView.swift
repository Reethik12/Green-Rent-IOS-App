//
//  LiveTrackingMapView.swift
//  GreenRent
//
//  Live tracking map for active delivery / pickup bookings
//

import SwiftUI
import MapKit

struct LiveTrackingMapView: View {
    
    // MARK: - Properties
    
    @ObservedObject var bookingViewModel: BookingViewModel
    let booking: Booking
    
    @StateObject private var mapViewModel = MapViewModel()
    
    @State private var showRecenterHint = false
    @State private var isFollowingPartner = true
    
    // Simulated ETA (for demo / mock)
    @State private var estimatedMinutes: Int = 10
    
    // MARK: - Derived Data
    
    private var pickupLocation: Location? {
        booking.pickupLocation ?? booking.item?.location
    }
    
    private var dropoffLocation: Location? {
        booking.renter?.location
    }
    
    private var trackingEnabled: Bool {
        booking.trackingEnabled
    }
    
    // Fake delivery partner annotation for now
    private var deliveryPartnerAnnotation: DeliveryPartnerAnnotation? {
        guard trackingEnabled, let pickup = pickupLocation else { return nil }
        
        // For now, simulate partner near pickup location
        let offset = 0.002
        let coord = CLLocationCoordinate2D(
            latitude: pickup.latitude + offset,
            longitude: pickup.longitude + offset
        )
        
        return DeliveryPartnerAnnotation(
            coordinate: coord,
            name: "Delivery Partner",
            isActive: true,
            eta: estimatedMinutes
        )
    }
    
    // Map annotations for pickup / dropoff
    private var pickupAnnotation: LocationAnnotation? {
        guard let pickupLocation = pickupLocation else { return nil }
        return pickupLocation.makeAnnotation(
            title: "Pickup",
            subtitle: booking.item?.title
        )
    }
    
    private var dropoffAnnotation: LocationAnnotation? {
        guard let dropoffLocation = dropoffLocation else { return nil }
        return dropoffLocation.makeAnnotation(
            title: "Drop-off",
            subtitle: booking.renter?.firstName
        )
    }
    
    // Map region
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(
            latitude: Constants.Location.defaultLocation.latitude,
            longitude: Constants.Location.defaultLocation.longitude
        ),
        latitudinalMeters: 4000,
        longitudinalMeters: 4000
    )
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            mapSection
            
            trackingInfoCard
                .background(Theme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusXL, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 12, y: -2)
        }
        .background(Theme.Colors.background.ignoresSafeArea())
        .onAppear {
            setupInitialRegion()
            startDemoTrackingIfNeeded()
        }
    }
    
    // MARK: - Map Section
    
    private var mapSection: some View {
        ZStack(alignment: .topTrailing) {
            Map(
                coordinateRegion: $region,
                showsUserLocation: true,
                annotationItems: annotationsForMap
            ) { annotation in
                switch annotation.kind {
                case .pickup:
                    MapAnnotation(coordinate: annotation.coordinate) {
                        VStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundColor(Theme.Colors.primary)
                            
                            Text("Pickup")
                                .font(Theme.Typography.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.Colors.surface)
                                .cornerRadius(6)
                        }
                    }
                case .dropoff:
                    MapAnnotation(coordinate: annotation.coordinate) {
                        VStack(spacing: 4) {
                            Image(systemName: "house.circle.fill")
                                .font(.title2)
                                .foregroundColor(Theme.Colors.success)
                            
                            Text("Drop-off")
                                .font(Theme.Typography.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.Colors.surface)
                                .cornerRadius(6)
                        }
                    }
                case .partner:
                    MapAnnotation(coordinate: annotation.coordinate) {
                        DeliveryPartnerMarker(
                            partnerName: annotation.title ?? "Partner",
                            isActive: true,
                            etaMinutes: estimatedMinutes
                        )
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            
            // Recenter button
            VStack(spacing: Theme.Spacing.sm) {
                if showRecenterHint {
                    Text("Tap to follow partner")
                        .font(Theme.Typography.caption2)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surface)
                        .cornerRadius(20)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
                
                Button(action: recenterOnRoute) {
                    Image(systemName: isFollowingPartner ? "location.fill" : "location")
                        .font(.body)
                        .padding(10)
                        .background(Theme.Colors.surface)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                }
                .padding(.trailing, Theme.Spacing.lg)
                .padding(.top, Theme.Spacing.xl)
            }
        }
        .frame(height: 320)
    }
    
    // MARK: - Tracking Info Card
    
    private var trackingInfoCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                // Status indicator
                Circle()
                    .fill(booking.statusColor)
                    .frame(width: 10, height: 10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(bookingStatusTitle)
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                    
                    Text(bookingStatusSubtitle)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if trackingEnabled {
                    Text("Live")
                        .font(Theme.Typography.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.Colors.error.opacity(0.1))
                        .foregroundColor(Theme.Colors.error)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            if trackingEnabled, let eta = deliveryPartnerAnnotation?.eta {
                HStack(spacing: Theme.Spacing.md) {
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text("ETA: \(eta) min")
                            .font(Theme.Typography.caption)
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "location")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(distanceText)
                            .font(Theme.Typography.caption)
                    }
                }
                .foregroundColor(Theme.Colors.textSecondary)
            }
            
            routeInfoSection
            
            HStack(spacing: Theme.Spacing.md) {
                GRButton(
                    title: "Open in Maps",
                    style: .secondary,
                    size: .medium,
                    icon: "map"
                ) {
                    openInMaps()
                }
                
                if trackingEnabled {
                    GRButton(
                        title: "Share Live Location",
                        style: .ghost,
                        size: .medium,
                        icon: "square.and.arrow.up"
                    ) {
                        shareTracking()
                    }
                }
            }
        }
        .padding(Theme.Spacing.lg)
    }
    
    private var routeInfoSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if let pickup = pickupLocation {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "shippingbox.fill")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.primary)
                        .padding(.top, 2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pickup")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(pickup.shortAddress)
                            .font(Theme.Typography.caption)
                    }
                }
            }
            
            if let dropoff = dropoffLocation {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "person.fill")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.success)
                        .padding(.top, 2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Drop-off")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(dropoff.shortAddress)
                            .font(Theme.Typography.caption)
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private var bookingStatusTitle: String {
        switch booking.status {
        case .pendingPayment:
            return "Awaiting Payment"
        case .confirmed:
            return "Booking Confirmed"
        case .active:
            return trackingEnabled ? "On the way" : "Rental In Progress"
        case .completed:
            return "Completed"
        case .cancelled:
            return "Cancelled"
        case .disputed:
            return "Disputed"
        }
    }
    
    private var bookingStatusSubtitle: String {
        if trackingEnabled && booking.status == .active {
            return "Your item is currently on the way"
        }
        return booking.statusDescription
    }
    
    private var distanceText: String {
        guard
            let partner = deliveryPartnerAnnotation,
            let drop = dropoffLocation
        else {
            return "Distance updating..."
        }
        
        let partnerLocation = Location(
            latitude: partner.coordinate.latitude,
            longitude: partner.coordinate.longitude
        )
        
        let km = partnerLocation.distance(to: drop)
        if km < 1 {
            let meters = Int(km * 1000)
            return "\(meters) m away"
        } else {
            return String(format: "%.1f km away", km)
        }
    }
    
    private var annotationsForMap: [TrackingAnnotation] {
        var result: [TrackingAnnotation] = []
        
        if let pickup = pickupAnnotation {
            result.append(
                TrackingAnnotation(
                    coordinate: pickup.coordinate,
                    kind: .pickup,
                    title: pickup.title
                )
            )
        }
        
        if let dropoff = dropoffAnnotation {
            result.append(
                TrackingAnnotation(
                    coordinate: dropoff.coordinate,
                    kind: .dropoff,
                    title: dropoff.title
                )
            )
        }
        
        if let partner = deliveryPartnerAnnotation {
            result.append(
                TrackingAnnotation(
                    coordinate: partner.coordinate,
                    kind: .partner,
                    title: partner.name
                )
            )
        }
        
        return result
    }
    
    private func setupInitialRegion() {
        // Center between pickup & dropoff if both exist
        if let pickup = pickupLocation, let drop = dropoffLocation {
            let bounds = LocationBounds.from(locations: [pickup, drop])
            if let region = bounds?.region {
                self.region = region
            }
        } else if let pickup = pickupLocation {
            region.center = pickup.coordinate
        } else if let userLocation = mapViewModel.userLocation {
            region.center = userLocation.coordinate
        }
    }
    
    private func recenterOnRoute() {
        withAnimation {
            setupInitialRegion()
            isFollowingPartner = true
            showRecenterHint = false
        }
    }
    
    private func startDemoTrackingIfNeeded() {
        guard trackingEnabled else { return }
        
        // Demo / mock ETA countdown to show movement feeling
        if Constants.Demo.enabled {
            Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { timer in
                if estimatedMinutes > 1 {
                    estimatedMinutes -= 1
                } else {
                    timer.invalidate()
                }
            }
        }
    }
    
    private func openInMaps() {
        // Prefer full pickup->drop route, else just pickup
        if let pickup = pickupLocation {
            pickup.mapItem.openInMaps()
        }
    }
    
    private func shareTracking() {
        // In real app, you'd present native share sheet with a deep link
        print("📍 Share tracking tapped for booking \(booking.id)")
    }
}

// MARK: - Tracking Annotation Model

private struct TrackingAnnotation: Identifiable {
    enum Kind {
        case pickup
        case dropoff
        case partner
    }
    
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let kind: Kind
    let title: String?
}

// MARK: - Booking Status Color / Description Helpers

private extension Booking {
    var statusColor: Color {
        switch status {
        case .pendingPayment:
            return Theme.Colors.warning
        case .confirmed:
            return Theme.Colors.info
        case .active:
            return Theme.Colors.success
        case .completed:
            return Theme.Colors.success
        case .cancelled:
            return Theme.Colors.error
        case .disputed:
            return Theme.Colors.error
        }
    }
    
    var statusDescription: String {
        switch status {
        case .pendingPayment:
            return "Complete the payment to confirm your booking"
        case .confirmed:
            return "Your booking is confirmed. Get ready!"
        case .active:
            return "Your rental is currently in progress"
        case .completed:
            return "Your rental has been completed"
        case .cancelled:
            return "This booking was cancelled"
        case .disputed:
            return "This booking is currently under review"
        }
    }
}

// MARK: - Preview

#Preview("Live Tracking Map View") {
    LiveTrackingMapView(
        bookingViewModel: BookingViewModel.preview,
        booking: MockData.bookingActive
    )
    .background(Theme.Colors.background)
}

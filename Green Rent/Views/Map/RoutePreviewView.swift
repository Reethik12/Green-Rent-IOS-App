//
//  RoutePreviewView.swift
//  GreenRent
//
//  Compact route preview between pickup and drop-off locations
//

import SwiftUI
import MapKit

struct RoutePreviewView: View {
    
    // MARK: - Props
    
    let pickupLocation: Location
    let dropoffLocation: Location?
    let isDelivery: Bool
    let title: String
    let subtitle: String?
    
    // MARK: - State
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(
            latitude: Constants.Location.defaultLocation.latitude,
            longitude: Constants.Location.defaultLocation.longitude
        ),
        latitudinalMeters: 3000,
        longitudinalMeters: 3000
    )
    
    // MARK: - Derived
    
    private var annotations: [RouteAnnotation] {
        var items: [RouteAnnotation] = []
        
        items.append(
            RouteAnnotation(
                coordinate: pickupLocation.coordinate,
                kind: .pickup,
                title: "Pickup",
                subtitle: pickupLocation.shortAddress
            )
        )
        
        if let drop = dropoffLocation {
            items.append(
                RouteAnnotation(
                    coordinate: drop.coordinate,
                    kind: .dropoff,
                    title: "Drop-off",
                    subtitle: drop.shortAddress
                )
            )
        }
        
        return items
    }
    
    private var distanceText: String {
        guard let drop = dropoffLocation else {
            return pickupLocation.shortAddress
        }
        
        let km = pickupLocation.distance(to: drop)
        if km < 1 {
            let meters = Int(km * 1000)
            return "\(meters) m"
        } else {
            return String(format: "%.1f km", km)
        }
    }
    
    private var etaText: String {
        guard dropoffLocation != nil else { return "—" }
        
        // Very rough ETA based on mode
        let km = pickupLocation.distance(to: dropoffLocation!)
        let speed = isDelivery ? 25.0 : 4.0 // km/h (vehicle vs walking)
        let hours = km / max(speed, 1)
        let minutes = Int(hours * 60)
        
        if minutes <= 1 {
            return "1 min"
        } else if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hrs = minutes / 60
            let rem = minutes % 60
            if rem < 10 {
                return "\(hrs) hr"
            } else {
                return "\(hrs) hr \(rem) min"
            }
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            headerSection
            
            mapSection
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius, style: .continuous))
            
            infoSection
            
            GRButton(
                title: "Open in Maps",
                style: .secondary,
                size: .medium,
                icon: "map"
            ) {
                openInMaps()
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadiusXL)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
        .onAppear {
            setupRegion()
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        HStack(spacing: Theme.Spacing.sm) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Theme.Colors.primary.opacity(0.1))
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: isDelivery ? "bicycle" : "person")
                        .font(.subheadline)
                        .foregroundColor(Theme.Colors.primary)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typography.subheadline)
                    .fontWeight(.semibold)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                } else {
                    Text(isDelivery ? "Doorstep delivery route" : "Pickup route")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Spacer()
        }
    }
    
    private var mapSection: some View {
        Map(
            coordinateRegion: $region,
            interactionModes: [.pan, .zoom],
            showsUserLocation: false,
            annotationItems: annotations
        ) { annotation in
            MapAnnotation(coordinate: annotation.coordinate) {
                switch annotation.kind {
                case .pickup:
                    VStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title3)
                            .foregroundColor(Theme.Colors.primary)
                        Text("Pickup")
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.Colors.surface)
                            .cornerRadius(6)
                    }
                case .dropoff:
                    VStack(spacing: 4) {
                        Image(systemName: "house.circle.fill")
                            .font(.title3)
                            .foregroundColor(Theme.Colors.success)
                        Text("Drop-off")
                            .font(Theme.Typography.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.Colors.surface)
                            .cornerRadius(6)
                    }
                }
            }
        }
    }
    
    private var infoSection: some View {
        HStack(spacing: Theme.Spacing.lg) {
            HStack(spacing: 6) {
                Image(systemName: "location")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Distance")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(distanceText)
                        .font(Theme.Typography.caption)
                }
            }
            
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("ETA")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(etaText)
                        .font(Theme.Typography.caption)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Helpers
    
    private func setupRegion() {
        if let drop = dropoffLocation {
            // Fit both points
            if let bounds = LocationBounds.from(locations: [pickupLocation, drop]) {
                region = bounds.region
            } else {
                region.center = pickupLocation.coordinate
            }
        } else {
            region.center = pickupLocation.coordinate
        }
    }
    
    private func openInMaps() {
        if let drop = dropoffLocation {
            // Open route from pickup to dropoff
            let pickupItem = pickupLocation.mapItem
            let dropItem = drop.mapItem
            MKMapItem.openMaps(
                with: [pickupItem, dropItem],
                launchOptions: [
                    MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
                ]
            )
        } else {
            pickupLocation.mapItem.openInMaps()
        }
    }
}

// MARK: - Route Annotation

private struct RouteAnnotation: Identifiable {
    enum Kind {
        case pickup
        case dropoff
    }
    
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let kind: Kind
    let title: String?
    let subtitle: String?
}

// MARK: - Preview

#Preview("Route Preview - Delivery") {
    RoutePreviewView(
        pickupLocation: Location.chennaiCentral,
        dropoffLocation: Location.tNagar,
        isDelivery: true,
        title: "Route Preview",
        subtitle: "Chennai Central → T. Nagar"
    )
    .padding()
    .background(Theme.Colors.background)
}

#Preview("Route Preview - Pickup Only") {
    RoutePreviewView(
        pickupLocation: Location.tNagar,
        dropoffLocation: nil,
        isDelivery: false,
        title: "Pickup Location",
        subtitle: "Meet at T. Nagar"
    )
    .padding()
    .background(Theme.Colors.background)
}

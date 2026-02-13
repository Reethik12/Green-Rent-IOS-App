//
//  LocationManager.swift
//  GreenRent
//
//  Location manager for handling user location and geocoding
//

import Foundation
import CoreLocation
import MapKit
import Combine

// MARK: - Location Manager

class LocationManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var location: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isUpdatingLocation = false
    @Published var error: LocationError?
    @Published var address: String?
    @Published var city: String?
    @Published var region: String?
    @Published var country: String?
    @Published var postalCode: String?
    @Published var coordinates: CLLocationCoordinate2D?
    
    // MARK: - Properties
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    /// Singleton instance
    static let shared = LocationManager()
    
    /// Location accuracy
    var desiredAccuracy: CLLocationAccuracy = kCLLocationAccuracyBest {
        didSet {
            locationManager.desiredAccuracy = desiredAccuracy
        }
    }
    
    /// Distance filter (in meters)
    var distanceFilter: CLLocationDistance = 10 {
        didSet {
            locationManager.distanceFilter = distanceFilter
        }
    }
    
    /// Activity type
    var activityType: CLActivityType = .other {
        didSet {
            locationManager.activityType = activityType
        }
    }
    
    // MARK: - Initialization
    
    override private init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - Setup
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = desiredAccuracy
        locationManager.distanceFilter = distanceFilter
        locationManager.activityType = activityType
        
        // Update authorization status
        if #available(iOS 14.0, *) {
            authorizationStatus = locationManager.authorizationStatus
        } else {
            authorizationStatus = CLLocationManager.authorizationStatus()
        }
    }
    
    // MARK: - Authorization
    
    /// Request when-in-use authorization
    func requestWhenInUseAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    /// Request always authorization
    func requestAlwaysAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }
    
    /// Check if location services are enabled
    var isLocationServicesEnabled: Bool {
        CLLocationManager.locationServicesEnabled()
    }
    
    /// Check if location is authorized
    var isAuthorized: Bool {
        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            return true
        default:
            return false
        }
    }
    
    // MARK: - Location Updates
    
    /// Start updating location
    func startUpdatingLocation() {
        guard isLocationServicesEnabled else {
            error = .servicesDisabled
            return
        }
        
        guard isAuthorized else {
            error = .unauthorized
            requestWhenInUseAuthorization()
            return
        }
        
        isUpdatingLocation = true
        locationManager.startUpdatingLocation()
    }
    
    /// Stop updating location
    func stopUpdatingLocation() {
        isUpdatingLocation = false
        locationManager.stopUpdatingLocation()
    }
    
    /// Request one-time location update
    func requestLocation() {
        guard isLocationServicesEnabled else {
            error = .servicesDisabled
            return
        }
        
        guard isAuthorized else {
            error = .unauthorized
            requestWhenInUseAuthorization()
            return
        }
        
        locationManager.requestLocation()
    }
    
    // MARK: - Geocoding
    
    /// Geocode coordinates to address
    func reverseGeocode(location: CLLocation, completion: @escaping (Result<CLPlacemark, Error>) -> Void) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            if let error = error {
                print("❌ Reverse geocoding error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let placemark = placemarks?.first else {
                completion(.failure(LocationError.geocodingFailed))
                return
            }
            
            // Update published properties
            DispatchQueue.main.async {
                self?.updateAddress(from: placemark)
            }
            
            completion(.success(placemark))
        }
    }
    
    /// Geocode address string to coordinates
    func geocode(address: String, completion: @escaping (Result<CLLocationCoordinate2D, Error>) -> Void) {
        geocoder.geocodeAddressString(address) { placemarks, error in
            if let error = error {
                print("❌ Geocoding error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let placemark = placemarks?.first,
                  let location = placemark.location else {
                completion(.failure(LocationError.geocodingFailed))
                return
            }
            
            completion(.success(location.coordinate))
        }
    }
    
    /// Update address from placemark
    private func updateAddress(from placemark: CLPlacemark) {
        address = formatAddress(from: placemark)
        city = placemark.locality
        region = placemark.administrativeArea
        country = placemark.country
        postalCode = placemark.postalCode
        
        if let location = placemark.location {
            coordinates = location.coordinate
        }
    }
    
    /// Format complete address from placemark
    func formatAddress(from placemark: CLPlacemark) -> String {
        var addressComponents: [String] = []
        
        if let subThoroughfare = placemark.subThoroughfare {
            addressComponents.append(subThoroughfare)
        }
        
        if let thoroughfare = placemark.thoroughfare {
            addressComponents.append(thoroughfare)
        }
        
        if let locality = placemark.locality {
            addressComponents.append(locality)
        }
        
        if let administrativeArea = placemark.administrativeArea {
            addressComponents.append(administrativeArea)
        }
        
        if let postalCode = placemark.postalCode {
            addressComponents.append(postalCode)
        }
        
        return addressComponents.joined(separator: ", ")
    }
    
    // MARK: - Distance Calculation
    
    /// Calculate distance between two coordinates (in kilometers)
    func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        
        let distanceInMeters = fromLocation.distance(from: toLocation)
        return distanceInMeters / 1000 // Convert to kilometers
    }
    
    /// Calculate distance from current location (in kilometers)
    func distanceFromCurrentLocation(to coordinate: CLLocationCoordinate2D) -> Double? {
        guard let currentLocation = location?.coordinate else { return nil }
        return distance(from: currentLocation, to: coordinate)
    }
    
    /// Format distance for display
    func formatDistance(_ distanceInKm: Double) -> String {
        if distanceInKm < 1 {
            return String(format: "%.0f m", distanceInKm * 1000)
        } else if distanceInKm < 10 {
            return String(format: "%.1f km", distanceInKm)
        } else {
            return String(format: "%.0f km", distanceInKm)
        }
    }
    
    // MARK: - Search
    
    /// Search for locations near coordinates
    func searchLocations(
        query: String,
        near coordinate: CLLocationCoordinate2D,
        radius: CLLocationDistance = 10000,
        completion: @escaping (Result<[MKMapItem], Error>) -> Void
    ) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: radius,
            longitudinalMeters: radius
        )
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let mapItems = response?.mapItems else {
                completion(.success([]))
                return
            }
            
            completion(.success(mapItems))
        }
    }
    
    // MARK: - Bearing
    
    /// Calculate bearing from one coordinate to another
    func bearing(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude.toRadians()
        let lon1 = from.longitude.toRadians()
        let lat2 = to.latitude.toRadians()
        let lon2 = to.longitude.toRadians()
        
        let dLon = lon2 - lon1
        
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        
        let bearing = atan2(y, x).toDegrees()
        
        return (bearing + 360).truncatingRemainder(dividingBy: 360)
    }
    
    /// Get cardinal direction from bearing
    func cardinalDirection(bearing: Double) -> String {
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((bearing + 22.5) / 45) % 8
        return directions[index]
    }
    
    // MARK: - Region
    
    /// Create region centered on coordinate
    func region(
        center: CLLocationCoordinate2D,
        radiusInKm: Double = 10
    ) -> MKCoordinateRegion {
        let radiusInMeters = radiusInKm * 1000
        return MKCoordinateRegion(
            center: center,
            latitudinalMeters: radiusInMeters,
            longitudinalMeters: radiusInMeters
        )
    }
    
    /// Get bounding box for region
    func boundingBox(for region: MKCoordinateRegion) -> (min: CLLocationCoordinate2D, max: CLLocationCoordinate2D) {
        let center = region.center
        let span = region.span
        
        let minLat = center.latitude - span.latitudeDelta / 2
        let maxLat = center.latitude + span.latitudeDelta / 2
        let minLon = center.longitude - span.longitudeDelta / 2
        let maxLon = center.longitude + span.longitudeDelta / 2
        
        return (
            min: CLLocationCoordinate2D(latitude: minLat, longitude: minLon),
            max: CLLocationCoordinate2D(latitude: maxLat, longitude: maxLon)
        )
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if #available(iOS 14.0, *) {
            authorizationStatus = manager.authorizationStatus
        } else {
            authorizationStatus = CLLocationManager.authorizationStatus()
        }
        
        print("📍 Location authorization status: \(authorizationStatus.description)")
        
        // Start updating location if authorized
        if isAuthorized && isUpdatingLocation {
            manager.startUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        
        // Filter out old/inaccurate locations
        guard newLocation.horizontalAccuracy >= 0,
              newLocation.horizontalAccuracy <= Constants.Location.locationAccuracyThreshold else {
            return
        }
        
        location = newLocation
        coordinates = newLocation.coordinate
        error = nil
        
        print("📍 Location updated: \(newLocation.coordinate.latitude), \(newLocation.coordinate.longitude)")
        
        // Reverse geocode to get address
        reverseGeocode(location: newLocation) { result in
            switch result {
            case .success(let placemark):
                print("✅ Address: \(self.formatAddress(from: placemark))")
            case .failure(let error):
                print("❌ Geocoding failed: \(error.localizedDescription)")
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location error: \(error.localizedDescription)")
        
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                self.error = .unauthorized
            case .locationUnknown:
                self.error = .locationUnknown
            case .network:
                self.error = .networkError
            default:
                self.error = .unknown(error)
            }
        } else {
            self.error = .unknown(error)
        }
    }
}

// MARK: - Location Error

enum LocationError: LocalizedError {
    case servicesDisabled
    case unauthorized
    case locationUnknown
    case geocodingFailed
    case networkError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .servicesDisabled:
            return "Location services are disabled. Please enable them in Settings."
        case .unauthorized:
            return "Location access denied. Please enable in Settings."
        case .locationUnknown:
            return "Unable to determine your location. Please try again."
        case .geocodingFailed:
            return "Unable to determine address from location."
        case .networkError:
            return "Network error while fetching location."
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

// MARK: - CLAuthorizationStatus Extension

extension CLAuthorizationStatus {
    var description: String {
        switch self {
        case .notDetermined:
            return "Not Determined"
        case .restricted:
            return "Restricted"
        case .denied:
            return "Denied"
        case .authorizedAlways:
            return "Authorized Always"
        case .authorizedWhenInUse:
            return "Authorized When In Use"
        @unknown default:
            return "Unknown"
        }
    }
}

// MARK: - Double Extension

extension Double {
    func toRadians() -> Double {
        return self * .pi / 180
    }
    
    func toDegrees() -> Double {
        return self * 180 / .pi
    }
}

// MARK: - CLLocationCoordinate2D Extension

extension CLLocationCoordinate2D: Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        return lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

extension CLLocationCoordinate2D {
    
    /// Check if coordinate is valid
    var isValid: Bool {
        return latitude >= -90 && latitude <= 90 && longitude >= -180 && longitude <= 180
    }
    
    /// Format coordinate for display
    var formatted: String {
        return String(format: "%.6f, %.6f", latitude, longitude)
    }
    
    /// Create from dictionary
    static func from(dictionary: [String: Any]) -> CLLocationCoordinate2D? {
        guard let lat = dictionary["latitude"] as? Double,
              let lon = dictionary["longitude"] as? Double else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
    
    /// Convert to dictionary
    func toDictionary() -> [String: Double] {
        return ["latitude": latitude, "longitude": longitude]
    }
}

// MARK: - Mock Location Manager (for testing)

class MockLocationManager: LocationManager {
    
    /// Set mock location
    func setMockLocation(latitude: Double, longitude: Double) {
        let mockLocation = CLLocation(latitude: latitude, longitude: longitude)
        self.location = mockLocation
        self.coordinates = mockLocation.coordinate
        
        // Mock address
        self.address = "123 Mock Street, Chennai, Tamil Nadu"
        self.city = "Chennai"
        self.region = "Tamil Nadu"
        self.country = "India"
        self.postalCode = "600001"
    }
    
    /// Simulate location updates
    func simulateLocationUpdates(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D, steps: Int = 10) {
        let latStep = (end.latitude - start.latitude) / Double(steps)
        let lonStep = (end.longitude - start.longitude) / Double(steps)
        
        var currentStep = 0
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            if currentStep >= steps {
                timer.invalidate()
                return
            }
            
            let lat = start.latitude + (latStep * Double(currentStep))
            let lon = start.longitude + (lonStep * Double(currentStep))
            
            self.setMockLocation(latitude: lat, longitude: lon)
            
            currentStep += 1
        }
    }
}

// MARK: - Location Permission View Modifier

struct LocationPermissionModifier: ViewModifier {
    
    @StateObject private var locationManager = LocationManager.shared
    @State private var showPermissionAlert = false
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                checkLocationPermission()
            }
            .alert("Location Access Required", isPresented: $showPermissionAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Open Settings") {
                    openSettings()
                }
            } message: {
                Text("GreenRent needs access to your location to show nearby items and enable delivery tracking.")
            }
    }
    
    private func checkLocationPermission() {
        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if locationManager.authorizationStatus == .denied {
            showPermissionAlert = true
        }
    }
    
    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

extension View {
    func requestLocationPermission() -> some View {
        self.modifier(LocationPermissionModifier())
    }
}

// MARK: - Preview Helper

#Preview("Location Manager") {
    struct LocationManagerPreview: View {
        @StateObject private var locationManager = LocationManager.shared
        
        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    // Status
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Status")
                            .font(Theme.Typography.headline)
                        
                        Text("Authorization: \(locationManager.authorizationStatus.description)")
                            .font(Theme.Typography.body)
                        
                        Text("Updating: \(locationManager.isUpdatingLocation ? "Yes" : "No")")
                            .font(Theme.Typography.body)
                    }
                    .themedCard()
                    
                    // Location
                    if let coordinates = locationManager.coordinates {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Location")
                                .font(Theme.Typography.headline)
                            
                            Text("Lat: \(coordinates.latitude)")
                                .font(Theme.Typography.body)
                            
                            Text("Lon: \(coordinates.longitude)")
                                .font(Theme.Typography.body)
                            
                            if let address = locationManager.address {
                                Text(address)
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.Colors.textSecondary)
                            }
                        }
                        .themedCard()
                    }
                    
                    // Controls
                    VStack(spacing: Theme.Spacing.md) {
                        Button("Request Location") {
                            locationManager.requestLocation()
                        }
                        .themedPrimaryButton()
                        
                        Button(locationManager.isUpdatingLocation ? "Stop Updates" : "Start Updates") {
                            if locationManager.isUpdatingLocation {
                                locationManager.stopUpdatingLocation()
                            } else {
                                locationManager.startUpdatingLocation()
                            }
                        }
                        .themedSecondaryButton()
                    }
                }
                .padding()
            }
            .background(Theme.Colors.background)
        }
    }
    
    return LocationManagerPreview()
}

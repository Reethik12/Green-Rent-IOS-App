//
//  Location.swift
//  GreenRent
//
//  Location model for geographic data
//

import Foundation
import CoreLocation
import MapKit

// MARK: - Location Model

struct Location: Codable, Equatable, Hashable {
    
    // MARK: - Properties
    
    var latitude: Double
    var longitude: Double
    var address: String?
    var city: String?
    var state: String?
    var country: String?
    var postalCode: String?
    var formattedAddress: String?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case latitude
        case longitude
        case address
        case city
        case state
        case country
        case postalCode = "postal_code"
        case formattedAddress = "formatted_address"
    }
    
    // MARK: - Initialization
    
    init(
        latitude: Double,
        longitude: Double,
        address: String? = nil,
        city: String? = nil,
        state: String? = nil,
        country: String? = nil,
        postalCode: String? = nil,
        formattedAddress: String? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.city = city
        self.state = state
        self.country = country
        self.postalCode = postalCode
        self.formattedAddress = formattedAddress
    }
    
    // MARK: - Computed Properties
    
    /// CLLocationCoordinate2D representation
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// CLLocation representation
    var clLocation: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
    
    /// Is coordinate valid
    var isValid: Bool {
        coordinate.isValid
    }
    
    /// Short display address (city, state)
    var shortAddress: String {
        var components: [String] = []
        
        if let city = city {
            components.append(city)
        }
        
        if let state = state {
            components.append(state)
        }
        
        return components.isEmpty ? "Unknown Location" : components.joined(separator: ", ")
    }
    
    /// Full display address
    var fullAddress: String {
        if let formatted = formattedAddress, !formatted.isEmpty {
            return formatted
        }
        
        var components: [String] = []
        
        if let address = address {
            components.append(address)
        }
        
        if let city = city {
            components.append(city)
        }
        
        if let state = state {
            components.append(state)
        }
        
        if let postalCode = postalCode {
            components.append(postalCode)
        }
        
        if let country = country {
            components.append(country)
        }
        
        return components.isEmpty ? coordinate.formatted : components.joined(separator: ", ")
    }
    
    /// Region for map display
    var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
    }
    
    /// Map item for navigation
    var mapItem: MKMapItem {
        let placemark = MKPlacemark(coordinate: coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = formattedAddress ?? shortAddress
        return item
    }
}

// MARK: - Location Helpers

extension Location {
    
    /// Create from CLLocationCoordinate2D
    static func from(coordinate: CLLocationCoordinate2D) -> Location {
        Location(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
    
    /// Create from CLLocation
    static func from(clLocation: CLLocation) -> Location {
        Location(latitude: clLocation.coordinate.latitude, longitude: clLocation.coordinate.longitude)
    }
    
    /// Create from CLPlacemark
    static func from(placemark: CLPlacemark) -> Location {
        let coordinate = placemark.location?.coordinate ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
        
        return Location(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            address: [placemark.subThoroughfare, placemark.thoroughfare]
                .compactMap { $0 }
                .joined(separator: " "),
            city: placemark.locality,
            state: placemark.administrativeArea,
            country: placemark.country,
            postalCode: placemark.postalCode,
            formattedAddress: formatAddress(from: placemark)
        )
    }
    
    /// Create from MKPlacemark
    static func from(mkPlacemark: MKPlacemark) -> Location {
        Location(
            latitude: mkPlacemark.coordinate.latitude,
            longitude: mkPlacemark.coordinate.longitude,
            address: [mkPlacemark.subThoroughfare, mkPlacemark.thoroughfare]
                .compactMap { $0 }
                .joined(separator: " "),
            city: mkPlacemark.locality,
            state: mkPlacemark.administrativeArea,
            country: mkPlacemark.country,
            postalCode: mkPlacemark.postalCode,
            formattedAddress: mkPlacemark.title
        )
    }
    
    /// Format complete address from placemark
    private static func formatAddress(from placemark: CLPlacemark) -> String {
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
        
        if let country = placemark.country {
            addressComponents.append(country)
        }
        
        return addressComponents.joined(separator: ", ")
    }
}

// MARK: - Distance Calculations

extension Location {
    
    /// Calculate distance to another location (in kilometers)
    func distance(to other: Location) -> Double {
        let thisLocation = CLLocation(latitude: latitude, longitude: longitude)
        let otherLocation = CLLocation(latitude: other.latitude, longitude: other.longitude)
        
        let distanceInMeters = thisLocation.distance(from: otherLocation)
        return distanceInMeters / 1000 // Convert to kilometers
    }
    
    /// Calculate distance to coordinate (in kilometers)
    func distance(to coordinate: CLLocationCoordinate2D) -> Double {
        let thisLocation = CLLocation(latitude: latitude, longitude: longitude)
        let otherLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        let distanceInMeters = thisLocation.distance(from: otherLocation)
        return distanceInMeters / 1000
    }
    
    /// Formatted distance to another location
    func formattedDistance(to other: Location) -> String {
        let km = distance(to: other)
        return LocationManager.shared.formatDistance(km)
    }
    
    /// Is within radius of another location
    func isWithinRadius(of other: Location, radius: Double) -> Bool {
        distance(to: other) <= radius
    }
    
    /// Get all locations within radius
    static func locationsWithinRadius(_ locations: [Location], center: Location, radius: Double) -> [Location] {
        locations.filter { location in
            center.distance(to: location) <= radius
        }
    }
}

// MARK: - Geocoding

extension Location {
    
    /// Geocode current location to get address details
    func geocode(completion: @escaping (Result<Location, Error>) -> Void) {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: latitude, longitude: longitude)
        
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let placemark = placemarks?.first else {
                completion(.failure(LocationError.geocodingFailed))
                return
            }
            
            let geocodedLocation = Location.from(placemark: placemark)
            completion(.success(geocodedLocation))
        }
    }
    
    /// Forward geocode address string to location
    static func geocode(address: String, completion: @escaping (Result<Location, Error>) -> Void) {
        let geocoder = CLGeocoder()
        
        geocoder.geocodeAddressString(address) { placemarks, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let placemark = placemarks?.first else {
                completion(.failure(LocationError.geocodingFailed))
                return
            }
            
            let location = Location.from(placemark: placemark)
            completion(.success(location))
        }
    }
}

// MARK: - Map Annotations

extension Location {
    
    /// Create map annotation
    func makeAnnotation(title: String? = nil, subtitle: String? = nil) -> LocationAnnotation {
        LocationAnnotation(
            location: self,
            title: title ?? formattedAddress,
            subtitle: subtitle
        )
    }
}

// MARK: - Location Annotation

class LocationAnnotation: NSObject, MKAnnotation {
    let location: Location
    let title: String?
    let subtitle: String?
    
    var coordinate: CLLocationCoordinate2D {
        location.coordinate
    }
    
    init(location: Location, title: String? = nil, subtitle: String? = nil) {
        self.location = location
        self.title = title
        self.subtitle = subtitle
        super.init()
    }
}

// MARK: - Supabase Conversion

extension Location {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]?) -> Location? {
        guard let dict = dictionary,
              let latitude = dict["latitude"] as? Double,
              let longitude = dict["longitude"] as? Double else {
            return nil
        }
        
        return Location(
            latitude: latitude,
            longitude: longitude,
            address: dict["address"] as? String,
            city: dict["city"] as? String,
            state: dict["state"] as? String,
            country: dict["country"] as? String,
            postalCode: dict["postal_code"] as? String,
            formattedAddress: dict["formatted_address"] as? String
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "latitude": latitude,
            "longitude": longitude
        ]
        
        if let address = address {
            dict["address"] = address
        }
        
        if let city = city {
            dict["city"] = city
        }
        
        if let state = state {
            dict["state"] = state
        }
        
        if let country = country {
            dict["country"] = country
        }
        
        if let postalCode = postalCode {
            dict["postal_code"] = postalCode
        }
        
        if let formattedAddress = formattedAddress {
            dict["formatted_address"] = formattedAddress
        }
        
        return dict
    }
    
    /// Convert to PostGIS point format for Supabase
    var postgisPoint: String {
        "POINT(\(longitude) \(latitude))"
    }
}

// MARK: - Predefined Locations

extension Location {
    
    /// Default location (Chennai, Tamil Nadu)
    static let `default` = Location(
        latitude: Constants.Location.defaultLocation.latitude,
        longitude: Constants.Location.defaultLocation.longitude,
        address: nil,
        city: Constants.Location.defaultCity,
        state: Constants.Location.defaultRegion,
        country: Constants.Location.defaultCountry,
        formattedAddress: "\(Constants.Location.defaultCity), \(Constants.Location.defaultRegion), \(Constants.Location.defaultCountry)"
    )
    
    /// Chennai locations for testing
    static let chennaiCentral = Location(
        latitude: 13.0827,
        longitude: 80.2707,
        address: "Chennai Central Railway Station",
        city: "Chennai",
        state: "Tamil Nadu",
        country: "India",
        formattedAddress: "Chennai Central, Chennai, Tamil Nadu, India"
    )
    
    static let tNagar = Location(
        latitude: 13.0418,
        longitude: 80.2341,
        address: "T. Nagar",
        city: "Chennai",
        state: "Tamil Nadu",
        country: "India",
        formattedAddress: "T. Nagar, Chennai, Tamil Nadu, India"
    )
    
    static let annaUniversity = Location(
        latitude: 13.0115,
        longitude: 80.2329,
        address: "Anna University",
        city: "Chennai",
        state: "Tamil Nadu",
        country: "India",
        formattedAddress: "Anna University, Chennai, Tamil Nadu, India"
    )
    
    static let marinaBeach = Location(
        latitude: 13.0499,
        longitude: 80.2824,
        address: "Marina Beach",
        city: "Chennai",
        state: "Tamil Nadu",
        country: "India",
        formattedAddress: "Marina Beach, Chennai, Tamil Nadu, India"
    )
    
    static let chennaiAirport = Location(
        latitude: 12.9941,
        longitude: 80.1709,
        address: "Chennai International Airport",
        city: "Chennai",
        state: "Tamil Nadu",
        country: "India",
        formattedAddress: "Chennai International Airport, Chennai, Tamil Nadu, India"
    )
}

// MARK: - Mock Data

extension Location {
    
    static var mock: Location {
        tNagar
    }
    
    static var mockList: [Location] {
        [
            chennaiCentral,
            tNagar,
            annaUniversity,
            marinaBeach,
            chennaiAirport
        ]
    }
}

// MARK: - Location Search Result

struct LocationSearchResult: Identifiable {
    let id = UUID()
    let location: Location
    let title: String
    let subtitle: String?
    let distance: Double?
    
    init(location: Location, title: String, subtitle: String? = nil, distance: Double? = nil) {
        self.location = location
        self.title = title
        self.subtitle = subtitle
        self.distance = distance
    }
    
    init(mapItem: MKMapItem, userLocation: CLLocation? = nil) {
        self.location = Location.from(mkPlacemark: mapItem.placemark)
        self.title = mapItem.name ?? "Unknown"
        self.subtitle = mapItem.placemark.title
        
        if let userLocation = userLocation {
            let itemLocation = CLLocation(
                latitude: mapItem.placemark.coordinate.latitude,
                longitude: mapItem.placemark.coordinate.longitude
            )
            self.distance = userLocation.distance(from: itemLocation) / 1000 // km
        } else {
            self.distance = nil
        }
    }
    
    var formattedDistance: String? {
        guard let distance = distance else { return nil }
        return LocationManager.shared.formatDistance(distance)
    }
}

// MARK: - Location Bounds

struct LocationBounds: Codable, Equatable {
    let northEast: Location
    let southWest: Location
    
    var center: Location {
        Location(
            latitude: (northEast.latitude + southWest.latitude) / 2,
            longitude: (northEast.longitude + southWest.longitude) / 2
        )
    }
    
    var region: MKCoordinateRegion {
        let latDelta = abs(northEast.latitude - southWest.latitude)
        let lonDelta = abs(northEast.longitude - southWest.longitude)
        
        return MKCoordinateRegion(
            center: center.coordinate,
            span: MKCoordinateSpan(
                latitudeDelta: latDelta * 1.2, // Add 20% padding
                longitudeDelta: lonDelta * 1.2
            )
        )
    }
    
    func contains(_ location: Location) -> Bool {
        location.latitude <= northEast.latitude &&
        location.latitude >= southWest.latitude &&
        location.longitude <= northEast.longitude &&
        location.longitude >= southWest.longitude
    }
    
    static func from(locations: [Location]) -> LocationBounds? {
        guard !locations.isEmpty else { return nil }
        
        let latitudes = locations.map { $0.latitude }
        let longitudes = locations.map { $0.longitude }
        
        guard let minLat = latitudes.min(),
              let maxLat = latitudes.max(),
              let minLon = longitudes.min(),
              let maxLon = longitudes.max() else {
            return nil
        }
        
        return LocationBounds(
            northEast: Location(latitude: maxLat, longitude: maxLon),
            southWest: Location(latitude: minLat, longitude: minLon)
        )
    }
}

// MARK: - Preview

#Preview("Location Info") {
    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Default Location")
                .font(Theme.Typography.headline)
            
            Text(Location.default.fullAddress)
                .font(Theme.Typography.body)
            
            Text(Location.default.coordinate.formatted)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .themedCard()
        
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Chennai Locations")
                .font(Theme.Typography.headline)
            
            ForEach(Location.mockList, id: \.coordinate) { location in
                VStack(alignment: .leading, spacing: 4) {
                    Text(location.address ?? "Unknown")
                        .font(Theme.Typography.body)
                    
                    Text(location.shortAddress)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    if let distance = Location.default.formattedDistance(to: location) {
                        Text("Distance: \(distance)")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.primary)
                    }
                }
                .padding(.vertical, Theme.Spacing.xs)
                
                if location != Location.mockList.last {
                    Divider()
                }
            }
        }
        .themedCard()
    }
    .padding()
    .background(Theme.Colors.background)
}

#Preview("Location Search") {
    struct LocationSearchPreview: View {
        @State private var searchText = ""
        
        var body: some View {
            VStack {
                TextField("Search location", text: $searchText)
                    .themedTextField()
                    .padding()
                
                List(Location.mockList, id: \.coordinate) { location in
                    VStack(alignment: .leading) {
                        Text(location.address ?? location.shortAddress)
                            .font(Theme.Typography.body)
                        
                        Text(location.fullAddress)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
        }
    }
    
    return LocationSearchPreview()
}

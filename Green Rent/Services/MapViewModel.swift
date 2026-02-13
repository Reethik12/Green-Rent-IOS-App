//
//  MapViewModel.swift
//  GreenRent
//
//  ViewModel for map-based browsing of listings
//

import Foundation
import SwiftUI
import Combine
import MapKit

// MARK: - Map View Model

@MainActor
class MapViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Map & location
    @Published var region: MKCoordinateRegion = Location.default.region
    @Published var userLocation: Location?
    @Published var isShowingUserLocation = false
    
    // Items
    @Published var items: [Item] = []
    @Published var filteredItems: [Item] = []
    @Published var selectedItem: Item?
    
    // Search
    @Published var searchText: String = ""
    @Published var searchResults: [LocationSearchResult] = []
    @Published var selectedSearchResult: LocationSearchResult?
    @Published var isSearchingLocations = false
    
    // Filters
    @Published var selectedCategory: Category?
    @Published var maxDistance: Double = 10 // km
    @Published var showOnlyAvailable: Bool = true
    @Published var showOnlyVerified: Bool = false
    @Published var showOnlyDeliveryAvailable: Bool = false
    @Published var showFilterSheet: Bool = false
    
    // UI / state
    @Published var isLoading: Bool = false
    @Published var isRefreshing: Bool = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // MARK: - Private Properties
    
    private let itemService = ItemService.shared
    private let authService = AuthService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupInitialRegion()
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupInitialRegion() {
        // Prefer current user's location if available
        if let user = authService.currentUser, let loc = user.location {
            userLocation = loc
            region = MKCoordinateRegion(
                center: loc.coordinate,
                latitudinalMeters: 5000,
                longitudinalMeters: 5000
            )
        } else {
            // Fallback: app default (Chennai)
            userLocation = Location.default
            region = Location.default.region
        }
    }
    
    private func setupBindings() {
        // Filter items whenever filters / items change
        Publishers.CombineLatest4(
            $items,
            $selectedCategory,
            $maxDistance,
            $userLocation
        )
        .combineLatest($showOnlyAvailable, $showOnlyVerified, $showOnlyDeliveryAvailable)
        .debounce(for: 0.2, scheduler: DispatchQueue.main)
        .sink { [weak self] combined, onlyAvailable, onlyVerified, onlyDelivery in
            guard let self else { return }
            let (base, category, radius, center) = combined
            self.applyFilters(
                baseItems: base,
                category: category,
                radius: radius,
                center: center,
                onlyAvailable: onlyAvailable,
                onlyVerified: onlyVerified,
                onlyDelivery: onlyDelivery
            )
        }
        .store(in: &cancellables)
        
        // Location search debouncing
        $searchText
            .debounce(for: 0.4, scheduler: DispatchQueue.main)
            .sink { [weak self] text in
                guard let self else { return }
                self.handleSearchTextChange(text)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    /// Load items around a given center location (or user/default)
    func loadNearbyItems(refresh: Bool = false) async {
        if !refresh && !items.isEmpty {
            return
        }
        
        let centerLocation = userLocation ?? Location.default
        
        isLoading = true
        error = nil
        
        do {
            let result = try await itemService.fetchNearbyItems(
                center: centerLocation,
                radius: maxDistance
            )
            
            items = result
            isLoading = false
            isRefreshing = false
            
            print("✅ Loaded \(result.count) nearby items")
        } catch {
            isLoading = false
            isRefreshing = false
            self.error = "Failed to load nearby listings"
            print("❌ Failed to load nearby items: \(error)")
        }
    }
    
    /// Pull-to-refresh entry point
    func refresh() async {
        isRefreshing = true
        await loadNearbyItems(refresh: true)
    }
    
    // MARK: - Filters & Annotations
    
    private func applyFilters(
        baseItems: [Item],
        category: Category?,
        radius: Double,
        center: Location?,
        onlyAvailable: Bool,
        onlyVerified: Bool,
        onlyDelivery: Bool
    ) {
        var result = baseItems
        
        if let category {
            result = result.filter { $0.categoryId == category.id }
        }
        
        if onlyAvailable {
            result = result.filter { $0.availability == .available && $0.status == .published }
        }
        
        if onlyVerified {
            result = result.filter { $0.isVerified }
        }
        
        if onlyDelivery {
            result = result.filter { $0.isDeliveryAvailable }
        }
        
        if let center {
            result = result.filter { item in
                let distanceKm = item.location.distance(to: center)
                return distanceKm <= radius
            }
        }
        
        filteredItems = result
    }
    
    /// Map annotations for visible items
    var annotations: [LocationAnnotation] {
        filteredItems.map { item in
            item.location.makeAnnotation(
                title: item.title,
                subtitle: item.location.shortAddress
            )
        }
    }
    
    // MARK: - Map Helpers
    
    /// Center map on user location
    func centerOnUser() {
        guard let loc = userLocation else { return }
        
        region = MKCoordinateRegion(
            center: loc.coordinate,
            latitudinalMeters: 5000,
            longitudinalMeters: 5000
        )
        isShowingUserLocation = true
    }
    
    /// Center map on selected item
    func centerOnItem(_ item: Item) {
        selectedItem = item
        region = MKCoordinateRegion(
            center: item.location.coordinate,
            latitudinalMeters: 3000,
            longitudinalMeters: 3000
        )
    }
    
    // MARK: - Location Search
    
    private func handleSearchTextChange(_ text: String) {
        searchResults.removeAll()
        
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 3 else {
            isSearchingLocations = false
            return
        }
        
        searchLocations(query: text)
    }
    
    /// Search map locations using MapKit
    private func searchLocations(query: String) {
        isSearchingLocations = true
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = region
        
        let search = MKLocalSearch(request: request)
        
        search.start { [weak self] response, error in
            guard let self else { return }
            
            DispatchQueue.main.async {
                self.isSearchingLocations = false
                
                if let error = error {
                    print("❌ Location search failed: \(error)")
                    self.error = "Failed to search locations"
                    return
                }
                
                guard let items = response?.mapItems, !items.isEmpty else {
                    self.searchResults = []
                    return
                }
                
                let userCLLocation: CLLocation? = {
                    if let loc = self.userLocation {
                        return loc.clLocation
                    }
                    return nil
                }()
                
                self.searchResults = items.map { mapItem in
                    LocationSearchResult(
                        mapItem: mapItem,
                        userLocation: userCLLocation
                    )
                }
            }
        }
    }
    
    /// Apply a selected search result as map center
    func applySearchResult(_ result: LocationSearchResult) {
        selectedSearchResult = result
        searchText = result.title
        
        let location = result.location
        region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 5000,
            longitudinalMeters: 5000
        )
    }
    
    // MARK: - Distance Formatting
    
    func formattedDistance(to item: Item) -> String? {
        guard let center = userLocation else { return nil }
        let km = center.distance(to: item.location)
        return LocationManager.shared.formatDistance(km)
    }
    
    // MARK: - Computed Properties
    
    /// Number of items currently visible after filters
    var visibleItemCount: Int {
        filteredItems.count
    }
    
    /// Whether filters are active
    var hasActiveFilters: Bool {
        selectedCategory != nil ||
        showOnlyAvailable ||
        showOnlyVerified ||
        showOnlyDeliveryAvailable ||
        maxDistance != 10
    }
}

// MARK: - ItemService Map APIs (subset / mock)

extension ItemService {
    
    /// Fetch nearby items around a center location (Supabase in real app, MockData in preview/demo)
    func fetchNearbyItems(center: Location, radius: Double) async throws -> [Item] {
        // Real implementation: PostGIS / geo query on Supabase
        // For now, use MockData helper
        return MockData.nearbyItems(to: center, radius: radius)
    }
}

// MARK: - Preview Helper

#if DEBUG
extension MapViewModel {
    static var preview: MapViewModel {
        let vm = MapViewModel()
        vm.userLocation = Location.tNagar
        vm.region = Location.tNagar.region
        vm.items = MockData.items
        vm.maxDistance = 15
        vm.applyFilters(
            baseItems: vm.items,
            category: nil,
            radius: vm.maxDistance,
            center: vm.userLocation,
            onlyAvailable: true,
            onlyVerified: false,
            onlyDelivery: false
        )
        return vm
    }
}
#endif

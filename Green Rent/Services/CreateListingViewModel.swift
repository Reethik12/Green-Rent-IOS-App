//
//  CreateListingViewModel.swift
//  GreenRent
//
//  ViewModel for creating and editing item listings
//

import Foundation
import SwiftUI
import Combine

// MARK: - Create Listing View Model

@MainActor
class CreateListingViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Mode
    @Published var isEditMode = false
    @Published var existingItem: Item?
    
    // Steps
    @Published var currentStep: ListingStep = .details
    
    // Form fields - details
    @Published var title: String = ""
    @Published var description: String = ""
    @Published var selectedCategory: Category?
    @Published var condition: ItemCondition = .good
    
    // Form fields - pricing
    @Published var pricePerDay: String = ""
    @Published var pricePerWeek: String = ""
    @Published var pricePerMonth: String = ""
    @Published var deposit: String = ""
    @Published var minRentalDays: Int = 1
    @Published var maxRentalDays: Int = 30
    
    // Form fields - location
    @Published var location: Location?
    @Published var address: String = ""
    @Published var isDeliveryAvailable: Bool = true
    @Published var deliveryRadius: String = "10"
    @Published var deliveryFee: String = "0"
    
    // Form fields - extra
    @Published var tagsText: String = ""
    @Published var specifications: [String: String] = [:]
    
    // Images
    @Published var localImageData: [Data] = []        // for uploads
    @Published var uploadedImageURLs: [String] = []   // server URLs
    @Published var uploadedThumbnailURLs: [String] = []
    
    // UI state
    @Published var isLoading = false
    @Published var isSavingDraft = false
    @Published var isPublishing = false
    @Published var error: String?
    @Published var successMessage: String?
    @Published var showImagePicker = false
    @Published var showDiscardAlert = false
    @Published var showDeleteListingAlert = false
    
    // Validation errors
    @Published var titleError: String?
    @Published var descriptionError: String?
    @Published var categoryError: String?
    @Published var priceError: String?
    @Published var depositError: String?
    @Published var locationError: String?
    @Published var deliveryError: String?
    @Published var imageError: String?
    
    // MARK: - Private Properties
    
    private let itemService = ItemService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Basic live validation on key fields
        $title
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validateTitle(value)
            }
            .store(in: &cancellables)
        
        $description
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validateDescription(value)
            }
            .store(in: &cancellables)
        
        $pricePerDay
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validatePrices(day: value,
                                     week: self?.pricePerWeek ?? "",
                                     month: self?.pricePerMonth ?? "")
            }
            .store(in: &cancellables)
        
        $pricePerWeek
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validatePrices(day: self?.pricePerDay ?? "",
                                     week: value,
                                     month: self?.pricePerMonth ?? "")
            }
            .store(in: &cancellables)
        
        $pricePerMonth
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validatePrices(day: self?.pricePerDay ?? "",
                                     week: self?.pricePerWeek ?? "",
                                     month: value)
            }
            .store(in: &cancellables)
        
        $deposit
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                self?.validateDeposit(value)
            }
            .store(in: &cancellables)
        
        $location
            .sink { [weak self] value in
                self?.validateLocation(value)
            }
            .store(in: &cancellables)
        
        $isDeliveryAvailable
            .combineLatest($deliveryRadius, $deliveryFee)
            .sink { [weak self] isDelivery, radius, fee in
                self?.validateDelivery(isDelivery: isDelivery,
                                       radiusText: radius,
                                       feeText: fee)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Configuration
    
    /// Prepare view model for creating a new listing
    func configureForCreate(defaultCategory: Category? = nil) {
        isEditMode = false
        existingItem = nil
        currentStep = .details
        
        title = ""
        description = ""
        selectedCategory = defaultCategory
        condition = .good
        
        pricePerDay = ""
        pricePerWeek = ""
        pricePerMonth = ""
        deposit = ""
        minRentalDays = 1
        maxRentalDays = 30
        
        // Use current user's location if available
        if let userLocation = authService.currentUser?.location {
            location = userLocation
            address = authService.currentUser?.address ?? userLocation.fullAddress
        } else {
            location = Location.default
            address = Location.default.fullAddress
        }
        
        isDeliveryAvailable = true
        deliveryRadius = "10"
        deliveryFee = "0"
        
        tagsText = ""
        specifications = [:]
        
        localImageData = []
        uploadedImageURLs = []
        uploadedThumbnailURLs = []
        
        clearErrors()
    }
    
    /// Prepare view model for editing an existing listing
    func configureForEdit(item: Item) {
        isEditMode = true
        existingItem = item
        currentStep = .details
        
        title = item.title
        description = item.description
        selectedCategory = item.category
        condition = item.condition
        
        pricePerDay = item.pricePerDay > 0 ? String(Int(item.pricePerDay)) : ""
        pricePerWeek = (item.pricePerWeek ?? 0) > 0 ? String(Int(item.pricePerWeek ?? 0)) : ""
        pricePerMonth = (item.pricePerMonth ?? 0) > 0 ? String(Int(item.pricePerMonth ?? 0)) : ""
        deposit = item.deposit > 0 ? String(Int(item.deposit)) : ""
        
        minRentalDays = item.minRentalDays ?? 1
        maxRentalDays = item.maxRentalDays ?? 30
        
        location = item.location
        address = item.address ?? item.location.fullAddress
        isDeliveryAvailable = item.isDeliveryAvailable
        deliveryRadius = item.deliveryRadius != nil ? String(Int(item.deliveryRadius ?? 0)) : "0"
        deliveryFee = item.deliveryFee != nil ? String(Int(item.deliveryFee ?? 0)) : "0"
        
        tagsText = item.tags.joined(separator: ", ")
        specifications = item.specifications ?? [:]
        
        uploadedImageURLs = item.images
        uploadedThumbnailURLs = item.thumbnails ?? []
        localImageData = []
        
        clearErrors()
    }
    
    // MARK: - Validation
    
    func validateCurrentStep() -> Bool {
        switch currentStep {
        case .details:
            return validateDetails()
        case .pricing:
            return validatePricing()
        case .location:
            return validateLocationStep()
        case .photos:
            return validatePhotos()
        case .review:
            return validateAll()
        }
    }
    
    private func validateDetails() -> Bool {
        var isValid = true
        
        if !validateTitle(title) {
            isValid = false
        }
        if !validateDescription(description) {
            isValid = false
        }
        if selectedCategory == nil {
            categoryError = "Please select a category"
            isValid = false
        } else {
            categoryError = nil
        }
        
        return isValid
    }
    
    private func validatePricing() -> Bool {
        var isValid = true
        
        if !validatePrices(day: pricePerDay, week: pricePerWeek, month: pricePerMonth) {
            isValid = false
        }
        if !validateDeposit(deposit) {
            isValid = false
        }
        if minRentalDays <= 0 || maxRentalDays < minRentalDays {
            priceError = "Please enter a valid rental duration range"
            isValid = false
        }
        
        return isValid
    }
    
    private func validateLocationStep() -> Bool {
        var isValid = true
        
        if !validateLocation(location) {
            isValid = false
        }
        if !validateDelivery(isDelivery: isDeliveryAvailable,
                             radiusText: deliveryRadius,
                             feeText: deliveryFee) {
            isValid = false
        }
        
        return isValid
    }
    
    private func validatePhotos() -> Bool {
        if uploadedImageURLs.isEmpty && localImageData.isEmpty {
            imageError = "Please add at least one photo"
            return false
        } else {
            imageError = nil
            return true
        }
    }
    
    private func validateAll() -> Bool {
        validateDetails() &&
        validatePricing() &&
        validateLocationStep() &&
        validatePhotos()
    }
    
    @discardableResult
    private func validateTitle(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            titleError = "Title is required"
            return false
        }
        if trimmed.count < 5 {
            titleError = "Title should be at least 5 characters"
            return false
        }
        if trimmed.count > 120 {
            titleError = "Title is too long"
            return false
        }
        titleError = nil
        return true
    }
    
    @discardableResult
    private func validateDescription(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            descriptionError = "Description is required"
            return false
        }
        if trimmed.count < 20 {
            descriptionError = "Description should be at least 20 characters"
            return false
        }
        descriptionError = nil
        return true
    }
    
    @discardableResult
    private func validatePrices(day: String, week: String, month: String) -> Bool {
        var isValid = true
        
        guard let dayValue = Double(day), dayValue > 0 else {
            priceError = "Please enter a valid per day price"
            return false
        }
        
        if !week.isEmpty, let weekValue = Double(week), weekValue <= 0 {
            priceError = "Weekly price must be greater than 0"
            isValid = false
        }
        
        if !month.isEmpty, let monthValue = Double(month), monthValue <= 0 {
            priceError = "Monthly price must be greater than 0"
            isValid = false
        }
        
        if isValid {
            priceError = nil
        }
        
        return isValid
    }
    
    @discardableResult
    private func validateDeposit(_ value: String) -> Bool {
        guard !value.isEmpty else {
            depositError = nil
            return true
        }
        
        guard let depositValue = Double(value), depositValue >= 0 else {
            depositError = "Please enter a valid deposit amount"
            return false
        }
        
        depositError = nil
        return true
    }
    
    @discardableResult
    private func validateLocation(_ value: Location?) -> Bool {
        guard let location = value, location.isValid else {
            locationError = "Please select a valid location"
            return false
        }
        
        locationError = nil
        return true
    }
    
    @discardableResult
    private func validateDelivery(isDelivery: Bool, radiusText: String, feeText: String) -> Bool {
        guard isDelivery else {
            deliveryError = nil
            return true
        }
        
        guard let radius = Double(radiusText), radius > 0 else {
            deliveryError = "Please enter a valid delivery radius"
            return false
        }
        
        guard let fee = Double(feeText), fee >= 0 else {
            deliveryError = "Please enter a valid delivery fee"
            return false
        }
        
        deliveryError = nil
        return true
    }
    
    private func clearErrors() {
        titleError = nil
        descriptionError = nil
        categoryError = nil
        priceError = nil
        depositError = nil
        locationError = nil
        deliveryError = nil
        imageError = nil
        error = nil
        successMessage = nil
    }
    
    // MARK: - Navigation
    
    func goToNextStep() {
        guard validateCurrentStep() else { return }
        
        switch currentStep {
        case .details:
            currentStep = .pricing
        case .pricing:
            currentStep = .location
        case .location:
            currentStep = .photos
        case .photos:
            currentStep = .review
        case .review:
            break
        }
    }
    
    func goToPreviousStep() {
        switch currentStep {
        case .details:
            break
        case .pricing:
            currentStep = .details
        case .location:
            currentStep = .pricing
        case .photos:
            currentStep = .location
        case .review:
            currentStep = .photos
        }
    }
    
    // MARK: - Actions
    
    /// Save listing as draft (status: .draft)
    func saveAsDraft() async {
        guard let ownerId = authService.currentUser?.id else {
            error = "Please sign in to save listing"
            return
        }
        
        isSavingDraft = true
        error = nil
        
        do {
            // Upload images if needed
            try await uploadImagesIfNeeded()
            
            let item = buildItem(ownerId: ownerId, status: .draft)
            
            let saved: Item
            if isEditMode, let existing = existingItem {
                saved = try await itemService.updateItem(
                    itemId: existing.id,
                    item: item
                )
            } else {
                saved = try await itemService.createItem(item)
            }
            
            existingItem = saved
            isEditMode = true
            isSavingDraft = false
            successMessage = "Draft saved successfully"
            
            print("✅ Draft saved: \(saved.id)")
            
        } catch {
            isSavingDraft = false
            self.error = "Failed to save draft: \(error.localizedDescription)"
            print("❌ Failed to save draft: \(error)")
        }
    }
    
    /// Publish listing (status: .pendingReview or .published)
    func publishListing() async {
        guard let ownerId = authService.currentUser?.id else {
            error = "Please sign in to publish listing"
            return
        }
        
        guard validateAll() else { return }
        
        isPublishing = true
        error = nil
        
        do {
            try await uploadImagesIfNeeded()
            
            let item = buildItem(ownerId: ownerId, status: .pendingReview)
            
            let saved: Item
            if isEditMode, let existing = existingItem {
                saved = try await itemService.updateItem(itemId: existing.id, item: item)
            } else {
                saved = try await itemService.createItem(item)
            }
            
            existingItem = saved
            isEditMode = true
            isPublishing = false
            successMessage = "Listing submitted for review"
            
            print("✅ Listing published (pending review): \(saved.id)")
            
        } catch {
            isPublishing = false
            self.error = "Failed to publish listing: \(error.localizedDescription)"
            print("❌ Failed to publish listing: \(error)")
        }
    }
    
    /// Delete existing listing
    func deleteListing() async {
        guard isEditMode, let item = existingItem else { return }
        
        isLoading = true
        error = nil
        
        do {
            try await itemService.deleteItem(itemId: item.id)
            
            isLoading = false
            successMessage = "Listing deleted"
            
            // Reset form
            configureForCreate()
            isEditMode = false
            existingItem = nil
            
            print("✅ Listing deleted: \(item.id)")
            
        } catch {
            isLoading = false
            self.error = "Failed to delete listing: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Image Handling
    
    /// Add picked image data
    func addImage(data: Data) {
        localImageData.append(data)
        imageError = nil
    }
    
    /// Remove image at index (from local or uploaded)
    func removeImage(at index: Int) {
        if index < uploadedImageURLs.count {
            uploadedImageURLs.remove(at: index)
            if index < uploadedThumbnailURLs.count {
                uploadedThumbnailURLs.remove(at: index)
            }
        } else {
            let localIndex = index - uploadedImageURLs.count
            if localIndex < localImageData.count {
                localImageData.remove(at: localIndex)
            }
        }
    }
    
    private func uploadImagesIfNeeded() async throws {
        guard !localImageData.isEmpty else { return }
        
        let result = try await itemService.uploadImages(
            imageData: localImageData,
            folder: "items"
        )
        
        uploadedImageURLs.append(contentsOf: result.imageURLs)
        uploadedThumbnailURLs.append(contentsOf: result.thumbnailURLs)
        localImageData.removeAll()
    }
    
    // MARK: - Helpers
    
    private func buildItem(ownerId: String, status: ItemStatus) -> Item {
        let day = Double(pricePerDay) ?? 0
        let week = Double(pricePerWeek) ?? 0
        let month = Double(pricePerMonth) ?? 0
        let dep = Double(deposit) ?? 0
        let radius = Double(deliveryRadius) ?? 0
        let fee = Double(deliveryFee) ?? 0
        
        let tags = tagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        let categoryId = selectedCategory?.id ?? ""
        let itemLocation = location ?? Location.default
        
        let now = Date()
        
        let baseId = existingItem?.id ?? UUID().uuidString
        
        return Item(
            id: baseId,
            ownerId: ownerId,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            categoryId: categoryId,
            condition: condition,
            pricePerDay: day,
            pricePerWeek: week > 0 ? week : nil,
            pricePerMonth: month > 0 ? month : nil,
            deposit: dep,
            images: uploadedImageURLs,
            thumbnails: uploadedThumbnailURLs.isEmpty ? nil : uploadedThumbnailURLs,
            location: itemLocation,
            address: address.isEmpty ? itemLocation.fullAddress : address,
            isDeliveryAvailable: isDeliveryAvailable,
            deliveryRadius: isDeliveryAvailable && radius > 0 ? radius : nil,
            deliveryFee: isDeliveryAvailable && fee > 0 ? fee : nil,
            status: status,
            availability: .available,
            minRentalDays: minRentalDays,
            maxRentalDays: maxRentalDays,
            specifications: specifications.isEmpty ? nil : specifications,
            tags: tags,
            viewCount: existingItem?.viewCount ?? 0,
            favoriteCount: existingItem?.favoriteCount ?? 0,
            bookingCount: existingItem?.bookingCount ?? 0,
            averageRating: existingItem?.averageRating ?? 0,
            ratingCount: existingItem?.ratingCount ?? 0,
            isVerified: existingItem?.isVerified ?? false,
            isFeatured: existingItem?.isFeatured ?? false,
            isPremium: existingItem?.isPremium ?? false,
            publishedAt: status == .published || status == .pendingReview ? (existingItem?.publishedAt ?? now) : existingItem?.publishedAt,
            lastRentedAt: existingItem?.lastRentedAt,
            owner: authService.currentUser,
            category: selectedCategory
        )
    }
    
    /// Form completion percentage (rough)
    var completionPercentage: Int {
        var completed = 0
        var total = 6
        
        if !title.isEmpty { completed += 1 }
        if !description.isEmpty { completed += 1 }
        if selectedCategory != nil { completed += 1 }
        if !(pricePerDay.isEmpty) { completed += 1 }
        if !(uploadedImageURLs.isEmpty && localImageData.isEmpty) { completed += 1 }
        if location != nil { completed += 1 }
        
        return Int((Double(completed) / Double(total)) * 100)
    }
}

// MARK: - Listing Step

enum ListingStep: Int, CaseIterable {
    case details
    case pricing
    case location
    case photos
    case review
    
    var title: String {
        switch self {
        case .details: return "Details"
        case .pricing: return "Pricing"
        case .location: return "Location"
        case .photos: return "Photos"
        case .review: return "Review"
        }
    }
    
    var icon: String {
        switch self {
        case .details: return "text.bubble"
        case .pricing: return "indianrupeesign.circle"
        case .location: return "mappin.and.ellipse"
        case .photos: return "photo.on.rectangle"
        case .review: return "checkmark.seal"
        }
    }
}

// MARK: - Item Service Protocol

protocol ItemServiceProtocol {
    func createItem(_ item: Item) async throws -> Item
    func updateItem(itemId: String, item: Item) async throws -> Item
    func deleteItem(itemId: String) async throws
    func uploadImages(imageData: [Data], folder: String) async throws -> ImageUploadResult
}

// MARK: - Image Upload Result

struct ImageUploadResult {
    let imageURLs: [String]
    let thumbnailURLs: [String]
}

// MARK: - Item Service Stub Singleton

class ItemService: ItemServiceProtocol {
    static let shared = ItemService()
    private init() {}
    
    func createItem(_ item: Item) async throws -> Item {
        // Implement with Supabase / backend
        return item
    }
    
    func updateItem(itemId: String, item: Item) async throws -> Item {
        // Implement with Supabase / backend
        return item
    }
    
    func deleteItem(itemId: String) async throws {
        // Implement with Supabase / backend
    }
    
    func uploadImages(imageData: [Data], folder: String) async throws -> ImageUploadResult {
        // Implement upload; for now, return mock URLs
        let urls = imageData.enumerated().map { index in
            "https://example.com/\(folder)/image_\(index).jpg"
        }
        let thumbs = imageData.enumerated().map { index in
            "https://example.com/\(folder)/thumb_image_\(index).jpg"
        }
        return ImageUploadResult(imageURLs: urls, thumbnailURLs: thumbs)
    }
}

// MARK: - Preview Helper

#if DEBUG
extension CreateListingViewModel {
    static var preview: CreateListingViewModel {
        let vm = CreateListingViewModel()
        vm.configureForEdit(item: MockData.camera)
        return vm
    }
}
#endif // DEBUG

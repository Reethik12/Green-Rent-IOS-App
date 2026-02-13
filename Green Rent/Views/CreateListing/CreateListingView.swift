//
//  CreateListingView.swift
//  GreenRent
//
//  Create / edit listing screen
//

import SwiftUI
import PhotosUI

struct CreateListingView: View {
    
    // MARK: - ViewModel
    
    @StateObject private var viewModel: CreateListingViewModel
    
    // Local photo picker state
    @State private var photoItems: [PhotosPickerItem] = []
    
    init(viewModel: CreateListingViewModel = CreateListingViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                
                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        photosSection
                        basicInfoSection
                        pricingSection
                        deliverySection
                        locationSection
                        additionalDetailsSection
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.xl + 20)
                }
                
                bottomBar
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            
            if viewModel.isSubmitting {
                LoadingView(
                    title: viewModel.isEditMode ? "Updating listing..." : "Publishing listing..."
                )
            }
        }
        .alert("Success", isPresented: Binding(
            get: { viewModel.successMessage != nil },
            set: { _ in viewModel.successMessage = nil }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.successMessage ?? "")
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button {
                viewModel.onClose?()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundColor(Theme.Colors.text)
                    .padding(8)
                    .background(Theme.Colors.surface)
                    .clipShape(Circle())
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.isEditMode ? "Edit listing" : "Create listing")
                    .font(Theme.Typography.title3)
                    .foregroundColor(Theme.Colors.text)
                
                Text("Share your item with people around you")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
    }
    
    // MARK: - Photos
    
    private var photosSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Text("Photos")
                        .font(Theme.Typography.subheadline)
                        .foregroundColor(Theme.Colors.text)
                    
                    Spacer()
                    
                    Text("\(viewModel.selectedImages.count)/10")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Text("Add clear photos that show the item from different angles.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.sm) {
                        PhotosPicker(
                            selection: $photoItems,
                            maxSelectionCount: 10,
                            matching: .images
                        ) {
                            VStack(spacing: Theme.Spacing.xs) {
                                Image(systemName: "plus")
                                    .font(.title3)
                                Text("Add photos")
                                    .font(Theme.Typography.caption)
                            }
                            .frame(width: 90, height: 90)
                            .background(Theme.Colors.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                                    .strokeBorder(Theme.Colors.surfaceBorder, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            )
                            .cornerRadius(Theme.Layout.cornerRadiusSM)
                        }
                        
                        ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { index, image in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 90, height: 90)
                                    .clipped()
                                    .cornerRadius(Theme.Layout.cornerRadiusSM)
                                
                                Button {
                                    viewModel.removeImage(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .background(Color.black.opacity(0.3))
                                        .clipShape(Circle())
                                }
                                .offset(x: 4, y: -4)
                            }
                        }
                    }
                }
            }
        }
        .task(id: photoItems) {
            // Load selected photos into the view model
            guard !photoItems.isEmpty else { return }
            await viewModel.loadImages(from: photoItems)
        }
    }
    
    // MARK: - Basic Info
    
    private var basicInfoSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Basic details")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                GRTextField(
                    title: "Title",
                    text: $viewModel.title,
                    placeholder: "eg. Canon DSLR camera with lens",
                    keyboardType: .default
                )
                
                GRTextField(
                    title: "Category",
                    text: Binding(
                        get: { viewModel.selectedCategory?.name ?? "" },
                        set: { _ in }
                    ),
                    placeholder: "Choose category",
                    keyboardType: .default,
                    isReadOnly: true,
                    rightIcon: "chevron.down"
                )
                .onTapGesture {
                    viewModel.onSelectCategory?()
                }
                
                Picker("Condition", selection: $viewModel.condition) {
                    ForEach(ItemCondition.allCases, id: \.self) { condition in
                        Text(condition.displayName)
                            .tag(condition)
                    }
                }
                .pickerStyle(.segmented)
                
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Description")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    TextEditor(text: $viewModel.descriptionText)
                        .font(Theme.Typography.body)
                        .frame(minHeight: 120)
                        .padding(8)
                        .background(Theme.Colors.surface)
                        .cornerRadius(Theme.Layout.cornerRadiusSM)
                }
            }
        }
    }
    
    // MARK: - Pricing
    
    private var pricingSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Pricing")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                HStack(spacing: Theme.Spacing.md) {
                    GRTextField(
                        title: "Price per day",
                        text: Binding(
                            get: { viewModel.pricePerDay == 0 ? "" : String(Int(viewModel.pricePerDay)) },
                            set: { viewModel.pricePerDay = Double($0) ?? 0 }
                        ),
                        placeholder: "eg. 400",
                        keyboardType: .numberPad,
                        prefix: "₹"
                    )
                    
                    GRTextField(
                        title: "Deposit",
                        text: Binding(
                            get: { viewModel.deposit == 0 ? "" : String(Int(viewModel.deposit)) },
                            set: { viewModel.deposit = Double($0) ?? 0 }
                        ),
                        placeholder: "eg. 2000",
                        keyboardType: .numberPad,
                        prefix: "₹"
                    )
                }
                
                DurationPickerView(
                    minDays: $viewModel.minRentalDays,
                    maxDays: $viewModel.maxRentalDays
                )
                
                if let preview = viewModel.previewBreakdown {
                    PriceBreakdownView(
                        title: "Sample 3-day rental",
                        breakdown: preview
                    )
                }
            }
        }
    }
    
    // MARK: - Delivery
    
    private var deliverySection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Pickup & delivery")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                Toggle(isOn: $viewModel.isDeliveryAvailable) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Offer delivery")
                            .font(Theme.Typography.body)
                            .foregroundColor(Theme.Colors.text)
                        Text("Optional. You can charge a delivery fee.")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
                
                if viewModel.isDeliveryAvailable {
                    HStack(spacing: Theme.Spacing.md) {
                        GRTextField(
                            title: "Radius",
                            text: Binding(
                                get: { viewModel.deliveryRadiusKm == 0 ? "" : String(Int(viewModel.deliveryRadiusKm)) },
                                set: { viewModel.deliveryRadiusKm = Double($0) ?? 0 }
                            ),
                            placeholder: "eg. 10",
                            keyboardType: .numberPad,
                            suffix: "km"
                        )
                        
                        GRTextField(
                            title: "Delivery fee",
                            text: Binding(
                                get: { viewModel.deliveryFee == 0 ? "" : String(Int(viewModel.deliveryFee)) },
                                set: { viewModel.deliveryFee = Double($0) ?? 0 }
                            ),
                            placeholder: "eg. 100",
                            keyboardType: .numberPad,
                            prefix: "₹"
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Location
    
    private var locationSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Location")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                GRTextField(
                    title: "Address",
                    text: $viewModel.address,
                    placeholder: "eg. T. Nagar, Chennai",
                    keyboardType: .default
                )
                
                Button {
                    viewModel.onSelectLocation?()
                } label: {
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.subheadline)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.location?.shortAddress ?? "Choose on map")
                                .font(Theme.Typography.body)
                            Text("Use your current location or pick on map")
                                .font(Theme.Typography.caption2)
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.Colors.surface)
                    .cornerRadius(Theme.Layout.cornerRadiusSM)
                }
            }
        }
    }
    
    // MARK: - Additional details
    
    private var additionalDetailsSection: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Additional details")
                    .font(Theme.Typography.subheadline)
                    .foregroundColor(Theme.Colors.text)
                
                GRTextField(
                    title: "Tags (optional)",
                    text: $viewModel.tagsText,
                    placeholder: "eg. camera, canon, video",
                    keyboardType: .default
                )
                
                GRTextField(
                    title: "Notes for renters (optional)",
                    text: $viewModel.notes,
                    placeholder: "eg. Handle with care, bring ID proof",
                    keyboardType: .default
                )
            }
        }
    }
    
    // MARK: - Bottom bar
    
    private var bottomBar: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let error = viewModel.error {
                ErrorView(
                    message: error,
                    retryAction: nil
                )
                .padding(.horizontal, Theme.Spacing.md)
            }
            
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Listing status")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text(viewModel.isEditMode ? "Changes will be reviewed before going live" : "New listing will be reviewed before going live")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                GRButton(
                    title: viewModel.isEditMode ? "Save changes" : "Publish",
                    style: .primary,
                    isLoading: viewModel.isSubmitting,
                    isDisabled: !viewModel.canSubmit || viewModel.isSubmitting
                ) {
                    Task {
                        await viewModel.submit()
                    }
                }
                .frame(width: 140)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(
                Theme.Colors.background
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: -2)
            )
        }
    }
}

// MARK: - Preview

#Preview("Create Listing") {
    NavigationStack {
        CreateListingView(
            viewModel: CreateListingViewModel(
                mode: .create,
                currentUser: MockData.currentUser
            )
        )
    }
}

#Preview("Edit Listing") {
    NavigationStack {
        CreateListingView(
            viewModel: CreateListingViewModel(
                mode: .edit(MockData.camera),
                currentUser: MockData.currentUser
            )
        )
    }
}

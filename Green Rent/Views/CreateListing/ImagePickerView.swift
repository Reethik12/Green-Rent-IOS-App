//
//  ImagePickerView.swift
//  GreenRent
//
//  Reusable image picker with thumbnails
//

import SwiftUI
import PhotosUI

struct ImagePickerView: View {
    
    // MARK: - Props
    
    let title: String
    let subtitle: String?
    let maxSelection: Int
    
    @Binding var images: [UIImage]
    
    // MARK: - Local State
    
    @State private var photoItems: [PhotosPickerItem] = []
    @State private var isLoading = false
    @State private var error: String?
    
    // MARK: - Init
    
    init(
        title: String = "Photos",
        subtitle: String? = "Add clear photos that show the item from different angles.",
        maxSelection: Int = 10,
        images: Binding<[UIImage]>
    ) {
        self.title = title
        self.subtitle = subtitle
        self.maxSelection = maxSelection
        self._images = images
    }
    
    // MARK: - Body
    
    var body: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                
                // Header
                HStack {
                    Text(title)
                        .font(Theme.Typography.subheadline)
                        .foregroundColor(Theme.Colors.text)
                    
                    Spacer()
                    
                    Text("\(images.count)/\(maxSelection)")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                if let error = error {
                    ErrorView(message: error, retryAction: nil)
                }
                
                // Picker + thumbnails
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.sm) {
                        if images.count < maxSelection {
                            PhotosPicker(
                                selection: $photoItems,
                                maxSelectionCount: maxSelection - images.count,
                                matching: .images
                            ) {
                                VStack(spacing: Theme.Spacing.xs) {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(.circular)
                                    } else {
                                        Image(systemName: "plus")
                                            .font(.title3)
                                    }
                                    
                                    Text("Add photos")
                                        .font(Theme.Typography.caption)
                                }
                                .frame(width: 90, height: 90)
                                .background(Theme.Colors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                                        .strokeBorder(
                                            Theme.Colors.surfaceBorder,
                                            style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                                        )
                                )
                                .cornerRadius(Theme.Layout.cornerRadiusSM)
                            }
                        }
                        
                        ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 90, height: 90)
                                    .clipped()
                                    .cornerRadius(Theme.Layout.cornerRadiusSM)
                                
                                Button {
                                    removeImage(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .background(Color.black.opacity(0.3))
                                        .clipShape(Circle())
                                }
                                .padding(4)
                            }
                        }
                    }
                }
            }
        }
        .task(id: photoItems) {
            await loadImages()
        }
    }
    
    // MARK: - Helpers
    
    private func removeImage(at index: Int) {
        guard images.indices.contains(index) else { return }
        images.remove(at: index)
    }
    
    private func loadImages() async {
        guard !photoItems.isEmpty else { return }
        isLoading = true
        error = nil
        
        var newImages: [UIImage] = []
        
        for item in photoItems {
            do {
                if let data = try await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    newImages.append(image)
                }
            } catch {
                // Ignore individual failures, show generic error
                self.error = "Some photos could not be loaded. Please try again."
            }
        }
        
        // Append but respect maxSelection
        let availableSlots = maxSelection - images.count
        if availableSlots > 0 {
            images.append(contentsOf: newImages.prefix(availableSlots))
        }
        
        photoItems = []
        isLoading = false
    }
}

// MARK: - Preview

#Preview("Image Picker") {
    struct ImagePickerPreviewWrapper: View {
        @State private var images: [UIImage] = []
        
        var body: some View {
            VStack {
                ImagePickerView(images: $images)
                Spacer()
            }
            .padding()
            .background(Theme.Colors.background)
        }
    }
    
    return ImagePickerPreviewWrapper()
}

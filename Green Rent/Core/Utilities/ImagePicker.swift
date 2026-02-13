//
//  ImagePicker.swift
//  GreenRent
//
//  Image picker utility for camera and photo library
//

import SwiftUI
import UIKit
import PhotosUI

// MARK: - Image Picker

struct ImagePicker: UIViewControllerRepresentable {
    
    @Binding var image: UIImage?
    @Binding var isPresented: Bool
    
    let sourceType: UIImagePickerController.SourceType
    let allowsEditing: Bool
    let onImagePicked: ((UIImage?) -> Void)?
    
    init(
        image: Binding<UIImage?>,
        isPresented: Binding<Bool>,
        sourceType: UIImagePickerController.SourceType = .photoLibrary,
        allowsEditing: Bool = false,
        onImagePicked: ((UIImage?) -> Void)? = nil
    ) {
        self._image = image
        self._isPresented = isPresented
        self.sourceType = sourceType
        self.allowsEditing = allowsEditing
        self.onImagePicked = onImagePicked
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = allowsEditing
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage
            parent.image = image
            parent.onImagePicked?(image)
            parent.isPresented = false
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.isPresented = false
        }
    }
}

// MARK: - PHPicker (iOS 14+)

@available(iOS 14, *)
struct PHImagePicker: UIViewControllerRepresentable {
    
    @Binding var images: [UIImage]
    @Binding var isPresented: Bool
    
    let selectionLimit: Int
    let filter: PHPickerFilter
    let onImagesPicked: (([UIImage]) -> Void)?
    
    init(
        images: Binding<[UIImage]>,
        isPresented: Binding<Bool>,
        selectionLimit: Int = 1,
        filter: PHPickerFilter = .images,
        onImagesPicked: (([UIImage]) -> Void)? = nil
    ) {
        self._images = images
        self._isPresented = isPresented
        self.selectionLimit = selectionLimit
        self.filter = filter
        self.onImagesPicked = onImagesPicked
    }
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.selectionLimit = selectionLimit
        configuration.filter = filter
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PHImagePicker
        
        init(_ parent: PHImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.isPresented = false
            
            guard !results.isEmpty else { return }
            
            var loadedImages: [UIImage] = []
            let group = DispatchGroup()
            
            for result in results {
                group.enter()
                
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                    defer { group.leave() }
                    
                    if let error = error {
                        print("❌ Error loading image: \(error.localizedDescription)")
                        return
                    }
                    
                    if let image = object as? UIImage {
                        loadedImages.append(image)
                    }
                }
            }
            
            group.notify(queue: .main) {
                self.parent.images = loadedImages
                self.parent.onImagesPicked?(loadedImages)
            }
        }
    }
}

// MARK: - Image Source Action Sheet

struct ImageSourcePicker: View {
    
    @Binding var isPresented: Bool
    @Binding var selectedImage: UIImage?
    @Binding var showCamera: Bool
    @Binding var showPhotoLibrary: Bool
    
    let allowsMultiple: Bool
    let onImageSelected: ((UIImage) -> Void)?
    
    init(
        isPresented: Binding<Bool>,
        selectedImage: Binding<UIImage?>,
        showCamera: Binding<Bool>,
        showPhotoLibrary: Binding<Bool>,
        allowsMultiple: Bool = false,
        onImageSelected: ((UIImage) -> Void)? = nil
    ) {
        self._isPresented = isPresented
        self._selectedImage = selectedImage
        self._showCamera = showCamera
        self._showPhotoLibrary = showPhotoLibrary
        self.allowsMultiple = allowsMultiple
        self.onImageSelected = onImageSelected
    }
    
    var body: some View {
        EmptyView()
            .actionSheet(isPresented: $isPresented) {
                ActionSheet(
                    title: Text("Select Photo Source"),
                    message: Text(allowsMultiple ? "Choose multiple photos from library or take a new photo" : "Choose a photo source"),
                    buttons: [
                        .default(Text("Camera")) {
                            if checkCameraPermission() {
                                showCamera = true
                            }
                        },
                        .default(Text("Photo Library")) {
                            if checkPhotoLibraryPermission() {
                                showPhotoLibrary = true
                            }
                        },
                        .cancel()
                    ]
                )
            }
    }
    
    private func checkCameraPermission() -> Bool {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            print("⚠️ Camera not available")
            return false
        }
        
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if granted {
                    DispatchQueue.main.async {
                        showCamera = true
                    }
                }
            }
            return false
        case .denied, .restricted:
            print("⚠️ Camera permission denied")
            // Show alert to open settings
            return false
        @unknown default:
            return false
        }
    }
    
    private func checkPhotoLibraryPermission() -> Bool {
        let status = PHPhotoLibrary.authorizationStatus()
        
        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { newStatus in
                if newStatus == .authorized || newStatus == .limited {
                    DispatchQueue.main.async {
                        showPhotoLibrary = true
                    }
                }
            }
            return false
        case .denied, .restricted:
            print("⚠️ Photo library permission denied")
            // Show alert to open settings
            return false
        @unknown default:
            return false
        }
    }
}

// MARK: - Multiple Image Picker Manager

class MultipleImagePickerManager: ObservableObject {
    
    @Published var images: [UIImage] = []
    @Published var showImagePicker = false
    @Published var showCamera = false
    
    let maxImages: Int
    let requiredImages: Int
    
    init(maxImages: Int = 10, requiredImages: Int = 3) {
        self.maxImages = maxImages
        self.requiredImages = requiredImages
    }
    
    var canAddMoreImages: Bool {
        images.count < maxImages
    }
    
    var hasRequiredImages: Bool {
        images.count >= requiredImages
    }
    
    var remainingImages: Int {
        max(0, maxImages - images.count)
    }
    
    func addImage(_ image: UIImage) {
        guard canAddMoreImages else {
            print("⚠️ Maximum images reached")
            return
        }
        images.append(image)
    }
    
    func addImages(_ newImages: [UIImage]) {
        let availableSlots = maxImages - images.count
        let imagesToAdd = Array(newImages.prefix(availableSlots))
        images.append(contentsOf: imagesToAdd)
    }
    
    func removeImage(at index: Int) {
        guard index < images.count else { return }
        images.remove(at: index)
    }
    
    func moveImage(from: Int, to: Int) {
        guard from < images.count, to < images.count else { return }
        let image = images.remove(at: from)
        images.insert(image, at: to)
    }
    
    func clear() {
        images.removeAll()
    }
    
    func validateImages() -> [String] {
        var errors: [String] = []
        
        if images.count < requiredImages {
            errors.append("Please add at least \(requiredImages) images")
        }
        
        for (index, image) in images.enumerated() {
            if !image.isValidListingImage {
                if let error = image.validationError {
                    errors.append("Image \(index + 1): \(error)")
                }
            }
        }
        
        return errors
    }
}

// MARK: - Image Picker View Modifier

extension View {
    
    func imagePicker(
        image: Binding<UIImage?>,
        isPresented: Binding<Bool>,
        sourceType: UIImagePickerController.SourceType = .photoLibrary,
        allowsEditing: Bool = false,
        onImagePicked: ((UIImage?) -> Void)? = nil
    ) -> some View {
        self.sheet(isPresented: isPresented) {
            ImagePicker(
                image: image,
                isPresented: isPresented,
                sourceType: sourceType,
                allowsEditing: allowsEditing,
                onImagePicked: onImagePicked
            )
        }
    }
    
    @available(iOS 14, *)
    func phImagePicker(
        images: Binding<[UIImage]>,
        isPresented: Binding<Bool>,
        selectionLimit: Int = 1,
        onImagesPicked: (([UIImage]) -> Void)? = nil
    ) -> some View {
        self.sheet(isPresented: isPresented) {
            PHImagePicker(
                images: images,
                isPresented: isPresented,
                selectionLimit: selectionLimit,
                onImagesPicked: onImagesPicked
            )
        }
    }
}

// MARK: - Image Selection Button Component

struct ImageSelectionButton: View {
    
    let title: String
    let icon: String
    let count: Int
    let maxCount: Int
    let action: () -> Void
    
    init(
        title: String = "Add Photos",
        icon: String = "photo.on.rectangle.angled",
        count: Int = 0,
        maxCount: Int = 10,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.count = count
        self.maxCount = maxCount
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(Theme.Colors.primary)
                
                Text(title)
                    .font(Theme.Typography.body)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.Colors.text)
                
                if count > 0 {
                    Text("\(count) of \(maxCount) photos")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.xl)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(
                        style: StrokeStyle(lineWidth: 2, dash: [5])
                    )
                    .foregroundColor(Theme.Colors.primary.opacity(0.5))
            )
        }
        .disabled(count >= maxCount)
        .opacity(count >= maxCount ? 0.5 : 1)
    }
}

// MARK: - Image Grid View Component

struct ImageGridView: View {
    
    @Binding var images: [UIImage]
    
    let columns: Int
    let spacing: CGFloat
    let onRemove: ((Int) -> Void)?
    let onReorder: ((Int, Int) -> Void)?
    
    init(
        images: Binding<[UIImage]>,
        columns: Int = 3,
        spacing: CGFloat = Theme.Spacing.sm,
        onRemove: ((Int) -> Void)? = nil,
        onReorder: ((Int, Int) -> Void)? = nil
    ) {
        self._images = images
        self.columns = columns
        self.spacing = spacing
        self.onRemove = onRemove
        self.onReorder = onReorder
    }
    
    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns),
            spacing: spacing
        ) {
            ForEach(images.indices, id: \.self) { index in
                ImageGridItem(
                    image: images[index],
                    index: index,
                    isPrimary: index == 0,
                    onRemove: {
                        onRemove?(index)
                    }
                )
            }
        }
    }
}

struct ImageGridItem: View {
    
    let image: UIImage
    let index: Int
    let isPrimary: Bool
    let onRemove: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 120)
                .clipped()
                .cornerRadius(Theme.Layout.cornerRadiusSM)
            
            // Primary badge
            if isPrimary {
                Text("Primary")
                    .font(Theme.Typography.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Theme.Colors.primary)
                    .cornerRadius(4)
                    .padding(6)
            }
            
            // Remove button
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(0.5))
                            .frame(width: 24, height: 24)
                    )
            }
            .padding(6)
            .offset(x: isPrimary ? 0 : 0, y: isPrimary ? 30 : 0)
        }
    }
}

// MARK: - Permission Alert Helper

struct PermissionAlertModifier: ViewModifier {
    
    @Binding var showAlert: Bool
    let permissionType: PermissionType
    
    enum PermissionType {
        case camera
        case photoLibrary
        
        var title: String {
            switch self {
            case .camera:
                return "Camera Access Required"
            case .photoLibrary:
                return "Photo Library Access Required"
            }
        }
        
        var message: String {
            switch self {
            case .camera:
                return "Please allow camera access in Settings to take photos."
            case .photoLibrary:
                return "Please allow photo library access in Settings to select photos."
            }
        }
    }
    
    func body(content: Content) -> some View {
        content
            .alert(permissionType.title, isPresented: $showAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Open Settings") {
                    openSettings()
                }
            } message: {
                Text(permissionType.message)
            }
    }
    
    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

extension View {
    func permissionAlert(isPresented: Binding<Bool>, type: PermissionAlertModifier.PermissionType) -> some View {
        self.modifier(PermissionAlertModifier(showAlert: isPresented, permissionType: type))
    }
}

// MARK: - Preview

#Preview("Image Picker") {
    struct ImagePickerPreview: View {
        @State private var image: UIImage?
        @State private var showImagePicker = false
        @State private var showCamera = false
        @State private var showPhotoLibrary = false
        @State private var showSourcePicker = false
        
        var body: some View {
            VStack(spacing: 20) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .cornerRadius(12)
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 200)
                        .cornerRadius(12)
                        .overlay(
                            Text("No image selected")
                                .foregroundColor(.secondary)
                        )
                }
                
                Button("Select Image") {
                    showSourcePicker = true
                }
                .themedPrimaryButton()
                .padding(.horizontal)
            }
            .padding()
            .imagePicker(
                image: $image,
                isPresented: $showCamera,
                sourceType: .camera
            )
            .imagePicker(
                image: $image,
                isPresented: $showPhotoLibrary,
                sourceType: .photoLibrary
            )
            .sheet(isPresented: $showSourcePicker) {
                ImageSourcePicker(
                    isPresented: $showSourcePicker,
                    selectedImage: $image,
                    showCamera: $showCamera,
                    showPhotoLibrary: $showPhotoLibrary
                )
            }
        }
    }
    
    return ImagePickerPreview()
}

#Preview("Multiple Image Picker") {
    struct MultipleImagePickerPreview: View {
        @StateObject private var pickerManager = MultipleImagePickerManager()
        
        var body: some View {
            ScrollView {
                VStack(spacing: 20) {
                    ImageSelectionButton(
                        count: pickerManager.images.count,
                        maxCount: pickerManager.maxImages
                    ) {
                        pickerManager.showImagePicker = true
                    }
                    
                    if !pickerManager.images.isEmpty {
                        ImageGridView(
                            images: $pickerManager.images,
                            onRemove: { index in
                                pickerManager.removeImage(at: index)
                            }
                        )
                    }
                    
                    if !pickerManager.hasRequiredImages {
                        Text("Add at least \(pickerManager.requiredImages) images")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.error)
                    }
                }
                .padding()
            }
            .phImagePicker(
                images: $pickerManager.images,
                isPresented: $pickerManager.showImagePicker,
                selectionLimit: pickerManager.remainingImages
            )
        }
    }
    
    return MultipleImagePickerPreview()
}

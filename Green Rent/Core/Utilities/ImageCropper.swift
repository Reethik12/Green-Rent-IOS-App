//
//  ImageCropper.swift
//  GreenRent
//
//  Image cropping utility with custom crop interface
//

import SwiftUI
import UIKit

// MARK: - Image Cropper View

struct ImageCropper: UIViewControllerRepresentable {
    
    @Binding var image: UIImage?
    @Binding var isPresented: Bool
    
    let aspectRatio: CGFloat?
    let allowsEditing: Bool
    let onComplete: (UIImage?) -> Void
    
    init(
        image: Binding<UIImage?>,
        isPresented: Binding<Bool>,
        aspectRatio: CGFloat? = nil,
        allowsEditing: Bool = true,
        onComplete: @escaping (UIImage?) -> Void
    ) {
        self._image = image
        self._isPresented = isPresented
        self.aspectRatio = aspectRatio
        self.allowsEditing = allowsEditing
        self.onComplete = onComplete
    }
    
    func makeUIViewController(context: Context) -> ImageCropViewController {
        let controller = ImageCropViewController()
        controller.image = image
        controller.aspectRatio = aspectRatio
        controller.delegate = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: ImageCropViewController, context: Context) {
        uiViewController.image = image
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, ImageCropViewControllerDelegate {
        let parent: ImageCropper
        
        init(_ parent: ImageCropper) {
            self.parent = parent
        }
        
        func imageCropViewControllerDidCrop(_ image: UIImage?) {
            parent.onComplete(image)
            parent.isPresented = false
        }
        
        func imageCropViewControllerDidCancel() {
            parent.isPresented = false
        }
    }
}

// MARK: - Image Crop View Controller

protocol ImageCropViewControllerDelegate: AnyObject {
    func imageCropViewControllerDidCrop(_ image: UIImage?)
    func imageCropViewControllerDidCancel()
}

class ImageCropViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var delegate: ImageCropViewControllerDelegate?
    
    var image: UIImage? {
        didSet {
            updateImageView()
        }
    }
    
    var aspectRatio: CGFloat?
    
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()
    private let cropOverlay = CropOverlayView()
    private let toolbar = UIToolbar()
    
    private var minimumZoomScale: CGFloat = 1.0
    private var maximumZoomScale: CGFloat = 3.0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        updateImageView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        configureCropFrame()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // Configure scroll view
        scrollView.delegate = self
        scrollView.minimumZoomScale = minimumZoomScale
        scrollView.maximumZoomScale = maximumZoomScale
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.clipsToBounds = false
        view.addSubview(scrollView)
        
        // Configure image view
        imageView.contentMode = .scaleAspectFit
        scrollView.addSubview(imageView)
        
        // Configure crop overlay
        cropOverlay.backgroundColor = .clear
        view.addSubview(cropOverlay)
        
        // Configure toolbar
        toolbar.barStyle = .black
        toolbar.isTranslucent = true
        view.addSubview(toolbar)
        
        setupToolbarButtons()
    }
    
    private func setupToolbarButtons() {
        let cancelButton = UIBarButtonItem(
            title: "Cancel",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        cancelButton.tintColor = .white
        
        let flexSpace = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil,
            action: nil
        )
        
        let rotateButton = UIBarButtonItem(
            image: UIImage(systemName: "rotate.right"),
            style: .plain,
            target: self,
            action: #selector(rotateTapped)
        )
        rotateButton.tintColor = .white
        
        let resetButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.counterclockwise"),
            style: .plain,
            target: self,
            action: #selector(resetTapped)
        )
        resetButton.tintColor = .white
        
        let cropButton = UIBarButtonItem(
            title: "Crop",
            style: .done,
            target: self,
            action: #selector(cropTapped)
        )
        cropButton.tintColor = Theme.Colors.primary.uiColor
        
        toolbar.setItems([
            cancelButton,
            flexSpace,
            resetButton,
            rotateButton,
            flexSpace,
            cropButton
        ], animated: false)
    }
    
    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        cropOverlay.translatesAutoresizingMaskIntoConstraints = false
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: toolbar.topAnchor),
            
            cropOverlay.topAnchor.constraint(equalTo: scrollView.topAnchor),
            cropOverlay.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            cropOverlay.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            cropOverlay.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Image Handling
    
    private func updateImageView() {
        guard let image = image else { return }
        imageView.image = image
        imageView.frame = CGRect(origin: .zero, size: image.size)
        scrollView.contentSize = image.size
        configureCropFrame()
    }
    
    private func configureCropFrame() {
        guard let image = image else { return }
        
        let imageSize = image.size
        let scrollViewSize = scrollView.bounds.size
        
        // Calculate crop frame based on aspect ratio
        let cropFrame: CGRect
        if let aspectRatio = aspectRatio {
            let cropWidth = scrollViewSize.width - 40
            let cropHeight = cropWidth / aspectRatio
            cropFrame = CGRect(
                x: 20,
                y: (scrollViewSize.height - cropHeight) / 2,
                width: cropWidth,
                height: cropHeight
            )
        } else {
            // Default square crop
            let cropSize = min(scrollViewSize.width, scrollViewSize.height) - 40
            cropFrame = CGRect(
                x: (scrollViewSize.width - cropSize) / 2,
                y: (scrollViewSize.height - cropSize) / 2,
                width: cropSize,
                height: cropSize
            )
        }
        
        cropOverlay.cropFrame = cropFrame
        
        // Calculate zoom scales
        let widthScale = cropFrame.width / imageSize.width
        let heightScale = cropFrame.height / imageSize.height
        minimumZoomScale = max(widthScale, heightScale)
        scrollView.minimumZoomScale = minimumZoomScale
        scrollView.maximumZoomScale = minimumZoomScale * 3
        
        // Set initial zoom
        scrollView.zoomScale = minimumZoomScale
        centerScrollViewContents()
    }
    
    private func centerScrollViewContents() {
        let boundsSize = scrollView.bounds.size
        var contentsFrame = imageView.frame
        
        if contentsFrame.size.width < boundsSize.width {
            contentsFrame.origin.x = (boundsSize.width - contentsFrame.size.width) / 2
        } else {
            contentsFrame.origin.x = 0
        }
        
        if contentsFrame.size.height < boundsSize.height {
            contentsFrame.origin.y = (boundsSize.height - contentsFrame.size.height) / 2
        } else {
            contentsFrame.origin.y = 0
        }
        
        imageView.frame = contentsFrame
    }
    
    // MARK: - Actions
    
    @objc private func cancelTapped() {
        delegate?.imageCropViewControllerDidCancel()
    }
    
    @objc private func cropTapped() {
        guard let image = image else {
            delegate?.imageCropViewControllerDidCrop(nil)
            return
        }
        
        let croppedImage = cropImage(image)
        delegate?.imageCropViewControllerDidCrop(croppedImage)
    }
    
    @objc private func rotateTapped() {
        guard let currentImage = image else { return }
        
        // Rotate image 90 degrees clockwise
        let rotatedImage = currentImage.rotated(by: .pi / 2)
        image = rotatedImage
    }
    
    @objc private func resetTapped() {
        scrollView.zoomScale = minimumZoomScale
        centerScrollViewContents()
    }
    
    // MARK: - Cropping
    
    private func cropImage(_ image: UIImage) -> UIImage? {
        guard let cropFrame = cropOverlay.cropFrame else { return image }
        
        // Calculate the crop rect in image coordinates
        let scale = image.size.width / imageView.frame.width
        let zoomScale = scrollView.zoomScale
        
        let cropRect = CGRect(
            x: (scrollView.contentOffset.x + cropFrame.origin.x - imageView.frame.origin.x) * scale / zoomScale,
            y: (scrollView.contentOffset.y + cropFrame.origin.y - imageView.frame.origin.y) * scale / zoomScale,
            width: cropFrame.width * scale / zoomScale,
            height: cropFrame.height * scale / zoomScale
        )
        
        // Crop the image
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return image
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

// MARK: - UIScrollViewDelegate

extension ImageCropViewController: UIScrollViewDelegate {
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerScrollViewContents()
    }
}

// MARK: - Crop Overlay View

class CropOverlayView: UIView {
    
    var cropFrame: CGRect? {
        didSet {
            setNeedsDisplay()
        }
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(),
              let cropFrame = cropFrame else { return }
        
        // Draw dark overlay outside crop area
        context.setFillColor(UIColor.black.withAlphaComponent(0.6).cgColor)
        context.fill(rect)
        
        // Clear crop area
        context.clear(cropFrame)
        
        // Draw crop frame border
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(2)
        context.stroke(cropFrame)
        
        // Draw grid lines
        drawGrid(in: cropFrame, context: context)
        
        // Draw corner handles
        drawCornerHandles(in: cropFrame, context: context)
    }
    
    private func drawGrid(in frame: CGRect, context: CGContext) {
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.5).cgColor)
        context.setLineWidth(1)
        
        // Vertical lines
        let verticalSpacing = frame.width / 3
        for i in 1..<3 {
            let x = frame.origin.x + CGFloat(i) * verticalSpacing
            context.move(to: CGPoint(x: x, y: frame.origin.y))
            context.addLine(to: CGPoint(x: x, y: frame.origin.y + frame.height))
        }
        
        // Horizontal lines
        let horizontalSpacing = frame.height / 3
        for i in 1..<3 {
            let y = frame.origin.y + CGFloat(i) * horizontalSpacing
            context.move(to: CGPoint(x: frame.origin.x, y: y))
            context.addLine(to: CGPoint(x: frame.origin.x + frame.width, y: y))
        }
        
        context.strokePath()
    }
    
    private func drawCornerHandles(in frame: CGRect, context: CGContext) {
        let handleSize: CGFloat = 20
        let handleThickness: CGFloat = 3
        
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(handleThickness)
        
        let corners = [
            CGPoint(x: frame.minX, y: frame.minY), // Top-left
            CGPoint(x: frame.maxX, y: frame.minY), // Top-right
            CGPoint(x: frame.minX, y: frame.maxY), // Bottom-left
            CGPoint(x: frame.maxX, y: frame.maxY)  // Bottom-right
        ]
        
        for (index, corner) in corners.enumerated() {
            let isLeft = index % 2 == 0
            let isTop = index < 2
            
            // Horizontal line
            context.move(to: corner)
            context.addLine(to: CGPoint(
                x: corner.x + (isLeft ? handleSize : -handleSize),
                y: corner.y
            ))
            
            // Vertical line
            context.move(to: corner)
            context.addLine(to: CGPoint(
                x: corner.x,
                y: corner.y + (isTop ? handleSize : -handleSize)
            ))
        }
        
        context.strokePath()
    }
}

// MARK: - UIImage Rotation Extension

extension UIImage {
    
    func rotated(by angle: CGFloat) -> UIImage {
        let rotatedSize = CGRect(origin: .zero, size: size)
            .applying(CGAffineTransform(rotationAngle: angle))
            .integral.size
        
        UIGraphicsBeginImageContextWithOptions(rotatedSize, false, scale)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return self }
        
        let origin = CGPoint(x: rotatedSize.width / 2, y: rotatedSize.height / 2)
        context.translateBy(x: origin.x, y: origin.y)
        context.rotate(by: angle)
        
        draw(in: CGRect(
            x: -size.width / 2,
            y: -size.height / 2,
            width: size.width,
            height: size.height
        ))
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }
}

// MARK: - Color Extension

extension Color {
    var uiColor: UIColor {
        UIColor(self)
    }
}

// MARK: - SwiftUI Wrapper with Modifiers

extension View {
    
    func imageCropper(
        image: Binding<UIImage?>,
        isPresented: Binding<Bool>,
        aspectRatio: CGFloat? = nil,
        onComplete: @escaping (UIImage?) -> Void
    ) -> some View {
        self.sheet(isPresented: isPresented) {
            ImageCropper(
                image: image,
                isPresented: isPresented,
                aspectRatio: aspectRatio,
                onComplete: onComplete
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Preset Aspect Ratios

extension ImageCropper {
    
    enum AspectRatio {
        case square
        case wide16x9
        case portrait4x3
        case custom(CGFloat)
        
        var value: CGFloat {
            switch self {
            case .square:
                return 1.0
            case .wide16x9:
                return 16.0 / 9.0
            case .portrait4x3:
                return 4.0 / 3.0
            case .custom(let ratio):
                return ratio
            }
        }
    }
}

// MARK: - Preview

#Preview("Image Cropper") {
    struct ImageCropperPreview: View {
        @State private var image: UIImage? = UIImage(systemName: "photo")
        @State private var showCropper = false
        @State private var croppedImage: UIImage?
        
        var body: some View {
            VStack(spacing: 20) {
                if let croppedImage = croppedImage {
                    Image(uiImage: croppedImage)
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
                            Text("No image cropped")
                                .foregroundColor(.secondary)
                        )
                }
                
                Button("Open Cropper") {
                    // In real app, load an actual image here
                    showCropper = true
                }
                .themedPrimaryButton()
                .padding(.horizontal)
            }
            .padding()
            .imageCropper(
                image: $image,
                isPresented: $showCropper,
                aspectRatio: ImageCropper.AspectRatio.square.value
            ) { croppedImg in
                croppedImage = croppedImg
            }
        }
    }
    
    return ImageCropperPreview()
}

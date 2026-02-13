//
//  ImageCarouselView.swift
//  GreenRent
//
//  Reusable image carousel for item listings
//

import SwiftUI

struct ImageCarouselView: View {
    
    // MARK: - Props
    
    let images: [String]
    var height: CGFloat = 260
    var showIndexBadge: Bool = true
    var cornerRadius: CGFloat = Theme.Layout.cornerRadiusXL
    var onTap: ((Int) -> Void)? = nil
    
    // MARK: - State
    
    @State private var selection: Int = 0
    
    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if images.isEmpty {
                placeholderView
            } else {
                TabView(selection: $selection) {
                    ForEach(images.indices, id: \.self) { index in
                        ZStack {
                            Color.black.opacity(0.04)
                            
                            imageView(for: images[index])
                                .clipped()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            onTap?(index)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            
            if !images.isEmpty {
                overlayContent
            }
        }
        .frame(height: height)
        .background(Theme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Theme.Colors.border.opacity(0.7), lineWidth: 0.8)
        )
    }
    
    // MARK: - Views
    
    private var placeholderView: some View {
        ZStack {
            Theme.Colors.surfaceSecondary
            
            VStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("No images available")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    private func imageView(for source: String) -> some View {
        Group {
            if let url = URL(string: source), source.lowercased().hasPrefix("http") {
                // Remote image
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .progressViewStyle(.circular)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.title2)
                            .foregroundColor(Theme.Colors.error)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                // Local asset name
                Image(source)
                    .resizable()
                    .scaledToFill()
            }
        }
    }
    
    private var overlayContent: some View {
        ZStack(alignment: .topTrailing) {
            // Gradient bottom for dots
            LinearGradient(
                colors: [
                    .clear,
                    Color.black.opacity(0.45)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 72)
            .frame(maxHeight: .infinity, alignment: .bottom)
            
            VStack(spacing: Theme.Spacing.sm) {
                if showIndexBadge {
                    HStack {
                        Spacer()
                        indexBadge
                    }
                }
                
                Spacer()
                
                pageIndicators
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .foregroundColor(.white)
    }
    
    private var indexBadge: some View {
        Text("\(selection + 1) / \(images.count)")
            .font(Theme.Typography.caption2)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
    }
    
    private var pageIndicators: some View {
        HStack(spacing: 6) {
            ForEach(images.indices, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(index == selection ? Color.white : Color.white.opacity(0.35))
                    .frame(width: index == selection ? 18 : 6, height: 6)
            }
        }
        .padding(.bottom, Theme.Spacing.xs)
    }
}

// MARK: - Preview

#Preview("Image Carousel") {
    VStack(spacing: Theme.Spacing.lg) {
        ImageCarouselView(
            images: MockData.camera.images,
            height: 260
        )
        
        ImageCarouselView(
            images: [],
            height: 180,
            showIndexBadge: false
        )
    }
    .padding()
    .background(Theme.Colors.background)
}

//
//  CategoryChipsView.swift
//  GreenRent
//
//  Horizontal selectable chips for choosing item categories
//

import SwiftUI

struct CategoryChipsView: View {
    
    // MARK: - Props
    
    let categories: [Category]
    @Binding var selectedCategory: Category?
    
    var allowNone: Bool = false
    var scrollToSelected: Bool = true
    
    // MARK: - Body
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                
                if allowNone {
                    chip(
                        label: "All",
                        isSelected: selectedCategory == nil
                    ) {
                        withAnimation(.spring()) {
                            selectedCategory = nil
                        }
                    }
                }
                
                ForEach(categories) { category in
                    chip(
                        label: category.name,
                        icon: category.icon,
                        isSelected: selectedCategory == category
                    ) {
                        withAnimation(.spring()) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
    }
    
    // MARK: - Chip Builder
    
    private func chip(
        label: String,
        icon: String? = nil,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                
                Text(label)
                    .font(Theme.Typography.caption)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? Theme.Colors.primary
                    : Theme.Colors.surfaceSecondary
            )
            .foregroundColor(
                isSelected
                    ? .white
                    : Theme.Colors.text
            )
            .clipShape(Capsule())
            .shadow(
                color: isSelected ? Theme.Colors.primary.opacity(0.25) : .clear,
                radius: isSelected ? 4 : 0,
                y: isSelected ? 2 : 0
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Model (Reminder)

struct Category: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let icon: String
    let colorHex: String?
    
    init(id: String = UUID().uuidString, name: String, icon: String, colorHex: String? = nil) {
        self.id = id
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
    }
}

// MARK: - Preview

#Preview("Category Chips") {
    CategoryChipsView(
        categories: [
            Category(name: "Cameras", icon: "camera.fill"),
            Category(name: "Gaming", icon: "gamecontroller.fill"),
            Category(name: "Tools", icon: "wrench.and.screwdriver.fill"),
            Category(name: "Music", icon: "guitars.fill"),
            Category(name: "Sports", icon: "sportscourt.fill")
        ],
        selectedCategory: .constant(nil),
        allowNone: true
    )
    .padding()
    .background(Theme.Colors.background)
}

//
//  Category.swift
//  GreenRent
//
//  Category model for item classification
//

import Foundation
import SwiftUI

// MARK: - Category Model

struct Category: Identifiable, Codable, Equatable, Hashable {
    
    // MARK: - Properties
    
    let id: String
    var name: String
    var slug: String
    var description: String?
    var icon: String
    var color: String
    var parentId: String?
    var sortOrder: Int
    var isActive: Bool
    var itemCount: Int
    
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var subcategories: [Category]?
    var parent: Category?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case slug
        case description
        case icon
        case color
        case parentId = "parent_id"
        case sortOrder = "sort_order"
        case isActive = "is_active"
        case itemCount = "item_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        name: String,
        slug: String,
        description: String? = nil,
        icon: String,
        color: String,
        parentId: String? = nil,
        sortOrder: Int = 0,
        isActive: Bool = true,
        itemCount: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        subcategories: [Category]? = nil,
        parent: Category? = nil
    ) {
        self.id = id
        self.name = name
        self.slug = slug
        self.description = description
        self.icon = icon
        self.color = color
        self.parentId = parentId
        self.sortOrder = sortOrder
        self.isActive = isActive
        self.itemCount = itemCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.subcategories = subcategories
        self.parent = parent
    }
    
    // MARK: - Computed Properties
    
    /// Color object from hex string
    var colorValue: Color {
        Color(hex: color)
    }
    
    /// Is this a parent category (has subcategories)
    var isParent: Bool {
        subcategories?.isEmpty == false
    }
    
    /// Is this a subcategory (has parent)
    var isSubcategory: Bool {
        parentId != nil
    }
    
    /// Display name with item count
    var displayNameWithCount: String {
        "\(name) (\(itemCount))"
    }
    
    /// Icon image
    var iconImage: Image {
        Image(systemName: icon)
    }
}

// MARK: - Predefined Categories

extension Category {
    
    /// All predefined categories
    static let predefined: [Category] = [
        .electronics,
        .furniture,
        .tools,
        .sports,
        .books,
        .appliances,
        .vehicles,
        .clothing,
        .garden,
        .baby,
        .gaming,
        .music,
        .photo,
        .camping,
        .party,
        .other
    ]
    
    /// Popular categories (subset)
    static let popular: [Category] = [
        .electronics,
        .furniture,
        .tools,
        .sports,
        .appliances
    ]
    
    // MARK: - Individual Categories
    
    static let electronics = Category(
        id: "cat_electronics",
        name: "Electronics",
        slug: "electronics",
        description: "Gadgets, devices, and electronic equipment",
        icon: "laptopcomputer",
        color: "#007AFF",
        sortOrder: 1
    )
    
    static let furniture = Category(
        id: "cat_furniture",
        name: "Furniture",
        slug: "furniture",
        description: "Home and office furniture",
        icon: "chair.fill",
        color: "#FF9500",
        sortOrder: 2
    )
    
    static let tools = Category(
        id: "cat_tools",
        name: "Tools",
        slug: "tools",
        description: "Hand tools, power tools, and equipment",
        icon: "hammer.fill",
        color: "#FF3B30",
        sortOrder: 3
    )
    
    static let sports = Category(
        id: "cat_sports",
        name: "Sports",
        slug: "sports",
        description: "Sports equipment and gear",
        icon: "sportscourt.fill",
        color: "#34C759",
        sortOrder: 4
    )
    
    static let books = Category(
        id: "cat_books",
        name: "Books",
        slug: "books",
        description: "Books, magazines, and reading materials",
        icon: "book.fill",
        color: "#AF52DE",
        sortOrder: 5
    )
    
    static let appliances = Category(
        id: "cat_appliances",
        name: "Appliances",
        slug: "appliances",
        description: "Home appliances and kitchen equipment",
        icon: "washer.fill",
        color: "#5856D6",
        sortOrder: 6
    )
    
    static let vehicles = Category(
        id: "cat_vehicles",
        name: "Vehicles",
        slug: "vehicles",
        description: "Cars, bikes, and other vehicles",
        icon: "car.fill",
        color: "#FF2D55",
        sortOrder: 7
    )
    
    static let clothing = Category(
        id: "cat_clothing",
        name: "Clothing",
        slug: "clothing",
        description: "Clothing, costumes, and accessories",
        icon: "tshirt.fill",
        color: "#FF6482",
        sortOrder: 8
    )
    
    static let garden = Category(
        id: "cat_garden",
        name: "Garden",
        slug: "garden",
        description: "Garden tools and outdoor equipment",
        icon: "leaf.fill",
        color: "#30D158",
        sortOrder: 9
    )
    
    static let baby = Category(
        id: "cat_baby",
        name: "Baby",
        slug: "baby",
        description: "Baby gear and children's items",
        icon: "figure.and.child.holdinghands",
        color: "#FFD60A",
        sortOrder: 10
    )
    
    static let gaming = Category(
        id: "cat_gaming",
        name: "Gaming",
        slug: "gaming",
        description: "Gaming consoles and accessories",
        icon: "gamecontroller.fill",
        color: "#BF5AF2",
        sortOrder: 11
    )
    
    static let music = Category(
        id: "cat_music",
        name: "Music",
        slug: "music",
        description: "Musical instruments and audio equipment",
        icon: "music.note",
        color: "#FF375F",
        sortOrder: 12
    )
    
    static let photo = Category(
        id: "cat_photo",
        name: "Photo/Video",
        slug: "photo",
        description: "Cameras and video equipment",
        icon: "camera.fill",
        color: "#00C7BE",
        sortOrder: 13
    )
    
    static let camping = Category(
        id: "cat_camping",
        name: "Camping",
        slug: "camping",
        description: "Camping and outdoor gear",
        icon: "tent.fill",
        color: "#8E8E93",
        sortOrder: 14
    )
    
    static let party = Category(
        id: "cat_party",
        name: "Party",
        slug: "party",
        description: "Party supplies and event equipment",
        icon: "balloon.fill",
        color: "#FF9F0A",
        sortOrder: 15
    )
    
    static let other = Category(
        id: "cat_other",
        name: "Other",
        slug: "other",
        description: "Miscellaneous items",
        icon: "square.grid.2x2.fill",
        color: "#8E8E93",
        sortOrder: 99
    )
}

// MARK: - Category with Subcategories

extension Category {
    
    /// Electronics subcategories
    static let electronicsWithSubs = Category(
        id: "cat_electronics",
        name: "Electronics",
        slug: "electronics",
        description: "Gadgets, devices, and electronic equipment",
        icon: "laptopcomputer",
        color: "#007AFF",
        sortOrder: 1,
        subcategories: [
            Category(
                id: "cat_electronics_laptops",
                name: "Laptops",
                slug: "laptops",
                icon: "laptopcomputer",
                color: "#007AFF",
                parentId: "cat_electronics"
            ),
            Category(
                id: "cat_electronics_tablets",
                name: "Tablets",
                slug: "tablets",
                icon: "ipad",
                color: "#007AFF",
                parentId: "cat_electronics"
            ),
            Category(
                id: "cat_electronics_phones",
                name: "Phones",
                slug: "phones",
                icon: "iphone",
                color: "#007AFF",
                parentId: "cat_electronics"
            ),
            Category(
                id: "cat_electronics_accessories",
                name: "Accessories",
                slug: "accessories",
                icon: "headphones",
                color: "#007AFF",
                parentId: "cat_electronics"
            )
        ]
    )
    
    /// Tools subcategories
    static let toolsWithSubs = Category(
        id: "cat_tools",
        name: "Tools",
        slug: "tools",
        description: "Hand tools, power tools, and equipment",
        icon: "hammer.fill",
        color: "#FF3B30",
        sortOrder: 3,
        subcategories: [
            Category(
                id: "cat_tools_power",
                name: "Power Tools",
                slug: "power-tools",
                icon: "bolt.fill",
                color: "#FF3B30",
                parentId: "cat_tools"
            ),
            Category(
                id: "cat_tools_hand",
                name: "Hand Tools",
                slug: "hand-tools",
                icon: "wrench.fill",
                color: "#FF3B30",
                parentId: "cat_tools"
            ),
            Category(
                id: "cat_tools_garden",
                name: "Garden Tools",
                slug: "garden-tools",
                icon: "scissors",
                color: "#FF3B30",
                parentId: "cat_tools"
            ),
            Category(
                id: "cat_tools_measuring",
                name: "Measuring Tools",
                slug: "measuring-tools",
                icon: "ruler",
                color: "#FF3B30",
                parentId: "cat_tools"
            )
        ]
    )
}

// MARK: - Category Helpers

extension Category {
    
    /// Find category by name
    static func find(byName name: String) -> Category? {
        predefined.first { $0.name.lowercased() == name.lowercased() }
    }
    
    /// Find category by slug
    static func find(bySlug slug: String) -> Category? {
        predefined.first { $0.slug == slug }
    }
    
    /// Find category by ID
    static func find(byId id: String) -> Category? {
        predefined.first { $0.id == id }
    }
    
    /// Get all category names
    static var allNames: [String] {
        predefined.map { $0.name }
    }
    
    /// Get all category slugs
    static var allSlugs: [String] {
        predefined.map { $0.slug }
    }
    
    /// Get categories sorted by name
    static var sortedByName: [Category] {
        predefined.sorted { $0.name < $1.name }
    }
    
    /// Get categories sorted by item count
    static func sortedByItemCount(_ categories: [Category]) -> [Category] {
        categories.sorted { $0.itemCount > $1.itemCount }
    }
    
    /// Search categories
    static func search(_ query: String) -> [Category] {
        guard !query.isEmpty else { return predefined }
        
        let lowercasedQuery = query.lowercased()
        return predefined.filter { category in
            category.name.lowercased().contains(lowercasedQuery) ||
            category.slug.lowercased().contains(lowercasedQuery) ||
            (category.description?.lowercased().contains(lowercasedQuery) ?? false)
        }
    }
}

// MARK: - Supabase Conversion

extension Category {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Category? {
        guard let id = dictionary["id"] as? String,
              let name = dictionary["name"] as? String,
              let slug = dictionary["slug"] as? String,
              let icon = dictionary["icon"] as? String,
              let color = dictionary["color"] as? String else {
            return nil
        }
        
        return Category(
            id: id,
            name: name,
            slug: slug,
            description: dictionary["description"] as? String,
            icon: icon,
            color: color,
            parentId: dictionary["parent_id"] as? String,
            sortOrder: dictionary["sort_order"] as? Int ?? 0,
            isActive: dictionary["is_active"] as? Bool ?? true,
            itemCount: dictionary["item_count"] as? Int ?? 0,
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date()
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "name": name,
            "slug": slug,
            "icon": icon,
            "color": color,
            "sort_order": sortOrder,
            "is_active": isActive,
            "item_count": itemCount,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let description = description {
            dict["description"] = description
        }
        
        if let parentId = parentId {
            dict["parent_id"] = parentId
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension Category {
    
    static var mock: Category {
        .electronics
    }
    
    static var mockList: [Category] {
        predefined
    }
    
    static var mockPopular: [Category] {
        popular
    }
    
    static var mockWithSubcategories: Category {
        electronicsWithSubs
    }
}

// MARK: - Category Filter

struct CategoryFilter: Equatable {
    var selectedCategories: Set<String>
    var includeSubcategories: Bool
    
    init(selectedCategories: Set<String> = [], includeSubcategories: Bool = true) {
        self.selectedCategories = selectedCategories
        self.includeSubcategories = includeSubcategories
    }
    
    var isEmpty: Bool {
        selectedCategories.isEmpty
    }
    
    var count: Int {
        selectedCategories.count
    }
    
    mutating func toggle(_ categoryId: String) {
        if selectedCategories.contains(categoryId) {
            selectedCategories.remove(categoryId)
        } else {
            selectedCategories.insert(categoryId)
        }
    }
    
    mutating func clear() {
        selectedCategories.removeAll()
    }
    
    func contains(_ categoryId: String) -> Bool {
        selectedCategories.contains(categoryId)
    }
    
    func matches(_ item: Item) -> Bool {
        guard !isEmpty else { return true }
        return selectedCategories.contains(item.categoryId)
    }
}

// MARK: - Preview Helpers

#Preview("Category List") {
    ScrollView {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Theme.Spacing.md) {
            ForEach(Category.predefined) { category in
                VStack(spacing: Theme.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(category.colorValue.opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        category.iconImage
                            .font(.system(size: 28))
                            .foregroundColor(category.colorValue)
                    }
                    
                    Text(category.name)
                        .font(Theme.Typography.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.Colors.text)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(Theme.Spacing.md)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadius)
            }
        }
        .padding()
    }
    .background(Theme.Colors.background)
}

#Preview("Category Chips") {
    ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(Category.popular) { category in
                HStack(spacing: Theme.Spacing.xs) {
                    category.iconImage
                        .font(.system(size: 14))
                    
                    Text(category.name)
                        .font(Theme.Typography.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(category.colorValue.opacity(0.1))
                .foregroundColor(category.colorValue)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                        .stroke(category.colorValue.opacity(0.3), lineWidth: 1)
                )
            }
        }
        .padding()
    }
}

#Preview("Category Card") {
    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Category.electronics.colorValue.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Category.electronics.iconImage
                    .font(.system(size: 24))
                    .foregroundColor(Category.electronics.colorValue)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(Category.electronics.name)
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.Colors.text)
                
                if let description = Category.electronics.description {
                    Text(description)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(2)
                }
                
                Text("\(Category.electronics.itemCount) items")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textTertiary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    .padding()
}

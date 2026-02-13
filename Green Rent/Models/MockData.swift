//
//  MockData.swift
//  GreenRent
//
//  Consolidated mock data for testing and previews
//

import Foundation
import CoreLocation

// MARK: - Mock Data Manager

struct MockData {
    
    // MARK: - Users
    
    static let currentUser = User(
        id: "user_current",
        email: "john.doe@example.com",
        name: "John Doe",
        phone: "9876543210",
        avatarUrl: "https://i.pravatar.cc/300?img=12",
        bio: "Tech enthusiast and photography lover. Renting out quality equipment.",
        location: Location.tNagar,
        isVerified: true,
        rating: 4.8,
        ratingCount: 24,
        itemsListed: 12,
        itemsRented: 8,
        memberSince: Date().adding(years: -2)
    )
    
    static let user1 = User(
        id: "user_1",
        email: "sarah.smith@example.com",
        name: "Sarah Smith",
        phone: "9876543211",
        avatarUrl: "https://i.pravatar.cc/300?img=5",
        bio: "Professional photographer available for equipment rental",
        location: Location.chennaiCentral,
        isVerified: true,
        rating: 4.9,
        ratingCount: 45,
        itemsListed: 8,
        itemsRented: 15,
        memberSince: Date().adding(years: -3)
    )
    
    static let user2 = User(
        id: "user_2",
        email: "mike.johnson@example.com",
        name: "Mike Johnson",
        phone: "9876543212",
        avatarUrl: "https://i.pravatar.cc/300?img=15",
        bio: "Tool enthusiast. Quality power tools for rent.",
        location: Location.annaUniversity,
        isVerified: true,
        rating: 4.7,
        ratingCount: 32,
        itemsListed: 15,
        itemsRented: 5,
        memberSince: Date().adding(years: -1)
    )
    
    static let user3 = User(
        id: "user_3",
        email: "emma.wilson@example.com",
        name: "Emma Wilson",
        phone: "9876543213",
        avatarUrl: "https://i.pravatar.cc/300?img=9",
        bio: "Gaming enthusiast. Consoles and accessories available.",
        location: Location.marinaBeach,
        isVerified: false,
        rating: 4.5,
        ratingCount: 18,
        itemsListed: 6,
        itemsRented: 12,
        memberSince: Date().adding(months: -6)
    )
    
    static let user4 = User(
        id: "user_4",
        email: "alex.brown@example.com",
        name: "Alex Brown",
        phone: "9876543214",
        avatarUrl: "https://i.pravatar.cc/300?img=33",
        bio: "Outdoor adventure gear for your next trip!",
        location: Location.chennaiAirport,
        isVerified: true,
        rating: 4.9,
        ratingCount: 67,
        itemsListed: 20,
        itemsRented: 3,
        memberSince: Date().adding(years: -4)
    )
    
    static let users: [User] = [
        currentUser,
        user1,
        user2,
        user3,
        user4
    ]
    
    // MARK: - Categories
    
    static let categories = Category.predefined
    
    // MARK: - Items
    
    static let camera = Item(
        id: "item_camera",
        ownerId: user1.id,
        title: "Canon EOS 90D DSLR Camera with 18-135mm Lens",
        description: """
        Professional DSLR camera in excellent condition. Perfect for photography enthusiasts and professionals. Includes camera body, 18-135mm lens, 2 batteries, charger, memory card, and carrying case. Well-maintained and regularly serviced.

        Features:
        • 32.5 MP APS-C CMOS Sensor
        • DIGIC 8 Image Processor
        • 4K30p & Full HD 120p Video
        • Dual Pixel CMOS AF
        • 3.0" Vari-Angle Touchscreen LCD
        • Built-In Wi-Fi and Bluetooth

        Ideal for:
        • Wedding photography
        • Portrait photography
        • Event coverage
        • Video production
        • Travel photography
        """,
        categoryId: Category.photo.id,
        condition: .excellent,
        pricePerDay: 500,
        pricePerWeek: 3000,
        pricePerMonth: 10000,
        deposit: 5000,
        images: [
            "camera1.jpg",
            "camera2.jpg",
            "camera3.jpg"
        ],
        thumbnails: [
            "camera1_thumb.jpg",
            "camera2_thumb.jpg",
            "camera3_thumb.jpg"
        ],
        location: Location.chennaiCentral,
        address: "Park Town, Chennai Central",
        isDeliveryAvailable: true,
        deliveryRadius: 15,
        deliveryFee: 100,
        status: .published,
        availability: .available,
        minRentalDays: 1,
        maxRentalDays: 30,
        specifications: [
            "Brand": "Canon",
            "Model": "EOS 90D",
            "Megapixels": "32.5 MP",
            "Lens Included": "18-135mm IS USM",
            "Video": "4K @ 30fps",
            "Memory Card": "32GB included"
        ],
        tags: ["camera", "dslr", "canon", "photography", "video", "professional"],
        viewCount: 245,
        favoriteCount: 38,
        bookingCount: 12,
        averageRating: 4.9,
        ratingCount: 11,
        isVerified: true,
        isFeatured: true,
        publishedAt: Date().adding(days: -15),
        lastRentedAt: Date().adding(days: -3)
    )
    
    static let drill = Item(
        id: "item_drill",
        ownerId: user2.id,
        title: "Bosch Professional GSB 13 RE Impact Drill Machine",
        description: """
        Heavy-duty impact drill for professional and DIY use. Powerful 600W motor with variable speed control. Perfect for drilling in concrete, metal, and wood.

        Includes:
        • Drill machine with chuck key
        • Depth gauge
        • Side handle
        • Tool box
        • Drill bits set (10 pieces)

        Specifications:
        • Power: 600W
        • No-load speed: 0-2800 rpm
        • Max drilling capacity: Steel 10mm, Wood 25mm, Masonry 13mm
        • Weight: 1.8 kg

        Ideal for:
        • Home renovation
        • Furniture assembly
        • Construction work
        • Professional contractors
        """,
        categoryId: Category.tools.id,
        condition: .good,
        pricePerDay: 150,
        pricePerWeek: 900,
        pricePerMonth: 3000,
        deposit: 1000,
        images: [
            "drill1.jpg",
            "drill2.jpg",
            "drill3.jpg"
        ],
        thumbnails: [
            "drill1_thumb.jpg",
            "drill2_thumb.jpg",
            "drill3_thumb.jpg"
        ],
        location: Location.annaUniversity,
        address: "Guindy, Anna University Campus",
        isDeliveryAvailable: true,
        deliveryRadius: 10,
        deliveryFee: 50,
        status: .published,
        availability: .available,
        minRentalDays: 1,
        maxRentalDays: 14,
        specifications: [
            "Brand": "Bosch",
            "Model": "GSB 13 RE",
            "Power": "600W",
            "Max RPM": "2800",
            "Chuck Size": "13mm"
        ],
        tags: ["drill", "power tool", "bosch", "construction", "diy"],
        viewCount: 187,
        favoriteCount: 22,
        bookingCount: 28,
        averageRating: 4.7,
        ratingCount: 26,
        isVerified: true,
        publishedAt: Date().adding(days: -45),
        lastRentedAt: Date().adding(days: -2)
    )
    
    static let ps5 = Item(
        id: "item_ps5",
        ownerId: user3.id,
        title: "PlayStation 5 Console with 2 Controllers",
        description: """
        Latest PS5 gaming console in like-new condition. Includes two DualSense controllers and popular games. Perfect for gaming enthusiasts.

        Includes:
        • PS5 Console (Disc Edition)
        • 2 × DualSense Wireless Controllers
        • HDMI Cable
        • Power Cable
        • USB Cable
        • Popular games: Spider-Man, God of War, FIFA 23

        Features:
        • Ultra-fast SSD
        • Ray tracing support
        • 4K gaming @ 120fps
        • 3D Audio technology
        • Haptic feedback controllers

        Games Library Available:
        • Action/Adventure games
        • Sports games
        • Racing games
        • Family-friendly games
        """,
        categoryId: Category.gaming.id,
        condition: .likeNew,
        pricePerDay: 400,
        pricePerWeek: 2400,
        pricePerMonth: 8000,
        deposit: 10000,
        images: [
            "ps5_1.jpg",
            "ps5_2.jpg",
            "ps5_3.jpg"
        ],
        thumbnails: [
            "ps5_1_thumb.jpg",
            "ps5_2_thumb.jpg",
            "ps5_3_thumb.jpg"
        ],
        location: Location.marinaBeach,
        address: "Triplicane, Near Marina Beach",
        isDeliveryAvailable: true,
        deliveryRadius: 20,
        deliveryFee: 150,
        status: .published,
        availability: .available,
        minRentalDays: 2,
        maxRentalDays: 15,
        specifications: [
            "Brand": "Sony",
            "Model": "PlayStation 5",
            "Edition": "Disc Version",
            "Storage": "825GB SSD",
            "Controllers": "2 included",
            "Games": "5 games included"
        ],
        tags: ["gaming", "ps5", "playstation", "console", "entertainment"],
        viewCount: 432,
        favoriteCount: 89,
        bookingCount: 18,
        averageRating: 5.0,
        ratingCount: 17,
        isVerified: false,
        isFeatured: true,
        isPremium: true,
        publishedAt: Date().adding(days: -8),
        lastRentedAt: Date().adding(days: -1)
    )
    
    static let tent = Item(
        id: "item_tent",
        ownerId: user4.id,
        title: "Quechua 4-Person Camping Tent - Waterproof",
        description: """
        Spacious 4-person camping tent perfect for weekend getaways and outdoor adventures. Fully waterproof with easy setup.

        Includes:
        • Main tent with inner cabin
        • Rainfly
        • Ground sheet
        • Steel stakes (12 pieces)
        • Guy ropes
        • Carry bag
        • Assembly instructions

        Features:
        • Waterproof 3000mm coating
        • UV protection
        • Ventilation windows
        • Interior storage pockets
        • Easy 15-minute setup
        • Compact when packed

        Dimensions:
        • Floor area: 240 × 210 cm
        • Height: 130 cm
        • Packed size: 60 × 20 × 20 cm

        Perfect for:
        • Weekend camping
        • Beach trips
        • Music festivals
        • Family outings
        """,
        categoryId: Category.camping.id,
        condition: .excellent,
        pricePerDay: 300,
        pricePerWeek: 1800,
        pricePerMonth: 6000,
        deposit: 2000,
        images: [
            "tent1.jpg",
            "tent2.jpg",
            "tent3.jpg"
        ],
        thumbnails: [
            "tent1_thumb.jpg",
            "tent2_thumb.jpg",
            "tent3_thumb.jpg"
        ],
        location: Location.chennaiAirport,
        address: "Meenambakkam, Near Airport",
        isDeliveryAvailable: true,
        deliveryRadius: 25,
        deliveryFee: 200,
        status: .published,
        availability: .available,
        minRentalDays: 2,
        maxRentalDays: 30,
        specifications: [
            "Brand": "Quechua",
            "Capacity": "4 persons",
            "Waterproof Rating": "3000mm",
            "Setup Time": "15 minutes",
            "Weight": "5.5 kg",
            "Season": "3-season"
        ],
        tags: ["camping", "tent", "outdoor", "adventure", "waterproof"],
        viewCount: 156,
        favoriteCount: 31,
        bookingCount: 14,
        averageRating: 4.8,
        ratingCount: 13,
        isVerified: true,
        publishedAt: Date().adding(days: -22),
        lastRentedAt: Date().adding(days: -7)
    )
    
    static let bicycle = Item(
        id: "item_bicycle",
        ownerId: user2.id,
        title: "Trek X-Caliber 7 Mountain Bike - 29 inch",
        description: """
        High-performance mountain bike perfect for trails and city rides. Well-maintained with recent service.

        Specifications:
        • Frame: Alpha Gold Aluminum
        • Fork: RockShox Judy Silver TK
        • Gears: 2×9 Shimano Acera/Altus
        • Brakes: Shimano hydraulic disc
        • Wheel size: 29 inch
        • Frame size: Large (fits 5'9" - 6'2")

        Includes:
        • Bike with lock
        • Helmet
        • Water bottle holder
        • Front and rear lights
        • Repair kit

        Features:
        • Suspension fork (100mm travel)
        • Hydraulic disc brakes
        • 18-speed gear system
        • Comfortable saddle
        • All-terrain tires

        Ideal for:
        • Mountain trails
        • City commuting
        • Weekend adventures
        • Fitness rides
        """,
        categoryId: Category.vehicles.id,
        condition: .good,
        pricePerDay: 200,
        pricePerWeek: 1200,
        pricePerMonth: 4000,
        deposit: 3000,
        images: [
            "bike1.jpg",
            "bike2.jpg",
            "bike3.jpg"
        ],
        thumbnails: [
            "bike1_thumb.jpg",
            "bike2_thumb.jpg",
            "bike3_thumb.jpg"
        ],
        location: Location.annaUniversity,
        address: "Adyar, Near Adyar Gate",
        isDeliveryAvailable: false,
        status: .published,
        availability: .available,
        minRentalDays: 1,
        maxRentalDays: 30,
        specifications: [
            "Brand": "Trek",
            "Model": "X-Caliber 7",
            "Frame Material": "Aluminum",
            "Wheel Size": "29 inch",
            "Gears": "18-speed",
            "Brakes": "Hydraulic Disc"
        ],
        tags: ["bicycle", "mountain bike", "trek", "cycling", "fitness"],
        viewCount: 298,
        favoriteCount: 45,
        bookingCount: 22,
        averageRating: 4.6,
        ratingCount: 20,
        isVerified: true,
        publishedAt: Date().adding(days: -60),
        lastRentedAt: Date().adding(days: -5)
    )
    
    static let projector = Item(
        id: "item_projector",
        ownerId: user1.id,
        title: "Epson EB-X05 LCD Projector - 3300 Lumens",
        description: """
        High-quality LCD projector perfect for presentations, movies, and events. Bright and clear display.

        Includes:
        • Projector unit
        • Remote control
        • HDMI cable
        • VGA cable
        • Power cable
        • Carrying case
        • User manual

        Features:
        • 3300 lumens brightness
        • XGA resolution (1024×768)
        • 3LCD technology
        • 15000:1 contrast ratio
        • Built-in speaker
        • Multiple input options
        • Keystone correction

        Connectivity:
        • HDMI
        • VGA
        • USB
        • Composite video

        Perfect for:
        • Business presentations
        • Home theater
        • Parties and events
        • Educational purposes
        """,
        categoryId: Category.electronics.id,
        condition: .excellent,
        pricePerDay: 350,
        pricePerWeek: 2100,
        pricePerMonth: 7000,
        deposit: 4000,
        images: [
            "projector1.jpg",
            "projector2.jpg",
            "projector3.jpg"
        ],
        thumbnails: [
            "projector1_thumb.jpg",
            "projector2_thumb.jpg",
            "projector3_thumb.jpg"
        ],
        location: Location.tNagar,
        address: "T. Nagar, Near Pondy Bazaar",
        isDeliveryAvailable: true,
        deliveryRadius: 12,
        deliveryFee: 100,
        status: .published,
        availability: .available,
        minRentalDays: 1,
        maxRentalDays: 7,
        specifications: [
            "Brand": "Epson",
            "Model": "EB-X05",
            "Brightness": "3300 lumens",
            "Resolution": "XGA (1024×768)",
            "Contrast": "15000:1",
            "Lamp Life": "10000 hours"
        ],
        tags: ["projector", "presentation", "home theater", "epson", "lcd"],
        viewCount: 167,
        favoriteCount: 28,
        bookingCount: 15,
        averageRating: 4.7,
        ratingCount: 14,
        isVerified: true,
        publishedAt: Date().adding(days: -30),
        lastRentedAt: Date().adding(days: -10)
    )
    
    static let items: [Item] = [
        camera,
        drill,
        ps5,
        tent,
        bicycle,
        projector
    ]
    
    // MARK: - Bookings
    
    static let bookingConfirmed = Booking(
        id: "booking_confirmed",
        itemId: camera.id,
        ownerId: user1.id,
        renterId: currentUser.id,
        startDate: Date().adding(days: 3),
        endDate: Date().adding(days: 6),
        rentalDays: 3,
        pricePerDay: 500,
        totalPrice: 1500,
        deposit: 5000,
        platformFee: 75,
        finalAmount: 6575,
        status: .confirmed,
        paymentMethod: .upi,
        paymentStatus: .success,
        transactionId: "TXN_UPI_12345",
        pickupLocation: Location.chennaiCentral,
        deliveryMethod: .pickup,
        notes: "Need it for a wedding shoot",
        createdAt: Date().adding(days: -2),
        updatedAt: Date().adding(days: -2),
        confirmedAt: Date().adding(days: -2),
        item: camera,
        owner: user1,
        renter: currentUser
    )
    
    static let bookingActive = Booking(
        id: "booking_active",
        itemId: drill.id,
        ownerId: user2.id,
        renterId: currentUser.id,
        startDate: Date().adding(days: -2),
        endDate: Date().adding(days: 3),
        rentalDays: 5,
        pricePerDay: 150,
        totalPrice: 750,
        deposit: 1000,
        platformFee: 37.5,
        finalAmount: 1787.5,
        status: .active,
        paymentMethod: .cod,
        paymentStatus: .success,
        deliveryMethod: .delivery,
        trackingEnabled: true,
        createdAt: Date().adding(days: -5),
        updatedAt: Date().adding(days: -2),
        confirmedAt: Date().adding(days: -4),
        startedAt: Date().adding(days: -2),
        item: drill,
        owner: user2,
        renter: currentUser
    )
    
    static let bookingCompleted = Booking(
        id: "booking_completed",
        itemId: ps5.id,
        ownerId: user3.id,
        renterId: currentUser.id,
        startDate: Date().adding(days: -10),
        endDate: Date().adding(days: -5),
        rentalDays: 5,
        pricePerDay: 400,
        totalPrice: 2000,
        deposit: 10000,
        platformFee: 100,
        finalAmount: 12100,
        status: .completed,
        paymentMethod: .wallet,
        paymentStatus: .success,
        transactionId: "TXN_WALLET_54321",
        deliveryMethod: .delivery,
        createdAt: Date().adding(days: -15),
        updatedAt: Date().adding(days: -5),
        confirmedAt: Date().adding(days: -14),
        startedAt: Date().adding(days: -10),
        completedAt: Date().adding(days: -5),
        item: ps5,
        owner: user3,
        renter: currentUser
    )
    
    static let bookingPending = Booking(
        id: "booking_pending",
        itemId: tent.id,
        ownerId: user4.id,
        renterId: currentUser.id,
        startDate: Date().adding(days: 7),
        endDate: Date().adding(days: 9),
        rentalDays: 2,
        pricePerDay: 300,
        totalPrice: 600,
        deposit: 2000,
        platformFee: 30,
        finalAmount: 2630,
        status: .pendingPayment,
        paymentMethod: .upi,
        paymentStatus: .pending,
        deliveryMethod: .pickup,
        createdAt: Date().adding(hours: -2),
        updatedAt: Date().adding(hours: -2),
        item: tent,
        owner: user4,
        renter: currentUser
    )
    
    static let bookings: [Booking] = [
        bookingConfirmed,
        bookingActive,
        bookingCompleted,
        bookingPending
    ]
    
    // MARK: - Messages
    
    static let messages: [Message] = Message.mockList
    
    static let chats: [Chat] = Chat.mockList
    
    // MARK: - Ratings
    
    static let rating1 = Rating(
        id: "rating_1",
        bookingId: bookingCompleted.id,
        itemId: ps5.id,
        reviewerId: currentUser.id,
        revieweeId: user3.id,
        rating: 5,
        comment: "Amazing gaming console! Everything worked perfectly. Emma was very responsive and helpful. Highly recommend!",
        type: .itemRating,
        createdAt: Date().adding(days: -4),
        reviewer: currentUser,
        reviewee: user3,
        item: ps5
    )
    
    static let rating2 = Rating(
        id: "rating_2",
        bookingId: "booking_old_1",
        itemId: camera.id,
        reviewerId: "user_5",
        revieweeId: user1.id,
        rating: 5,
        comment: "Perfect camera for professional work. Sarah was very professional and the equipment was in excellent condition.",
        type: .ownerRating,
        createdAt: Date().adding(days: -20),
        item: camera
    )
    
    static let rating3 = Rating(
        id: "rating_3",
        bookingId: "booking_old_2",
        itemId: drill.id,
        reviewerId: "user_6",
        revieweeId: user2.id,
        rating: 4,
        comment: "Good quality drill. Got the job done. Minor wear and tear but overall satisfied.",
        type: .itemRating,
        createdAt: Date().adding(days: -35),
        item: drill
    )
    
    static let ratings: [Rating] = [
        rating1,
        rating2,
        rating3
    ]
    
    // MARK: - Locations
    
    static let locations: [Location] = Location.mockList
    
    // MARK: - Helper Methods
    
    /// Get items by category
    static func items(for categoryId: String) -> [Item] {
        items.filter { $0.categoryId == categoryId }
    }
    
    /// Get items by owner
    static func items(ownedBy userId: String) -> [Item] {
        items.filter { $0.ownerId == userId }
    }
    
    /// Get bookings by user
    static func bookings(for userId: String) -> [Booking] {
        bookings.filter { $0.renterId == userId || $0.ownerId == userId }
    }
    
    /// Get active bookings
    static var activeBookings: [Booking] {
        bookings.filter { $0.isActive }
    }
    
    /// Get completed bookings
    static var completedBookings: [Booking] {
        bookings.filter { $0.isCompleted }
    }
    
    /// Get chats for user
    static func chats(for userId: String) -> [Chat] {
        chats.filter { $0.participantIds.contains(userId) }
    }
    
    /// Get messages for chat
    static func messages(for chatId: String) -> [Message] {
        messages.filter { $0.chatId == chatId }
    }
    
    /// Get ratings for item
    static func ratings(for itemId: String) -> [Rating] {
        ratings.filter { $0.itemId == itemId }
    }
    
    /// Get ratings by user
    static func ratings(by userId: String) -> [Rating] {
        ratings.filter { $0.reviewerId == userId }
    }
    
    /// Get featured items
    static var featuredItems: [Item] {
        items.filter { $0.isFeatured }
    }
    
    /// Get nearby items
    static func nearbyItems(to location: Location, radius: Double = 10) -> [Item] {
        items.filter { item in
            item.location.distance(to: location) <= radius
        }
    }
    
    /// Search items
    static func searchItems(query: String) -> [Item] {
        guard !query.isEmpty else { return items }
        
        let lowercasedQuery = query.lowercased()
        return items.filter { item in
            item.title.lowercased().contains(lowercasedQuery) ||
            item.description.lowercased().contains(lowercasedQuery) ||
            item.tags.contains { $0.lowercased().contains(lowercasedQuery) }
        }
    }
}

// MARK: - Mock Data Generator

extension MockData {
    
    /// Generate random items for testing
    static func generateRandomItems(count: Int) -> [Item] {
        var generatedItems: [Item] = []
        
        let titles = [
            "Professional Camera", "Power Drill", "Gaming Console", "Camping Tent",
            "Mountain Bike", "Projector", "Laptop", "Speaker System",
            "Lawn Mower", "Party Tent", "DJ Equipment", "Sound System"
        ]
        
        for i in 0..<count {
            let randomUser = users.randomElement()!
            let randomCategory = categories.randomElement()!
            let randomTitle = titles.randomElement()!
            
            let item = Item(
                id: "item_gen_\(i)",
                ownerId: randomUser.id,
                title: "\(randomTitle) #\(i + 1)",
                description: "Quality \(randomTitle.lowercased()) available for rent. Well-maintained and regularly serviced.",
                categoryId: randomCategory.id,
                condition: ItemCondition.allCases.randomElement()!,
                pricePerDay: Double.random(in: 100...1000),
                deposit: Double.random(in: 500...5000),
                images: ["placeholder.jpg"],
                thumbnails: ["placeholder_thumb.jpg"],
                location: locations.randomElement()!,
                isDeliveryAvailable: Bool.random(),
                status: .published,
                availability: .available,
                tags: [randomTitle.lowercased(), randomCategory.name.lowercased()],
                viewCount: Int.random(in: 10...500),
                favoriteCount: Int.random(in: 0...100),
                averageRating: Double.random(in: 3.5...5.0),
                ratingCount: Int.random(in: 0...50),
                publishedAt: Date().adding(days: -Int.random(in: 1...90))
            )
            
            generatedItems.append(item)
        }
        
        return generatedItems
    }
}

// MARK: - Preview Helper

#if DEBUG
extension MockData {
    
    /// Reset all mock data to initial state
    static func reset() {
        // This would reset any in-memory changes during testing
        print("✅ Mock data reset to initial state")
    }
    
    /// Print mock data summary
    static func printSummary() {
        print("📊 Mock Data Summary:")
        print("├─ Users: \(users.count)")
        print("├─ Categories: \(categories.count)")
        print("├─ Items: \(items.count)")
        print("├─ Bookings: \(bookings.count)")
        print("├─ Messages: \(messages.count)")
        print("├─ Chats: \(chats.count)")
        print("├─ Ratings: \(ratings.count)")
        print("└─ Locations: \(locations.count)")
    }
}
#endif // DEBUG


//
//  GreenRentApp.swift
//  GreenRent
//
//  Main app entry point
//  Using Supabase for backend services
//

import SwiftUI
import Combine

@main
struct GreenRentApp: App {
    
    // Register AppDelegate for push notifications
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    // State management
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var notificationService = NotificationService()
    
    // App state
    @State private var selectedTab = 0
    @State private var showSplash = true
    
    init() {
        // Configure app appearance
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                } else {
                    if authViewModel.isAuthenticated {
                        AppTabView(selectedTab: $selectedTab)
                            .environmentObject(authViewModel)
                            .environmentObject(notificationService)
                    } else {
                        OnboardingView()
                            .environmentObject(authViewModel)
                    }
                }
            }
            .onAppear {
                // Dismiss splash after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showSplash = false
                    }
                }
                
                // Check auth state
                authViewModel.checkAuthState()
                
                // Setup notification handling
                setupNotificationHandling()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateFromNotification"))) { notification in
                handleNotificationNavigation(notification)
            }
        }
    }
    
    // MARK: - Configuration
    
    private func configureAppearance() {
        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.Colors.surface)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(Theme.Colors.text),
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Theme.Colors.text),
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        
        // Configure tab bar appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(Theme.Colors.surface)
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        }
        
        // Set tint colors
        UITabBar.appearance().tintColor = UIColor(Theme.Colors.primary)
        UITabBar.appearance().unselectedItemTintColor = UIColor(Theme.Colors.textSecondary)
    }
    
    private func setupNotificationHandling() {
        // Listen for device token registration
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("DeviceTokenRegistered"),
            object: nil,
            queue: .main
        ) { notification in
            if let token = notification.userInfo?["token"] as? String {
                Task {
                    await notificationService.registerDeviceToken(token)
                }
            }
        }
    }
    
    private func handleNotificationNavigation(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let type = userInfo["type"] as? String,
              let data = userInfo["data"] as? [AnyHashable: Any] else {
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            switch type {
            case "new_message":
                // Navigate to chat
                selectedTab = 3 // Messages tab
                if let chatId = data["chat_id"] as? String {
                    NotificationCenter.default.post(
                        name: NSNotification.Name("OpenChat"),
                        object: nil,
                        userInfo: ["chatId": chatId]
                    )
                }
                
            case "booking_update":
                // Navigate to bookings
                selectedTab = 2 // Profile tab
                NotificationCenter.default.post(
                    name: NSNotification.Name("ShowBookings"),
                    object: nil
                )
                
            case "payment_success":
                // Show success message
                if let bookingId = data["booking_id"] as? String {
                    NotificationCenter.default.post(
                        name: NSNotification.Name("ShowBookingDetail"),
                        object: nil,
                        userInfo: ["bookingId": bookingId]
                    )
                }
                
            case "review_request":
                // Navigate to review screen
                if let bookingId = data["booking_id"] as? String {
                    NotificationCenter.default.post(
                        name: NSNotification.Name("ShowReviewScreen"),
                        object: nil,
                        userInfo: ["bookingId": bookingId]
                    )
                }
                
            default:
                print("⚠️ Unhandled notification type: \(type)")
            }
        }
    }
}

// Minimal NotificationService stub to satisfy references
final class NotificationService: ObservableObject {
    init() {}
    
    @MainActor
    func registerDeviceToken(_ token: String) async {
        // Implement device token registration with your backend here
    }
}

// MARK: - Splash View

struct SplashView: View {
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Theme.Colors.primary,
                    Theme.Colors.primary.opacity(0.8)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: Theme.Spacing.xl) {
                // App logo
                Image(systemName: "leaf.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                // App name
                Text("GreenRent")
                    .font(Theme.Typography.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                // Tagline
                Text("Rent. Share. Sustain.")
                    .font(Theme.Typography.body)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }
}

// MARK: - App Tab View

struct AppTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            NavigationView {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)
            
            // Search Tab
            NavigationView {
                SearchView()
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }
            .tag(1)
            
            // Add Listing Tab
            NavigationView {
                CreateListingView()
            }
            .tabItem {
                Label("Add", systemImage: "plus.circle.fill")
            }
            .tag(2)
            
            // Messages Tab
            if authViewModel.unreadMessageCount > 0 {
                NavigationView {
                    ChatsListView()
                }
                .tabItem {
                    Label("Messages", systemImage: "message.fill")
                }
                .badge(authViewModel.unreadMessageCount)
                .tag(3)
            } else {
                NavigationView {
                    ChatsListView()
                }
                .tabItem {
                    Label("Messages", systemImage: "message.fill")
                }
                .tag(3)
            }
            
            // Profile Tab
            NavigationView {
                ProfileView()
            }
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
            .tag(4)
        }
        .accentColor(Theme.Colors.primary)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.Colors.surface)
        
        // Add subtle shadow
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

// MARK: - Placeholder Views (will be replaced with actual implementations)

struct SearchView: View {
    var body: some View {
        HomeView() // Reuse HomeView with search focused
    }
}

struct ChatsListView: View {
    @StateObject private var chatViewModel = ChatViewModel()
    
    var body: some View {
        ChatView(viewModel: chatViewModel)
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Preview

#Preview("Splash") {
    SplashView()
}

#Preview("Main Tab") {
    AppTabView(selectedTab: .constant(0))
        .environmentObject(AuthViewModel())
        .environmentObject(NotificationService())
}

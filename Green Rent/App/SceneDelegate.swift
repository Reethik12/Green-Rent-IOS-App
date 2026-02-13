//
//  SceneDelegate.swift
//  GreenRent
//
//  Scene delegate for handling scene lifecycle and window management
//  Optional - used for advanced window/scene management
//

import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // Configure window if needed (optional - SwiftUI handles this automatically)
        // Uncomment if you need manual window management
        /*
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(
            rootView: GreenRentApp()
                .environmentObject(AuthViewModel())
                .environmentObject(NotificationService())
        )
        self.window = window
        window.makeKeyAndVisible()
        */
        
        print("✅ Scene connected")
        
        // Handle URL if app was opened via deep link
        if let urlContext = connectionOptions.urlContexts.first {
            handleDeepLink(url: urlContext.url)
        }
        
        // Handle notification if app was launched from notification
        if let notificationResponse = connectionOptions.notificationResponse {
            handleNotificationResponse(notificationResponse)
        }
        
        // Handle user activity (Universal Links, Handoff)
        if let userActivity = connectionOptions.userActivities.first {
            handleUserActivity(userActivity)
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        
        print("⚠️ Scene disconnected")
        
        // Cleanup Supabase realtime subscriptions
        NotificationCenter.default.post(name: NSNotification.Name("SceneDisconnected"), object: nil)
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        
        print("✅ Scene became active")
        
        // Clear badge when app becomes active
        AppDelegate.clearBadge()
        
        // Reconnect Supabase realtime
        NotificationCenter.default.post(name: NSNotification.Name("SceneDidBecomeActive"), object: nil)
        
        // Refresh data
        NotificationCenter.default.post(name: NSNotification.Name("RefreshData"), object: nil)
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
        
        print("⚠️ Scene will resign active")
        
        // Pause ongoing tasks
        NotificationCenter.default.post(name: NSNotification.Name("SceneWillResignActive"), object: nil)
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
        
        print("✅ Scene will enter foreground")
        
        // Resume Supabase connections
        NotificationCenter.default.post(name: NSNotification.Name("SceneWillEnterForeground"), object: nil)
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
        
        print("⚠️ Scene entered background")
        
        // Save any pending data
        NotificationCenter.default.post(name: NSNotification.Name("SceneDidEnterBackground"), object: nil)
        
        // Disconnect non-essential Supabase realtime channels
        NotificationCenter.default.post(name: NSNotification.Name("PauseRealtimeUpdates"), object: nil)
    }
    
    // MARK: - Deep Linking
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        // Handle deep links when app is already running
        guard let url = URLContexts.first?.url else { return }
        handleDeepLink(url: url)
    }
    
    private func handleDeepLink(url: URL) {
        print("🔗 Deep link received: \(url)")
        
        // Parse URL and navigate
        // Expected formats:
        // greenrent://item/[id]
        // greenrent://booking/[id]
        // greenrent://chat/[id]
        // greenrent://profile/[userId]
        
        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        
        guard let host = components?.host else {
            print("⚠️ Invalid deep link format")
            return
        }
        
        switch host {
        case "item":
            if let itemId = components?.path.replacingOccurrences(of: "/", with: "") {
                navigateToItem(itemId: itemId)
            }
            
        case "booking":
            if let bookingId = components?.path.replacingOccurrences(of: "/", with: "") {
                navigateToBooking(bookingId: bookingId)
            }
            
        case "chat":
            if let chatId = components?.path.replacingOccurrences(of: "/", with: "") {
                navigateToChat(chatId: chatId)
            }
            
        case "profile":
            if let userId = components?.path.replacingOccurrences(of: "/", with: "") {
                navigateToProfile(userId: userId)
            }
            
        case "verify-email":
            // Handle email verification
            if let token = components?.queryItems?.first(where: { $0.name == "token" })?.value {
                verifyEmail(token: token)
            }
            
        case "reset-password":
            // Handle password reset
            if let token = components?.queryItems?.first(where: { $0.name == "token" })?.value {
                resetPassword(token: token)
            }
            
        default:
            print("⚠️ Unknown deep link host: \(host)")
        }
    }
    
    // MARK: - Universal Links
    
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        // Handle Universal Links and Handoff
        handleUserActivity(userActivity)
    }
    
    private func handleUserActivity(_ userActivity: NSUserActivity) {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {
            print("🌐 Universal Link: \(url)")
            
            // Handle universal links (https://greenrent.app/item/123)
            // Convert to deep link format and handle
            handleDeepLink(url: url)
        }
    }
    
    // MARK: - Notification Handling
    
    private func handleNotificationResponse(_ response: UNNotificationResponse) {
        let userInfo = response.notification.request.content.userInfo
        
        print("📬 App launched from notification: \(userInfo)")
        
        // Post notification for navigation after app is fully loaded
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            NotificationCenter.default.post(
                name: NSNotification.Name("NavigateFromNotification"),
                object: nil,
                userInfo: [
                    "type": userInfo["type"] ?? "",
                    "data": userInfo
                ]
            )
        }
    }
    
    // MARK: - Navigation Helpers
    
    private func navigateToItem(itemId: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("NavigateToItem"),
            object: nil,
            userInfo: ["itemId": itemId]
        )
    }
    
    private func navigateToBooking(bookingId: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("NavigateToBooking"),
            object: nil,
            userInfo: ["bookingId": bookingId]
        )
    }
    
    private func navigateToChat(chatId: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("NavigateToChat"),
            object: nil,
            userInfo: ["chatId": chatId]
        )
    }
    
    private func navigateToProfile(userId: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("NavigateToProfile"),
            object: nil,
            userInfo: ["userId": userId]
        )
    }
    
    private func verifyEmail(token: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("VerifyEmail"),
            object: nil,
            userInfo: ["token": token]
        )
    }
    
    private func resetPassword(token: String) {
        NotificationCenter.default.post(
            name: NSNotification.Name("ResetPassword"),
            object: nil,
            userInfo: ["token": token]
        )
    }
    
    // MARK: - Shortcut Items (3D Touch / Long Press)
    
    func windowScene(
        _ windowScene: UIWindowScene,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        handleShortcutItem(shortcutItem)
        completionHandler(true)
    }
    
    private func handleShortcutItem(_ shortcutItem: UIApplicationShortcutItem) {
        print("⚡️ Shortcut item: \(shortcutItem.type)")
        
        switch shortcutItem.type {
        case "com.greenrent.newlisting":
            // Navigate to create listing
            NotificationCenter.default.post(name: NSNotification.Name("ShowCreateListing"), object: nil)
            
        case "com.greenrent.search":
            // Navigate to search
            NotificationCenter.default.post(name: NSNotification.Name("ShowSearch"), object: nil)
            
        case "com.greenrent.messages":
            // Navigate to messages
            NotificationCenter.default.post(name: NSNotification.Name("ShowMessages"), object: nil)
            
        case "com.greenrent.bookings":
            // Navigate to bookings
            NotificationCenter.default.post(name: NSNotification.Name("ShowBookings"), object: nil)
            
        default:
            print("⚠️ Unknown shortcut type: \(shortcutItem.type)")
        }
    }
}

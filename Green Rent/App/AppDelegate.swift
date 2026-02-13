//
//  AppDelegate.swift
//  GreenRent
//
//  App delegate for handling push notifications and app lifecycle events
//  Using Supabase for backend services
//

import UIKit
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        
        // Set up push notifications
        setupPushNotifications(application: application)
        
        // Initialize Supabase connection (handled in SupabaseClient singleton)
        print("✅ GreenRent initialized with Supabase backend")
        
        return true
    }
    
    // MARK: - Push Notification Setup
    
    private func setupPushNotifications(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(
            options: authOptions
        ) { granted, error in
            if let error = error {
                print("❌ Push notification authorization error: \(error.localizedDescription)")
                return
            }
            
            if granted {
                print("✅ Push notifications authorized")
                DispatchQueue.main.async {
                    application.registerForRemoteNotifications()
                }
            } else {
                print("⚠️ Push notifications denied by user")
            }
        }
    }
    
    // MARK: - Remote Notification Registration
    
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        // Convert token to string
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("✅ Device Token: \(token)")
        
        // Store token locally
        UserDefaults.standard.set(token, forKey: "deviceToken")
        
        // Send token to Supabase backend
        Task {
            await registerDeviceToken(token)
        }
    }
    
    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("❌ Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    /// Register device token with Supabase
    private func registerDeviceToken(_ token: String) async {
        // This will be handled by NotificationService
        // Post notification for services to pick up
        NotificationCenter.default.post(
            name: NSNotification.Name("DeviceTokenRegistered"),
            object: nil,
            userInfo: ["token": token]
        )
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    /// Handle notification when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo
        
        print("📬 Notification received in foreground: \(userInfo)")
        
        // Extract notification type
        if let notificationType = userInfo["type"] as? String {
            handleNotification(type: notificationType, userInfo: userInfo)
        }
        
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    /// Handle notification tap
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        print("👆 Notification tapped: \(userInfo)")
        
        // Extract notification type and navigate accordingly
        if let notificationType = userInfo["type"] as? String {
            navigateToScreen(type: notificationType, userInfo: userInfo)
        }
        
        completionHandler()
    }
    
    // MARK: - Notification Handling
    
    private func handleNotification(type: String, userInfo: [AnyHashable: Any]) {
        switch type {
        case "new_message":
            // Update chat badge
            if let chatId = userInfo["chat_id"] as? String {
                NotificationCenter.default.post(
                    name: NSNotification.Name("NewMessageReceived"),
                    object: nil,
                    userInfo: ["chatId": chatId]
                )
            }
            
        case "booking_update":
            // Refresh bookings list
            if let bookingId = userInfo["booking_id"] as? String {
                NotificationCenter.default.post(
                    name: NSNotification.Name("BookingUpdated"),
                    object: nil,
                    userInfo: ["bookingId": bookingId]
                )
            }
            
        case "payment_success":
            // Show success feedback
            if let bookingId = userInfo["booking_id"] as? String {
                NotificationCenter.default.post(
                    name: NSNotification.Name("PaymentCompleted"),
                    object: nil,
                    userInfo: ["bookingId": bookingId]
                )
            }
            
        case "review_request":
            // Prompt user to leave review
            if let bookingId = userInfo["booking_id"] as? String {
                NotificationCenter.default.post(
                    name: NSNotification.Name("ReviewRequested"),
                    object: nil,
                    userInfo: ["bookingId": bookingId]
                )
            }
            
        case "delivery_update":
            // Update live tracking
            if let bookingId = userInfo["booking_id"] as? String {
                NotificationCenter.default.post(
                    name: NSNotification.Name("DeliveryLocationUpdated"),
                    object: nil,
                    userInfo: ["bookingId": bookingId]
                )
            }
            
        case "verification_complete":
            // Refresh profile
            NotificationCenter.default.post(name: NSNotification.Name("VerificationUpdated"), object: nil)
            
        default:
            print("⚠️ Unknown notification type: \(type)")
        }
    }
    
    private func navigateToScreen(type: String, userInfo: [AnyHashable: Any]) {
        // Post notification for navigation
        // The main app will listen and navigate accordingly
        NotificationCenter.default.post(
            name: NSNotification.Name("NavigateFromNotification"),
            object: nil,
            userInfo: [
                "type": type,
                "data": userInfo
            ]
        )
    }
    
    // MARK: - Local Notification Scheduling (for demo/testing)
    
    static func scheduleLocalNotification(
        title: String,
        body: String,
        type: String,
        data: [String: Any] = [:],
        delay: TimeInterval = 1.0
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = NSNumber(value: UIApplication.shared.applicationIconBadgeNumber + 1)
        
        // Add custom data
        var userInfo: [String: Any] = ["type": type]
        userInfo.merge(data) { _, new in new }
        content.userInfo = userInfo
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let identifier = UUID().uuidString
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Failed to schedule notification: \(error.localizedDescription)")
            } else {
                print("✅ Local notification scheduled: \(title)")
            }
        }
    }
    
    // MARK: - Badge Management
    
    static func updateBadgeCount(_ count: Int) {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }
    
    static func clearBadge() {
        updateBadgeCount(0)
    }
    
    // MARK: - App Lifecycle for Supabase Realtime
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Reconnect Supabase realtime subscriptions
        NotificationCenter.default.post(name: NSNotification.Name("AppDidBecomeActive"), object: nil)
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Pause Supabase realtime subscriptions (optional)
        NotificationCenter.default.post(name: NSNotification.Name("AppWillResignActive"), object: nil)
    }
}

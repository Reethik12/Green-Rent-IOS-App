//
//  ContentView.swift
//  GreenRent
//
//  Root view that handles app navigation based on auth state
//

import SwiftUI

struct ContentView: View {
    
    // MARK: - ViewModels
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var homeVM = HomeViewModel()
    @StateObject private var bookingVM = BookingViewModel()
    @StateObject private var profileVM = ProfileViewModel()
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if authVM.isLoading {
                LoadingView(message: "Loading...")
            }
            else if !authVM.isAuthenticated {
                OnboardingView()
                    .environmentObject(authVM)
            }
            else {
                MainTabView()
                    .environmentObject(authVM)
                    .environmentObject(homeVM)
                    .environmentObject(bookingVM)
                    .environmentObject(profileVM)
            }
        }
        .onAppear {
            authVM.checkAuthState()
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var bookingVM: BookingViewModel
    @EnvironmentObject var profileVM: ProfileViewModel
    
    var body: some View {
        TabView {
            
            // HOME
            HomeView()
                .environmentObject(homeVM)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // BOOKINGS
            MyBookingsView()
                .environmentObject(bookingVM)
                .tabItem {
                    Label("Bookings", systemImage: "calendar")
                }
            
            // LISTINGS
            MyListingsView()
                .tabItem {
                    Label("My Items", systemImage: "cube.box.fill")
                }
            
            // WALLET
            WalletView()
                .environmentObject(authVM)
                .tabItem {
                    Label("Wallet", systemImage: "wallet.pass.fill")
                }
            
            // PROFILE
            ProfileView()
                .environmentObject(profileVM)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .tint(Theme.Colors.primary)
    }
}

#Preview {
    ContentView()
}

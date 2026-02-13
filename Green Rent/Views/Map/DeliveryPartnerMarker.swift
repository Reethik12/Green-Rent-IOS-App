//
//  DeliveryPartnerMarker.swift
//  GreenRent
//
//  Custom map marker for showing delivery partners / couriers
//

import SwiftUI
import MapKit

struct DeliveryPartnerMarker: View {
    
    // MARK: - Properties
    
    let partnerName: String
    let isActive: Bool
    let etaMinutes: Int?
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isActive ? Theme.Colors.success : Theme.Colors.warning)
                    .frame(width: 36, height: 36)
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                
                Image(systemName: isActive ? "bicycle.circle.fill" : "figure.walk.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }
            
            if let eta = etaMinutes {
                Text("\(eta) min")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.Colors.surface)
                    .cornerRadius(6)
            }
        }
    }
}

// MARK: - Map Annotation Wrapper

struct DeliveryPartnerAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let name: String
    let isActive: Bool
    let eta: Int?
}

// MARK: - Preview

#Preview("Delivery Partner Marker") {
    VStack(spacing: 20) {
        DeliveryPartnerMarker(
            partnerName: "Arun",
            isActive: true,
            etaMinutes: 5
        )
        
        DeliveryPartnerMarker(
            partnerName: "Ravi",
            isActive: false,
            etaMinutes: nil
        )
    }
    .padding()
    .background(Theme.Colors.background)
}

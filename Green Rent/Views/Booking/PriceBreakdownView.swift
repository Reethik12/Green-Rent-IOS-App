//
//  PriceBreakdownView.swift
//  GreenRent
//
//  Pricing summary card for booking flow
//

import SwiftUI

struct PriceBreakdownView: View {
    
    // MARK: - Dependencies
    
    @ObservedObject var viewModel: BookingViewModel
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if let breakdown = viewModel.priceBreakdown,
               let item = viewModel.selectedItem {
                content(for: breakdown, item: item)
            } else {
                placeholder
            }
        }
    }
    
    // MARK: - Content
    
    private func content(for breakdown: PriceBreakdown, item: Item) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            header
            
            VStack(spacing: Theme.Spacing.sm) {
                rentalRow(item: item, breakdown: breakdown)
                
                if let deliveryFee = breakdown.deliveryFee, deliveryFee > 0 {
                    row(
                        title: "Delivery fee",
                        subtitle: "Set by owner for this item",
                        amount: deliveryFee
                    )
                }
                
                row(
                    title: "Platform fee",
                    subtitle: "Supports GreenRent operations and safety features",
                    amount: breakdown.platformFee
                )
                
                Divider()
                    .padding(.vertical, Theme.Spacing.xs)
                
                row(
                    title: "Refundable security deposit",
                    subtitle: "Held safely and returned after successful return",
                    amount: breakdown.deposit
                )
            }
            
            Divider()
                .padding(.vertical, Theme.Spacing.xs)
            
            totalRow(total: breakdown.total)
            
            paymentNote
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border, lineWidth: 1)
        )
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Price breakdown")
                    .font(Theme.Typography.subheadline)
                
                if let days = daysLabel {
                    Text(days)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Spacer()
        }
    }
    
    private var daysLabel: String? {
        guard let item = viewModel.selectedItem else { return nil }
        let days = viewModel.rentalDays
        
        return "\(days) day\(days == 1 ? "" : "s") @ ₹\(Int(item.pricePerDay))/day"
    }
    
    // MARK: - Rows
    
    private func rentalRow(item: Item, breakdown: PriceBreakdown) -> some View {
        row(
            title: "Rental price",
            subtitle: nil,
            amount: breakdown.subtotal
        )
    }
    
    private func row(title: String, subtitle: String?, amount: Double) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.Typography.caption)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            Text("₹\(Int(amount))")
                .font(Theme.Typography.caption)
                .fontWeight(.semibold)
        }
    }
    
    private func totalRow(total: Double) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Total payable")
                    .font(Theme.Typography.body)
                    .fontWeight(.semibold)
                
                Text("(including deposit)")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            Text("₹\(Int(total))")
                .font(Theme.Typography.title3)
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.primary)
        }
    }
    
    // MARK: - Payment Note
    
    private var paymentNote: some View {
        let method = viewModel.selectedPaymentMethod
        
        return HStack(alignment: .top, spacing: Theme.Spacing.xs) {
            Image(systemName: "info.circle")
                .font(.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.top, 2)
            
            Text(noteText(for: method))
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    private func noteText(for method: PaymentMethod) -> String {
        switch method {
        case .upi:
            return "UPI payments are mocked in this prototype. No real money will be charged."
        case .wallet:
            return "Wallet payments will deduct from your GreenRent balance in a real app. Here it is mocked."
        case .cod:
            return "For Cash on Delivery, you pay the full amount directly to the owner at pickup or delivery."
        @unknown default:
            return "Payment flow is mocked for demo purposes. No real transactions are processed."
        }
    }
    
    // MARK: - Placeholder
    
    private var placeholder: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                .fill(Theme.Colors.surfaceSecondary)
                .frame(height: 16)
            
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                .fill(Theme.Colors.surfaceSecondary)
                .frame(height: 12)
            
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                .fill(Theme.Colors.surfaceSecondary)
                .frame(height: 12)
        }
        .redacted(reason: .placeholder)
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
}

// MARK: - Preview

#if DEBUG
struct PriceBreakdownView_Previews: PreviewProvider {
    static var previews: some View {
        let vm = BookingViewModel()
        vm.initializeBooking(item: MockData.camera)
        
        return PriceBreakdownView(viewModel: vm)
            .padding()
            .background(Theme.Colors.background)
    }
}
#endif

//
//  PaymentMethodView.swift
//  GreenRent
//
//  Bottom sheet for choosing payment method (UPI / COD / Wallet)
//

import SwiftUI

struct PaymentMethodView: View {
    
    // MARK: - Dependencies
    
    @ObservedObject var viewModel: BookingViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Local State
    
    @State private var tempSelection: PaymentMethod
    
    // MARK: - Init
    
    init(viewModel: BookingViewModel) {
        self.viewModel = viewModel
        _tempSelection = State(initialValue: viewModel.selectedPaymentMethod)
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            header
            
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    paymentMethodCard(.upi)
                    paymentMethodCard(.cod)
                    paymentMethodCard(.wallet)
                }
                .padding(.top, Theme.Spacing.sm)
            }
            
            footer
            
            primaryButton
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.lg)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 0)
        }
        .background(Theme.Colors.background.ignoresSafeArea())
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Choose payment method")
                    .font(Theme.Typography.title3)
                
                Text("Select how you want to pay for this rental.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .padding(8)
                    .background(Theme.Colors.surfaceSecondary)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Method Card
    
    private func paymentMethodCard(_ method: PaymentMethod) -> some View {
        let isSelected = tempSelection == method
        
        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                tempSelection = method
            }
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                icon(for: method)
                    .font(.title3)
                    .frame(width: 32, height: 32)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title(for: method))
                        .font(Theme.Typography.subheadline)
                    
                    Text(description(for: method))
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.Colors.primary)
                        .font(.title3)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(Theme.Colors.textSecondary.opacity(0.4))
                        .font(.title3)
                }
            }
            .padding(Theme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .fill(isSelected
                          ? Theme.Colors.primary.opacity(0.06)
                          : Theme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .strokeBorder(
                        isSelected ? Theme.Colors.primary : Theme.Colors.border,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Footer
    
    private var footer: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "lock.shield")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.success)
                
                Text("All payments are securely handled. For this prototype, UPI and Wallet are mock flows.")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            if let breakdown = viewModel.priceBreakdown {
                HStack {
                    Text("To pay now")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Spacer()
                    
                    Text("₹\(Int(breakdown.total))")
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Primary Button
    
    private var primaryButton: some View {
        Button {
            // Push selection back to view model
            viewModel.selectedPaymentMethod = tempSelection
            
            // If UPI selected, open mock UPI sheet when booking flow calls it
            if tempSelection == .upi {
                viewModel.showUPIMockSheet = true
            }
            
            dismiss()
        } label: {
            Text(confirmButtonTitle)
                .font(Theme.Typography.body.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.md)
                .background(Theme.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(Theme.Layout.cornerRadiusMD)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.priceBreakdown == nil)
        .opacity(viewModel.priceBreakdown == nil ? 0.6 : 1)
    }
    
    // MARK: - Helpers
    
    private var confirmButtonTitle: String {
        switch tempSelection {
        case .upi:
            return "Continue with UPI"
        case .cod:
            return "Confirm Cash on Delivery"
        case .wallet:
            return "Pay with Wallet"
        @unknown default:
            return "Confirm payment method"
        }
    }
    
    private func title(for method: PaymentMethod) -> String {
        switch method {
        case .upi:    return "UPI (Mock)"
        case .cod:    return "Cash on Delivery"
        case .wallet: return "GreenRent Wallet"
        @unknown default:
            return "Payment"
        }
    }
    
    private func description(for method: PaymentMethod) -> String {
        switch method {
        case .upi:
            return "Pay securely using UPI apps (mock flow for testing – no real charges)."
        case .cod:
            return "Reserve now and pay the full amount in cash at pickup or delivery."
        case .wallet:
            return "Use your GreenRent wallet balance to pay instantly."
        @unknown default:
            return ""
        }
    }
    
    private func icon(for method: PaymentMethod) -> some View {
        switch method {
        case .upi:
            return AnyView(
                Image(systemName: "wave.3.forward.circle.fill")
                    .foregroundColor(Theme.Colors.primary)
            )
        case .cod:
            return AnyView(
                Image(systemName: "banknote.fill")
                    .foregroundColor(Theme.Colors.success)
            )
        case .wallet:
            return AnyView(
                Image(systemName: "wallet.pass.fill")
                    .foregroundColor(Theme.Colors.info)
            )
        @unknown default:
            return AnyView(
                Image(systemName: "creditcard.fill")
                    .foregroundColor(Theme.Colors.primary)
            )
        }
    }
}

// MARK: - Preview

#if DEBUG
struct PaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        let vm = BookingViewModel.preview
        PaymentMethodView(viewModel: vm)
            .background(Theme.Colors.background)
    }
}
#endif

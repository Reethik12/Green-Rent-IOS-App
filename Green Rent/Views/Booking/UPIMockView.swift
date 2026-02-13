//
//  UPIMockView.swift
//  GreenRent
//
//  Mock UPI payment screen for demo flow
//

import SwiftUI

struct UPIMockView: View {
    
    // MARK: - Dependencies
    
    @ObservedObject var viewModel: BookingViewModel
    
    // MARK: - Local State
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedAppId: String = "gpay"
    
    // MARK: - Constants
    
    private struct UPIApp: Identifiable {
        let id: String
        let name: String
        let icon: String
        let description: String
    }
    
    private let upiApps: [UPIApp] = [
        UPIApp(
            id: "gpay",
            name: "Google Pay",
            icon: "g.circle.fill",
            description: "Pay using your Google Pay UPI ID"
        ),
        UPIApp(
            id: "phonepe",
            name: "PhonePe",
            icon: "p.circle.fill",
            description: "Fast, secure UPI payments"
        ),
        UPIApp(
            id: "paytm",
            name: "Paytm",
            icon: "pay.circle.fill",
            description: "Pay using Paytm UPI"
        ),
        UPIApp(
            id: "bhim",
            name: "BHIM",
            icon: "b.circle.fill",
            description: "Official BHIM UPI app"
        )
    ]
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.lg) {
                headerSection
                
                amountSection
                
                upiAppsSection
                
                Spacer(minLength: Theme.Spacing.lg)
                
                payButton
                
                secureNote
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle("Mock UPI Payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        viewModel.showUPIMockSheet = false
                        dismiss()
                    }
                    .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .onAppear {
                // Sync with view model if already selected
                if let selected = viewModel.selectedUPIApp,
                   upiApps.contains(where: { $0.id == selected }) {
                    selectedAppId = selected
                } else {
                    viewModel.selectedUPIApp = selectedAppId
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("This is a demo UPI flow")
                .font(Theme.Typography.subheadline)
            
            Text("No real money will be charged. We simulate a typical UPI payment handoff and response.")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var amountSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Payable amount")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text(formattedAmount)
                        .font(Theme.Typography.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.primary)
                }
                
                Spacer()
            }
            
            if let itemTitle = viewModel.selectedItem?.title {
                Text("For booking: \(itemTitle)")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(2)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    private var upiAppsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Choose UPI app")
                .font(Theme.Typography.subheadline)
            
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(upiApps) { app in
                    upiAppRow(app)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func upiAppRow(_ app: UPIApp) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedAppId = app.id
                viewModel.selectedUPIApp = app.id
            }
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.surfaceSecondary)
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: app.icon)
                        .font(.system(size: 20))
                        .foregroundColor(Theme.Colors.primary)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(app.name)
                        .font(Theme.Typography.body)
                    
                    Text(app.description)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: selectedAppId == app.id ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(selectedAppId == app.id ? Theme.Colors.primary : Theme.Colors.textSecondary.opacity(0.6))
            }
            .padding(Theme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(selectedAppId == app.id ? Theme.Colors.primary.opacity(0.05) : Theme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .stroke(
                        selectedAppId == app.id ? Theme.Colors.primary : Theme.Colors.border,
                        lineWidth: selectedAppId == app.id ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private var payButton: some View {
        Button(action: payTapped) {
            HStack {
                if viewModel.isProcessingPayment {
                    ProgressView()
                        .progressViewStyle(.circular)
                } else {
                    Image(systemName: "arrow.right.circle.fill")
                }
                
                Text(payButtonTitle)
                    .font(Theme.Typography.body)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .buttonStyle(.borderedProminent)
        .disabled(viewModel.isProcessingPayment || viewModel.priceBreakdown == nil)
    }
    
    private var secureNote: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.xs) {
            Image(systemName: "lock.shield")
                .font(.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.top, 2)
            
            Text("This is a mock payment screen for prototype and testing. In a real app, this would open your chosen UPI app with the correct amount and UPI ID.")
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Helpers
    
    private var formattedAmount: String {
        let amount = viewModel.priceBreakdown?.total ?? 0
        return "₹\(Int(amount))"
    }
    
    private var payButtonTitle: String {
        let appName = upiApps.first { $0.id == selectedAppId }?.name ?? "UPI"
        let amount = Int(viewModel.priceBreakdown?.total ?? 0)
        return "Pay ₹\(amount) with \(appName)"
    }
    
    private func payTapped() {
        guard !viewModel.isProcessingPayment else { return }
        
        let appName = upiApps.first { $0.id == selectedAppId }?.name ?? selectedAppId
        
        Task {
            await viewModel.processUPIPayment(upiApp: appName)
            if viewModel.paymentSuccess {
                viewModel.showUPIMockSheet = false
                dismiss()
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct UPIMockView_Previews: PreviewProvider {
    static var previews: some View {
        let vm = BookingViewModel()
        vm.initializeBooking(item: MockData.camera)
        
        return UPIMockView(viewModel: vm)
            .padding()
            .background(Theme.Colors.background)
    }
}
#endif

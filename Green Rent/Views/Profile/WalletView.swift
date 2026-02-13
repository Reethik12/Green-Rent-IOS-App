//
//  WalletView.swift
//  GreenRent
//
//  Wallet screen for balance, transactions and top-ups
//

import SwiftUI

struct WalletView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var authVM: AuthViewModel
    
    // MARK: - State
    
    @State private var showAddMoneySheet = false
    @State private var showWithdrawSheet = false
    
    @State private var addAmountText = ""
    @State private var withdrawAmountText = ""
    
    @State private var localError: String?
    @State private var localSuccess: String?
    
    @State private var selectedFilter: WalletFilter = .all
    
    // Local transactions until you wire a WalletService
    @State private var transactions: [WalletTransaction] = WalletTransaction.mockList
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    if let errorText = localError ?? authVM.error {
                        ErrorView(message: errorText)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.top, Theme.Spacing.md)
                    }
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: Theme.Spacing.lg) {
                            balanceCard
                                .padding(.horizontal, Theme.Spacing.lg)
                                .padding(.top, Theme.Spacing.lg)
                            
                            quickActions
                                .padding(.horizontal, Theme.Spacing.lg)
                            
                            statsRow
                                .padding(.horizontal, Theme.Spacing.lg)
                            
                            transactionsSection
                                .padding(.horizontal, Theme.Spacing.lg)
                                .padding(.bottom, Theme.Spacing.xl)
                        }
                    }
                }
                
                if authVM.isLoading {
                    LoadingView(message: "Updating wallet…")
                }
            }
            .navigationTitle("My Wallet")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAddMoneySheet) {
                amountSheet(
                    title: "Add money",
                    subtitle: "Top up your GreenRent wallet to pay faster and unlock instant bookings.",
                    primaryLabel: "Add to wallet",
                    isAddFlow: true
                )
            }
            .sheet(isPresented: $showWithdrawSheet) {
                amountSheet(
                    title: "Withdraw money",
                    subtitle: "Send your wallet balance back to your bank or UPI ID.",
                    primaryLabel: "Withdraw",
                    isAddFlow: false
                )
            }
            .alert("Success", isPresented: Binding(
                get: { localSuccess != nil },
                set: { _ in localSuccess = nil }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(localSuccess ?? "")
            }
        }
    }
    
    // MARK: - Sections
    
    private var balanceCard: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Available balance")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        Text(currentBalanceText)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(Theme.Colors.text)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Currency")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(authVM.currentUser?.currency ?? "INR")
                            .font(Theme.Typography.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.surfaceSecondary)
                            .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    }
                }
                
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "shield.checkerboard")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.success)
                    
                    Text("Wallet payments are secure. Refunds go back to this balance first.")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    private var quickActions: some View {
        HStack(spacing: Theme.Spacing.md) {
            GRButton(
                title: "Add money",
                style: .primary,
                size: .medium,
                icon: "plus.circle.fill"
            ) {
                localError = nil
                addAmountText = ""
                showAddMoneySheet = true
            }
            
            GRButton(
                title: "Withdraw",
                style: .secondary,
                size: .medium,
                icon: "arrow.up.circle"
            ) {
                localError = nil
                withdrawAmountText = ""
                showWithdrawSheet = true
            }
            
            Spacer()
        }
    }
    
    private var statsRow: some View {
        HStack(spacing: Theme.Spacing.lg) {
            walletStat(
                label: "Total spent",
                value: "₹\(Int(BookingViewModel.preview.totalSpent))"
            )
            
            walletStat(
                label: "Bookings paid",
                value: "\(BookingViewModel.preview.statistics.completedBookings)"
            )
            
            walletStat(
                label: "Refunds received",
                value: "₹\(mockRefundAmount)"
            )
        }
    }
    
    private func walletStat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
            Text(value)
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.text)
        }
    }
    
    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Recent activity")
                    .font(Theme.Typography.subheadline)
                
                Spacer()
                
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(WalletFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 220)
            }
            
            if filteredTransactions.isEmpty {
                VStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "wallet.pass")
                        .font(.title3)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("No transactions yet")
                        .font(Theme.Typography.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("When you pay for rentals or receive refunds, they will show up here.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.xl)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadius)
            } else {
                VStack(spacing: 0) {
                    ForEach(filteredTransactions) { tx in
                        transactionRow(tx)
                        
                        if tx.id != filteredTransactions.last?.id {
                            Divider()
                                .padding(.leading, 44)
                        }
                    }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadius)
            }
        }
    }
    
    private func transactionRow(_ tx: WalletTransaction) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(tx.type.backgroundColor)
                    .frame(width: 32, height: 32)
                Image(systemName: tx.type.icon)
                    .font(.caption)
                    .foregroundColor(tx.type.foregroundColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(tx.title)
                    .font(Theme.Typography.body)
                
                HStack(spacing: 4) {
                    Text(tx.date.formatted("d MMM, h:mm a"))
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    if let reference = tx.reference {
                        Text("·")
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(reference)
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(tx.amountText)
                    .font(Theme.Typography.body)
                    .foregroundColor(tx.type == .credit ? Theme.Colors.success : Theme.Colors.text)
                
                Text(tx.type.label)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Amount Sheet
    
    @ViewBuilder
    private func amountSheet(
        title: String,
        subtitle: String,
        primaryLabel: String,
        isAddFlow: Bool
    ) -> some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text(title)
                            .font(Theme.Typography.title3)
                        
                        Text(subtitle)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    GRTextField(
                        title: "Amount",
                        placeholder: "Enter amount in rupees",
                        text: isAddFlow ? $addAmountText : $withdrawAmountText
                    )
                    
                    quickAmountChips(isAddFlow: isAddFlow)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Current wallet balance")
                            .font(Theme.Typography.caption2)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(currentBalanceText)
                            .font(Theme.Typography.subheadline)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer()
                    
                    GRButton(
                        title: primaryLabel,
                        style: .primary,
                        size: .large,
                        isLoading: authVM.isLoading,
                        isDisabled: !canSubmitAmount(isAddFlow: isAddFlow)
                    ) {
                        Task {
                            await handleAmountAction(isAddFlow: isAddFlow)
                        }
                    }
                }
                .padding(Theme.Spacing.lg)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        if isAddFlow {
                            showAddMoneySheet = false
                        } else {
                            showWithdrawSheet = false
                        }
                    }
                    .foregroundColor(Theme.Colors.textSecondary)
                }
            }
        }
    }
    
    private func quickAmountChips(isAddFlow: Bool) -> some View {
        let amounts = [500, 1000, 2000]
        
        return HStack(spacing: Theme.Spacing.sm) {
            ForEach(amounts, id: \.self) { value in
                Button {
                    if isAddFlow {
                        addAmountText = "\(value)"
                    } else {
                        withdrawAmountText = "\(value)"
                    }
                } label: {
                    Text("₹\(value)")
                        .font(Theme.Typography.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surfaceSecondary)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Actions
    
    private func canSubmitAmount(isAddFlow: Bool) -> Bool {
        let text = isAddFlow ? addAmountText : withdrawAmountText
        guard let value = Double(text), value > 0 else { return false }
        
        if !isAddFlow {
            // Withdraw: must have balance
            let balance = authVM.currentUser?.walletBalance ?? 0
            if value > balance { return false }
        }
        
        return true
    }
    
    private func handleAmountAction(isAddFlow: Bool) async {
        guard var user = authVM.currentUser else {
            localError = "Please sign in to use wallet"
            return
        }
        
        let text = isAddFlow ? addAmountText : withdrawAmountText
        guard let value = Double(text), value > 0 else {
            localError = "Enter a valid amount"
            return
        }
        
        // Withdraw check
        if !isAddFlow {
            let balance = user.walletBalance
            if value > balance {
                localError = "Amount exceeds available balance"
                return
            }
        }
        
        localError = nil
        
        let oldBalance = user.walletBalance
        let newBalance = isAddFlow ? (oldBalance + value) : (oldBalance - value)
        user.walletBalance = newBalance
        
        await authVM.updateProfile(user: user)
        
        if let err = authVM.error {
            localError = err
            user.walletBalance = oldBalance
            return
        }
        
        appendLocalTransaction(amount: value, isAddFlow: isAddFlow)
        
        localSuccess = isAddFlow
            ? "Amount added to your wallet."
            : "Withdrawal request created."
        
        if isAddFlow {
            showAddMoneySheet = false
        } else {
            showWithdrawSheet = false
        }
    }
    
    private func appendLocalTransaction(amount: Double, isAddFlow: Bool) {
        let type: WalletTransactionType = isAddFlow ? .credit : .debit
        let title = isAddFlow ? "Wallet top-up" : "Withdrawal request"
        
        let tx = WalletTransaction(
            title: title,
            date: Date(),
            amount: amount,
            type: type,
            reference: "WALLET_\(UUID().uuidString.prefix(8))"
        )
        
        transactions.insert(tx, at: 0)
    }
    
    // MARK: - Computed
    
    private var currentBalanceText: String {
        authVM.currentUser?.formattedWalletBalance ?? "₹0"
    }
    
    private var mockRefundAmount: Int {
        // Just a small helper for display
        let refunds = transactions.filter { $0.type == .refund }.map { Int($0.amount) }
        return refunds.reduce(0, +)
    }
    
    private var filteredTransactions: [WalletTransaction] {
        switch selectedFilter {
        case .all:
            return transactions
        case .credits:
            return transactions.filter { $0.type == .credit || $0.type == .refund }
        case .debits:
            return transactions.filter { $0.type == .debit }
        }
    }
}

// MARK: - Filter

enum WalletFilter: String, CaseIterable {
    case all = "All"
    case credits = "Credits"
    case debits = "Debits"
}

// MARK: - Transaction Model

struct WalletTransaction: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let amount: Double
    let type: WalletTransactionType
    let reference: String?
    
    var amountText: String {
        let sign = type == .debit ? "-" : "+"
        return "\(sign)₹\(Int(amount))"
    }
}

// MARK: - Transaction Type

enum WalletTransactionType {
    case credit
    case debit
    case refund
    
    var label: String {
        switch self {
        case .credit:
            return "Added to wallet"
        case .debit:
            return "Paid from wallet"
        case .refund:
            return "Refund"
        }
    }
    
    var icon: String {
        switch self {
        case .credit:
            return "arrow.down.left.circle.fill"
        case .debit:
            return "arrow.up.right.circle.fill"
        case .refund:
            return "arrow.uturn.left.circle.fill"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .credit, .refund:
            return Theme.Colors.success.opacity(0.12)
        case .debit:
            return Theme.Colors.error.opacity(0.1)
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .credit, .refund:
            return Theme.Colors.success
        case .debit:
            return Theme.Colors.error
        }
    }
}

// MARK: - Mock

extension WalletTransaction {
    static var mockList: [WalletTransaction] {
        [
            WalletTransaction(
                title: "Booking payment · PS5 Console",
                date: Date().adding(hours: -3),
                amount: 2000,
                type: .debit,
                reference: "BOOK_12345"
            ),
            WalletTransaction(
                title: "Refund · Booking cancelled",
                date: Date().adding(days: -1),
                amount: 600,
                type: .refund,
                reference: "REF_98765"
            ),
            WalletTransaction(
                title: "Wallet top-up",
                date: Date().adding(days: -2),
                amount: 1500,
                type: .credit,
                reference: "WALLET_AB12CD"
            )
        ]
    }
}

// MARK: - Preview

#Preview("WalletView") {
    WalletView()
        .environmentObject(AuthViewModel.preview)
        .background(Theme.Colors.background)
}

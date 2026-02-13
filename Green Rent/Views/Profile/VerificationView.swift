//
//  VerificationView.swift
//  GreenRent
//
//  Identity verification flow for trusted rentals
//

import SwiftUI

struct VerificationView: View {
    
    // MARK: - Environment
    
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var documentType: VerificationDocumentType = .governmentID
    @State private var fullName: String = ""
    @State private var documentNumber: String = ""
    @State private var addressLine: String = ""
    @State private var additionalInfo: String = ""
    @State private var agreeToVerificationPolicy: Bool = false
    
    @State private var isSubmitting = false
    @State private var localError: String?
    @State private var localSuccess: String?
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    header
                    
                    Divider()
                        .padding(.horizontal, Theme.Spacing.lg)
                    
                    content
                }
                
                if isSubmitting || authVM.isLoading {
                    LoadingView(message: "Submitting your verification…")
                }
            }
            .alert("Success", isPresented: Binding(
                get: { localSuccess != nil },
                set: { _ in localSuccess = nil }
            )) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text(localSuccess ?? "")
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                prefillFromUser()
            }
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Theme.Colors.surface)
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Verify your identity")
                    .font(Theme.Typography.title3)
                Text("Build trust and unlock higher value rentals.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.md)
    }
    
    // MARK: - Content
    
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: Theme.Spacing.lg) {
                
                if let errorText = localError ?? authVM.error {
                    ErrorView(message: errorText)
                        .padding(.horizontal, Theme.Spacing.lg)
                }
                
                statusCard
                    .padding(.horizontal, Theme.Spacing.lg)
                
                infoCard
                    .padding(.horizontal, Theme.Spacing.lg)
                
                formSection
                    .padding(.horizontal, Theme.Spacing.lg)
                
                policySection
                    .padding(.horizontal, Theme.Spacing.lg)
                
                submitButton
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.xl)
            }
            .padding(.top, Theme.Spacing.lg)
        }
    }
    
    // MARK: - Status Card
    
    private var statusCard: some View {
        GRCard {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                Image(systemName: currentVerificationIcon)
                    .font(.title3)
                    .foregroundColor(currentVerificationColor)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(currentVerificationTitle)
                        .font(Theme.Typography.subheadline)
                    
                    Text(currentVerificationSubtitle)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Info Card
    
    private var infoCard: some View {
        GRCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Why we ask for this")
                    .font(Theme.Typography.caption)
                    .fontWeight(.semibold)
                
                bullet("Helps other users trust who they are renting from.")
                bullet("Required for higher-value or long duration rentals.")
                bullet("Your documents are stored securely and never shared publicly.")
            }
        }
    }
    
    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Circle()
                .fill(Theme.Colors.primary)
                .frame(width: 4, height: 4)
                .padding(.top, 6)
            
            Text(text)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - Form
    
    private var formSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Verification details")
                .font(Theme.Typography.subheadline)
            
            // Document type
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Document type")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(VerificationDocumentType.allCases, id: \.self) { type in
                        Button {
                            documentType = type
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: type.icon)
                                    .font(.caption2)
                                
                                Text(type.title)
                                    .font(Theme.Typography.caption2)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(type == documentType
                                          ? Theme.Colors.primary.opacity(0.12)
                                          : Theme.Colors.surfaceSecondary)
                            )
                            .foregroundColor(
                                type == documentType
                                ? Theme.Colors.primary
                                : Theme.Colors.textSecondary
                            )
                        }
                    }
                }
            }
            
            GRTextField(
                title: "Full name on document",
                placeholder: "Enter full legal name",
                text: $fullName
            )
            
            GRTextField(
                title: documentType.numberLabel,
                placeholder: documentType.numberPlaceholder,
                text: $documentNumber
            )
            
            GRTextField(
                title: "Address (optional)",
                placeholder: "As per document (optional)",
                text: $addressLine
            )
            
            GRTextField(
                title: "Additional information (optional)",
                placeholder: "Any notes for the review team…",
                text: $additionalInfo,
                isMultiline: true
            )
        }
    }
    
    // MARK: - Policy Section
    
    private var policySection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Toggle(isOn: $agreeToVerificationPolicy) {
                Text("I confirm these details are accurate and I agree to GreenRent’s verification policy.")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.text)
            }
            .tint(Theme.Colors.primary)
            
            Text("You can request deletion of your verification data at any time from the Privacy & Security settings.")
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
    
    // MARK: - Submit Button
    
    private var submitButton: some View {
        GRButton(
            title: currentButtonTitle,
            style: .primary,
            size: .large,
            icon: "checkmark.seal.fill",
            isLoading: isSubmitting || authVM.isLoading,
            isDisabled: !canSubmit
        ) {
            Task {
                await submitVerification()
            }
        }
    }
    
    private var canSubmit: Bool {
        guard authVM.currentUser != nil else { return false }
        guard !fullName.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard !documentNumber.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard agreeToVerificationPolicy else { return false }
        return true
    }
    
    // MARK: - Helpers
    
    private func prefillFromUser() {
        guard let user = authVM.currentUser else { return }
        if fullName.isEmpty {
            fullName = user.name
        }
        if addressLine.isEmpty, let addr = user.address {
            addressLine = addr
        }
    }
    
    private func submitVerification() async {
        guard var user = authVM.currentUser else {
            localError = "Please sign in to continue."
            return
        }
        
        localError = nil
        localSuccess = nil
        isSubmitting = true
        
        // Prepare simple document description to store
        var documents = user.verificationDocuments ?? []
        let description = "\(documentType.rawValue): \(documentNumber)"
        if !documents.contains(description) {
            documents.append(description)
        }
        
        user.verificationStatus = .pending
        user.verificationDocuments = documents
        
        do {
            await authVM.updateProfile(user: user)
            
            if let err = authVM.error {
                localError = err
            } else {
                localSuccess = "Your details have been submitted for review. We'll notify you once it's done."
            }
        } catch {
            // In case updateProfile throws (even though it's already wrapped)
            localError = error.localizedDescription
        }
        
        isSubmitting = false
    }
    
    // MARK: - Derived Status Text
    
    private var currentVerificationTitle: String {
        guard let user = authVM.currentUser else { return "Verification" }
        switch user.verificationStatus {
        case .notSubmitted:
            return "Verification not submitted"
        case .pending:
            return "Verification in review"
        case .approved:
            return "Verified identity"
        case .rejected:
            return "Verification rejected"
        }
    }
    
    private var currentVerificationSubtitle: String {
        guard let user = authVM.currentUser else {
            return "Sign in to start your verification."
        }
        switch user.verificationStatus {
        case .notSubmitted:
            return "Submit your ID details to increase your trust score and access premium listings."
        case .pending:
            return "Our team is currently reviewing your documents. This usually takes up to 24–48 hours."
        case .approved:
            return "Your identity has been verified. You’ll see a verified badge on your profile."
        case .rejected:
            return "Your previous verification attempt was rejected. Update the details and submit again."
        }
    }
    
    private var currentVerificationIcon: String {
        guard let user = authVM.currentUser else { return "person.badge.shield.checkmark" }
        switch user.verificationStatus {
        case .notSubmitted:
            return "shield"
        case .pending:
            return "clock.badge.exclamationmark"
        case .approved:
            return "checkmark.seal.fill"
        case .rejected:
            return "xmark.octagon.fill"
        }
    }
    
    private var currentVerificationColor: Color {
        guard let user = authVM.currentUser else { return Theme.Colors.info }
        switch user.verificationStatus {
        case .notSubmitted:
            return Theme.Colors.info
        case .pending:
            return Theme.Colors.warning
        case .approved:
            return Theme.Colors.success
        case .rejected:
            return Theme.Colors.error
        }
    }
    
    private var currentButtonTitle: String {
        guard let user = authVM.currentUser else { return "Sign in to continue" }
        switch user.verificationStatus {
        case .notSubmitted, .rejected:
            return "Submit for review"
        case .pending:
            return "Update details & resubmit"
        case .approved:
            return "Update verification details"
        }
    }
}

// MARK: - Verification Document Type

enum VerificationDocumentType: String, CaseIterable {
    case governmentID = "Government ID"
    case drivingLicense = "Driving License"
    case passport = "Passport"
    case studentID = "Student ID"
    
    var title: String {
        rawValue
    }
    
    var icon: String {
        switch self {
        case .governmentID:
            return "idcard.fill"
        case .drivingLicense:
            return "car.fill"
        case .passport:
            return "globe.asia.australia.fill"
        case .studentID:
            return "graduationcap.fill"
        }
    }
    
    var numberLabel: String {
        switch self {
        case .governmentID:
            return "ID number"
        case .drivingLicense:
            return "License number"
        case .passport:
            return "Passport number"
        case .studentID:
            return "Student ID number"
        }
    }
    
    var numberPlaceholder: String {
        switch self {
        case .governmentID:
            return "Enter government ID number"
        case .drivingLicense:
            return "Enter driving license number"
        case .passport:
            return "Enter passport number"
        case .studentID:
            return "Enter student ID number"
        }
    }
}

// MARK: - Preview

#Preview("VerificationView") {
    VerificationView()
        .environmentObject(AuthViewModel.preview)
        .background(Theme.Colors.background)
}

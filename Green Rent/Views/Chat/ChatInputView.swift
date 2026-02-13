//
//  ChatInputView.swift
//  GreenRent
//
//  Input bar for chat screen (text, attachments, UPI-style actions)
//

import SwiftUI

struct ChatInputView: View {
    
    // MARK: - Dependencies
    
    @ObservedObject var viewModel: ChatViewModel
    
    // Optional callbacks for parent view
    var onAttachMedia: (() -> Void)? = nil
    var onShareLocation: (() -> Void)? = nil
    var onShareBooking: (() -> Void)? = nil
    
    // MARK: - Environment
    
    @Environment(\.safeAreaInsets) private var safeAreaInsets
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .foregroundColor(Theme.Colors.border)
            
            VStack(spacing: Theme.Spacing.sm) {
                quickActionsRow
                
                HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                    attachButton
                    
                    messageField
                    
                    if viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        micButton
                    } else {
                        sendButton
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.Colors.background)
            }
            .padding(.bottom, safeAreaInsets.bottom > 0 ? safeAreaInsets.bottom : Theme.Spacing.xs)
            .background(Theme.Colors.background.ignoresSafeArea(edges: .bottom))
        }
    }
    
    // MARK: - Subviews
    
    private var quickActionsRow: some View {
        HStack(spacing: Theme.Spacing.sm) {
            actionChip(
                icon: "location.fill",
                title: "Share location"
            ) {
                if let onShareLocation { onShareLocation() }
                else {
                    Task { await viewModel.sendLocationMessage() }
                }
            }
            
            actionChip(
                icon: "calendar.badge.clock",
                title: "Share booking"
            ) {
                if let onShareBooking { onShareBooking() }
                else {
                    Task { await viewModel.sendBookingSummaryMessage() }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.sm)
    }
    
    private func actionChip(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                
                Text(title)
                    .font(Theme.Typography.caption2)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Theme.Colors.surfaceSecondary)
            .foregroundColor(Theme.Colors.textSecondary)
            .cornerRadius(Theme.Layout.cornerRadiusCircular)
        }
        .buttonStyle(.plain)
    }
    
    private var attachButton: some View {
        Button {
            if let onAttachMedia { onAttachMedia() }
            else {
                viewModel.showAttachmentSheet = true
            }
        } label: {
            Image(systemName: "plus.circle")
                .font(.system(size: 24))
                .foregroundColor(Theme.Colors.primary)
        }
        .buttonStyle(.plain)
    }
    
    private var micButton: some View {
        Button {
            // You can hook this to voice messages later
        } label: {
            Image(systemName: "mic.fill")
                .font(.system(size: 20))
                .padding(8)
                .background(Theme.Colors.surfaceSecondary)
                .clipShape(Circle())
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .buttonStyle(.plain)
        .disabled(true) // currently not implemented
        .opacity(0.4)
    }
    
    private var sendButton: some View {
        Button(action: sendTapped) {
            ZStack {
                Circle()
                    .fill(Theme.Colors.primary)
                    .frame(width: 34, height: 34)
                
                if viewModel.isSending {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(-5))
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isSending || viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
    
    private var messageField: some View {
        ZStack(alignment: .leading) {
            if viewModel.messageText.isEmpty {
                Text("Type a message...")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary.opacity(0.7))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            
            TextField("", text: $viewModel.messageText, axis: .vertical)
                .font(Theme.Typography.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .focused($viewModel.isInputFocused)
        }
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadiusCircular)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusCircular)
                .stroke(Theme.Colors.border, lineWidth: 1)
        )
        .frame(minHeight: 36, maxHeight: 90)
    }
    
    // MARK: - Actions
    
    private func sendTapped() {
        let trimmed = viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !viewModel.isSending else { return }
        
        Task {
            await viewModel.sendTextMessage()
        }
    }
}

// MARK: - Preview

#if DEBUG
struct ChatInputView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            Spacer()
            ChatInputView(viewModel: .preview)
        }
        .background(Theme.Colors.background)
    }
}
#endif

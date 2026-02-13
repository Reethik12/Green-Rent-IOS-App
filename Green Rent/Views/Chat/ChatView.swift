//
//  ChatView.swift
//  GreenRent
//
//  Main chat screen for renter ↔ owner conversations
//

import SwiftUI

struct ChatView: View {
    
    // MARK: - Dependencies
    
    @StateObject var viewModel: ChatViewModel
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Init
    
    init(viewModel: ChatViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            if let booking = viewModel.booking, let item = booking.item {
                bookingContextBanner(item: item, booking: booking)
            } else if let item = viewModel.chat?.item {
                itemContextBanner(item: item)
            }
            
            Divider()
                .foregroundColor(Theme.Colors.border)
            
            ZStack {
                messagesList
                
                if viewModel.isLoading && viewModel.messages.isEmpty {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(Theme.Colors.primary)
                }
            }
            
            ChatInputView(
                viewModel: viewModel,
                onAttachMedia: {
                    viewModel.showAttachmentSheet = true
                },
                onShareLocation: {
                    Task { await viewModel.sendLocationMessage() }
                },
                onShareBooking: {
                    Task { await viewModel.sendBookingSummaryMessage() }
                }
            )
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(headerTitle)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Theme.Colors.primary)
                }
            }
            
            ToolbarItem(placement: .principal) {
                ChatHeaderTitleView(
                    otherUser: viewModel.otherParticipant,
                    itemTitle: viewModel.chat?.item?.title
                )
            }
        }
        .task {
            await viewModel.loadMessages()
        }
        .onAppear {
            viewModel.markMessagesAsRead()
        }
        .sheet(isPresented: $viewModel.showAttachmentSheet) {
            AttachmentSheet(viewModel: viewModel)
        }
        .alert("Error", isPresented: .constant(viewModel.error != nil), actions: {
            Button("OK") {
                viewModel.error = nil
            }
        }, message: {
            Text(viewModel.error ?? "")
        })
    }
    
    // MARK: - Subviews
    
    private var messagesList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(viewModel.messages.groupedByDate(), id: \.date) { section in
                        dateHeader(section.date)
                        
                        ForEach(section.messages) { message in
                            MessageRowView(
                                message: message,
                                isCurrentUser: viewModel.isCurrentUser(message.senderId),
                                otherUser: viewModel.otherParticipant
                            )
                            .id(message.id)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .onChange(of: viewModel.messages.count) { _ in
                if let lastId = viewModel.messages.last?.id {
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    private func dateHeader(_ title: String) -> some View {
        HStack {
            Spacer()
            Text(title)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Theme.Colors.surfaceSecondary)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
            Spacer()
        }
        .padding(.bottom, Theme.Spacing.xs)
    }
    
    private func bookingContextBanner(item: Item, booking: Booking) -> some View {
        Button {
            viewModel.onBookingBannerTapped()
        } label: {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Theme.Colors.primary.opacity(0.15))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 18))
                            .foregroundColor(Theme.Colors.primary)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(Theme.Typography.subheadline)
                        .lineLimit(1)
                    
                    Text("\(booking.startDate.formatted("d MMM")) - \(booking.endDate.formatted("d MMM, yyyy"))")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("Tap to view booking details")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.primary)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text(booking.status.displayName)
                        .font(Theme.Typography.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(booking.status.badgeColor.opacity(0.1))
                        .foregroundColor(booking.status.badgeColor)
                        .cornerRadius(Theme.Layout.cornerRadiusCircular)
                    
                    Text("₹\(Int(booking.finalAmount))")
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadius)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.sm)
        }
        .buttonStyle(.plain)
    }
    
    private func itemContextBanner(item: Item) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                .fill(Theme.Colors.primary.opacity(0.15))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "camera.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.primary)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(Theme.Typography.subheadline)
                    .lineLimit(1)
                
                Text("From ₹\(Int(item.pricePerDay)) / day")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.sm)
    }
    
    private var headerTitle: String {
        viewModel.otherParticipant?.firstName ?? "Chat"
    }
}

// MARK: - Row View

private struct MessageRowView: View {
    let message: Message
    let isCurrentUser: Bool
    let otherUser: User?
    
    var body: some View {
        if message.isSystemMessage {
            systemMessage
        } else {
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                if isCurrentUser {
                    Spacer(minLength: 40)
                    contentBubble
                } else {
                    if let user = otherUser {
                        avatar(initials: user.initials)
                    } else {
                        avatar(initials: String(message.senderId.prefix(2)).uppercased())
                    }
                    contentBubble
                    Spacer()
                }
            }
            .padding(.vertical, 2)
        }
    }
    
    private var systemMessage: some View {
        HStack {
            Spacer()
            Text(message.displayContent)
                .font(Theme.Typography.caption2)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Theme.Colors.surfaceSecondary)
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private func avatar(initials: String) -> some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.surfaceSecondary)
                .frame(width: 30, height: 30)
            Text(initials)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.primary)
        }
    }
    
    @ViewBuilder
    private var contentBubble: some View {
        VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
            switch message.type {
            case .text:
                textBubble
            case .image:
                mediaBubble(icon: "photo", label: "Photo")
            case .video:
                mediaBubble(icon: "video.fill", label: "Video")
            case .audio:
                mediaBubble(icon: "waveform", label: message.formattedDuration ?? "Audio")
            case .document:
                mediaBubble(icon: "doc.fill", label: "Document")
            case .location:
                mediaBubble(icon: "mappin.and.ellipse", label: "Shared location")
            case .booking:
                mediaBubble(icon: "calendar.badge.clock", label: "Booking update")
            case .system:
                textBubble
            }
            
            HStack(spacing: 4) {
                Text(message.timeString)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary.opacity(0.7))
                
                if isCurrentUser {
                    Image(systemName: message.statusIcon)
                        .font(.system(size: 10))
                        .foregroundColor(Theme.Colors.textSecondary.opacity(0.7))
                }
            }
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: isCurrentUser ? .trailing : .leading)
        .padding(isCurrentUser ? .leading : .trailing, 40)
    }
    
    private var textBubble: some View {
        Text(message.displayContent)
            .font(Theme.Typography.body)
            .foregroundColor(isCurrentUser ? .white : Theme.Colors.text)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(isCurrentUser ? Theme.Colors.primary : Theme.Colors.surface)
            .cornerRadius(Theme.Layout.cornerRadiusMD, corners: isCurrentUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
    }
    
    private func mediaBubble(icon: String, label: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Theme.Typography.body)
                if let content = message.content, !content.isEmpty {
                    Text(content)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .lineLimit(1)
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(isCurrentUser ? Theme.Colors.primary : Theme.Colors.surface)
        .foregroundColor(isCurrentUser ? .white : Theme.Colors.text)
        .cornerRadius(Theme.Layout.cornerRadiusMD, corners: isCurrentUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
    }
}

// MARK: - Header Title View

struct ChatHeaderTitleView: View {
    let otherUser: User?
    let itemTitle: String?
    
    var body: some View {
        VStack(spacing: 2) {
            Text(otherUser?.firstName ?? "Chat")
                .font(Theme.Typography.subheadline)
            
            if let itemTitle = itemTitle {
                Text(itemTitle)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - Attachment Sheet (placeholder)

struct AttachmentSheet: View {
    @ObservedObject var viewModel: ChatViewModel
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        // Hook actual media picker later
                    } label: {
                        Label("Photo or Video", systemImage: "photo.on.rectangle")
                    }
                    
                    Button {
                        Task { await viewModel.sendLocationMessage() }
                    } label: {
                        Label("Share Location", systemImage: "mappin.and.ellipse")
                    }
                    
                    Button {
                        Task { await viewModel.sendBookingSummaryMessage() }
                    } label: {
                        Label("Share Booking", systemImage: "calendar.badge.clock")
                    }
                }
            }
            .navigationTitle("Attach")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        viewModel.showAttachmentSheet = false
                    }
                }
            }
        }
    }
}

// MARK: - Corner Radius Helper

private extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(
            RoundedCorner(radius: radius, corners: corners)
        )
    }
}

private struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview

#if DEBUG
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ChatView(viewModel: .preview)
        }
        .background(Theme.Colors.background)
    }
}
#endif

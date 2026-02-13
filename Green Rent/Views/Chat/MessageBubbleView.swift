//
//  MessageBubbleView.swift
//  GreenRent
//
//  Single chat bubble for text, media & system messages
//

import SwiftUI

struct MessageBubbleView: View {
    
    let message: Message
    let isCurrentUser: Bool
    let otherUser: User?
    
    var body: some View {
        if message.isSystemMessage {
            systemBubble
        } else {
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                if isCurrentUser {
                    Spacer(minLength: 40)
                    bubbleContent
                } else {
                    avatarView
                    bubbleContent
                    Spacer()
                }
            }
            .padding(.vertical, 2)
        }
    }
    
    // MARK: - System Message
    
    private var systemBubble: some View {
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
    
    // MARK: - Avatar
    
    private var avatarView: some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.surfaceSecondary)
                .frame(width: 30, height: 30)
            Text(otherUser?.initials ?? "?")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.primary)
        }
    }
    
    // MARK: - Bubble
    
    @ViewBuilder
    private var bubbleContent: some View {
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
                mediaBubble(icon: "mappin.and.ellipse", label: "Location")
            
            case .booking:
                mediaBubble(icon: "calendar.badge.clock", label: "Booking Update")
            
            case .system:
                textBubble
            }
            
            timeAndStatus
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.7,
               alignment: isCurrentUser ? .trailing : .leading)
        .padding(isCurrentUser ? .leading : .trailing, 40)
    }
    
    // MARK: - Text Bubble
    
    private var textBubble: some View {
        Text(message.displayContent)
            .font(Theme.Typography.body)
            .foregroundColor(isCurrentUser ? .white : Theme.Colors.text)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(isCurrentUser ? Theme.Colors.primary : Theme.Colors.surface)
            .cornerRadius(
                Theme.Layout.cornerRadiusMD,
                corners: bubbleCorners
            )
    }
    
    // MARK: - Media Bubble
    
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
        .cornerRadius(
            Theme.Layout.cornerRadiusMD,
            corners: bubbleCorners
        )
    }
    
    // MARK: - Timestamp + Status
    
    private var timeAndStatus: some View {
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
    
    // MARK: - Bubble Corners
    
    private var bubbleCorners: UIRectCorner {
        if isCurrentUser {
            [.topLeft, .topRight, .bottomLeft]
        } else {
            [.topLeft, .topRight, .bottomRight]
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
struct MessageBubbleView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            MessageBubbleView(
                message: .mockTextMine,
                isCurrentUser: true,
                otherUser: nil
            )
            MessageBubbleView(
                message: .mockTextOther,
                isCurrentUser: false,
                otherUser: User.mock
            )
        }
        .padding()
        .background(Theme.Colors.background)
    }
}
#endif

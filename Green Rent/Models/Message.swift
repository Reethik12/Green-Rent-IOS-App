//
//  Message.swift
//  GreenRent
//
//  Message model for chat communication
//

import Foundation

// MARK: - Message Model

struct Message: Identifiable, Codable, Equatable {
    
    // MARK: - Properties
    
    let id: String
    let chatId: String
    let senderId: String
    let receiverId: String
    
    var content: String
    var type: MessageType
    var status: MessageStatus
    
    var mediaUrl: String?
    var thumbnailUrl: String?
    var mediaType: String?
    var mediaDuration: Double?
    
    var metadata: [String: String]?
    
    var isRead: Bool
    var isDelivered: Bool
    var isEdited: Bool
    var isDeleted: Bool
    
    var replyToId: String?
    
    var createdAt: Date
    var updatedAt: Date
    var readAt: Date?
    var deliveredAt: Date?
    var deletedAt: Date?
    
    // Relationships (populated separately)
    var sender: User?
    var receiver: User?
    var replyTo: Message?
    
    // MARK: - Coding Keys
    
    enum CodingKeys: String, CodingKey {
        case id
        case chatId = "chat_id"
        case senderId = "sender_id"
        case receiverId = "receiver_id"
        case content
        case type
        case status
        case mediaUrl = "media_url"
        case thumbnailUrl = "thumbnail_url"
        case mediaType = "media_type"
        case mediaDuration = "media_duration"
        case metadata
        case isRead = "is_read"
        case isDelivered = "is_delivered"
        case isEdited = "is_edited"
        case isDeleted = "is_deleted"
        case replyToId = "reply_to_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case readAt = "read_at"
        case deliveredAt = "delivered_at"
        case deletedAt = "deleted_at"
    }
    
    // MARK: - Initialization
    
    init(
        id: String = UUID().uuidString,
        chatId: String,
        senderId: String,
        receiverId: String,
        content: String,
        type: MessageType = .text,
        status: MessageStatus = .sent,
        mediaUrl: String? = nil,
        thumbnailUrl: String? = nil,
        mediaType: String? = nil,
        mediaDuration: Double? = nil,
        metadata: [String: String]? = nil,
        isRead: Bool = false,
        isDelivered: Bool = false,
        isEdited: Bool = false,
        isDeleted: Bool = false,
        replyToId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        readAt: Date? = nil,
        deliveredAt: Date? = nil,
        deletedAt: Date? = nil,
        sender: User? = nil,
        receiver: User? = nil,
        replyTo: Message? = nil
    ) {
        self.id = id
        self.chatId = chatId
        self.senderId = senderId
        self.receiverId = receiverId
        self.content = content
        self.type = type
        self.status = status
        self.mediaUrl = mediaUrl
        self.thumbnailUrl = thumbnailUrl
        self.mediaType = mediaType
        self.mediaDuration = mediaDuration
        self.metadata = metadata
        self.isRead = isRead
        self.isDelivered = isDelivered
        self.isEdited = isEdited
        self.isDeleted = isDeleted
        self.replyToId = replyToId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.readAt = readAt
        self.deliveredAt = deliveredAt
        self.deletedAt = deletedAt
        self.sender = sender
        self.receiver = receiver
        self.replyTo = replyTo
    }
    
    // MARK: - Computed Properties
    
    /// Display content (handles deleted messages)
    var displayContent: String {
        if isDeleted {
            return "This message was deleted"
        }
        return content
    }
    
    /// Is message from current user
    func isSentByCurrentUser(_ userId: String) -> Bool {
        senderId == userId
    }
    
    /// Time string for display
    var timeString: String {
        createdAt.chatTimeString
    }
    
    /// Relative time string
    var relativeTimeString: String {
        createdAt.relativeTimeString
    }
    
    /// Is message today
    var isToday: Bool {
        createdAt.isToday
    }
    
    /// Is message yesterday
    var isYesterday: Bool {
        createdAt.isYesterday
    }
    
    /// Date header string (for grouping messages)
    var dateHeaderString: String {
        if isToday {
            return "Today"
        } else if isYesterday {
            return "Yesterday"
        } else if createdAt.isThisWeek {
            return createdAt.weekdayName
        } else {
            return createdAt.formatted("MMM d, yyyy")
        }
    }
    
    /// Message status icon
    var statusIcon: String {
        switch status {
        case .sending:
            return "clock"
        case .sent:
            return "checkmark"
        case .delivered:
            return "checkmark.circle"
        case .read:
            return "checkmark.circle.fill"
        case .failed:
            return "exclamationmark.circle"
        }
    }
    
    /// Has media
    var hasMedia: Bool {
        mediaUrl != nil
    }
    
    /// Is text message
    var isTextMessage: Bool {
        type == .text
    }
    
    /// Is image message
    var isImageMessage: Bool {
        type == .image
    }
    
    /// Is video message
    var isVideoMessage: Bool {
        type == .video
    }
    
    /// Is audio message
    var isAudioMessage: Bool {
        type == .audio
    }
    
    /// Is document message
    var isDocumentMessage: Bool {
        type == .document
    }
    
    /// Is location message
    var isLocationMessage: Bool {
        type == .location
    }
    
    /// Is system message
    var isSystemMessage: Bool {
        type == .system
    }
    
    /// Is booking related message
    var isBookingMessage: Bool {
        type == .booking
    }
    
    /// Is reply message
    var isReply: Bool {
        replyToId != nil
    }
    
    /// Can be deleted
    var canBeDeleted: Bool {
        !isDeleted && createdAt.timeIntervalSinceNow > -3600 // Within 1 hour
    }
    
    /// Can be edited
    var canBeEdited: Bool {
        !isDeleted && isTextMessage && createdAt.timeIntervalSinceNow > -900 // Within 15 minutes
    }
    
    /// Formatted media duration
    var formattedDuration: String? {
        guard let duration = mediaDuration else { return nil }
        
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        if minutes > 0 {
            return String(format: "%d:%02d", minutes, seconds)
        } else {
            return String(format: "0:%02d", seconds)
        }
    }
}

// MARK: - Message Type

enum MessageType: String, Codable, CaseIterable {
    case text = "text"
    case image = "image"
    case video = "video"
    case audio = "audio"
    case document = "document"
    case location = "location"
    case booking = "booking"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .text:
            return "Text"
        case .image:
            return "Image"
        case .video:
            return "Video"
        case .audio:
            return "Audio"
        case .document:
            return "Document"
        case .location:
            return "Location"
        case .booking:
            return "Booking"
        case .system:
            return "System"
        }
    }
    
    var icon: String {
        switch self {
        case .text:
            return "text.bubble"
        case .image:
            return "photo"
        case .video:
            return "video"
        case .audio:
            return "waveform"
        case .document:
            return "doc"
        case .location:
            return "location"
        case .booking:
            return "calendar"
        case .system:
            return "info.circle"
        }
    }
    
    var placeholder: String {
        switch self {
        case .text:
            return "Type a message..."
        case .image:
            return "📷 Photo"
        case .video:
            return "🎥 Video"
        case .audio:
            return "🎤 Voice message"
        case .document:
            return "📄 Document"
        case .location:
            return "📍 Location"
        case .booking:
            return "📅 Booking"
        case .system:
            return "System message"
        }
    }
}

// MARK: - Message Status

enum MessageStatus: String, Codable, CaseIterable {
    case sending = "sending"
    case sent = "sent"
    case delivered = "delivered"
    case read = "read"
    case failed = "failed"
    
    var displayName: String {
        switch self {
        case .sending:
            return "Sending"
        case .sent:
            return "Sent"
        case .delivered:
            return "Delivered"
        case .read:
            return "Read"
        case .failed:
            return "Failed"
        }
    }
}

// MARK: - Chat Model

struct Chat: Identifiable, Codable, Equatable {
    
    let id: String
    let itemId: String?
    let bookingId: String?
    
    let participantIds: [String]
    
    var lastMessage: Message?
    var lastMessageAt: Date?
    var unreadCount: Int
    
    var isArchived: Bool
    var isMuted: Bool
    var isPinned: Bool
    
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var participants: [User]?
    var item: Item?
    var booking: Booking?
    
    enum CodingKeys: String, CodingKey {
        case id
        case itemId = "item_id"
        case bookingId = "booking_id"
        case participantIds = "participant_ids"
        case lastMessageAt = "last_message_at"
        case unreadCount = "unread_count"
        case isArchived = "is_archived"
        case isMuted = "is_muted"
        case isPinned = "is_pinned"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    /// Other participant (not current user)
    func otherParticipant(currentUserId: String) -> User? {
        participants?.first { $0.id != currentUserId }
    }
    
    /// Has unread messages
    var hasUnreadMessages: Bool {
        unreadCount > 0
    }
    
    /// Last message preview
    var lastMessagePreview: String {
        guard let lastMessage = lastMessage else {
            return "No messages yet"
        }
        
        if lastMessage.isDeleted {
            return "Message deleted"
        }
        
        switch lastMessage.type {
        case .text:
            return lastMessage.content
        case .image:
            return "📷 Photo"
        case .video:
            return "🎥 Video"
        case .audio:
            return "🎤 Voice message"
        case .document:
            return "📄 Document"
        case .location:
            return "📍 Location"
        case .booking:
            return "📅 Booking update"
        case .system:
            return lastMessage.content
        }
    }
    
    /// Time string
    var timeString: String {
        lastMessageAt?.chatTimeString ?? ""
    }
}

// MARK: - Supabase Conversion

extension Message {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Message? {
        guard let id = dictionary["id"] as? String,
              let chatId = dictionary["chat_id"] as? String,
              let senderId = dictionary["sender_id"] as? String,
              let receiverId = dictionary["receiver_id"] as? String,
              let content = dictionary["content"] as? String,
              let typeString = dictionary["type"] as? String,
              let statusString = dictionary["status"] as? String else {
            return nil
        }
        
        guard let type = MessageType(rawValue: typeString),
              let status = MessageStatus(rawValue: statusString) else {
            return nil
        }
        
        return Message(
            id: id,
            chatId: chatId,
            senderId: senderId,
            receiverId: receiverId,
            content: content,
            type: type,
            status: status,
            mediaUrl: dictionary["media_url"] as? String,
            thumbnailUrl: dictionary["thumbnail_url"] as? String,
            mediaType: dictionary["media_type"] as? String,
            mediaDuration: dictionary["media_duration"] as? Double,
            metadata: dictionary["metadata"] as? [String: String],
            isRead: dictionary["is_read"] as? Bool ?? false,
            isDelivered: dictionary["is_delivered"] as? Bool ?? false,
            isEdited: dictionary["is_edited"] as? Bool ?? false,
            isDeleted: dictionary["is_deleted"] as? Bool ?? false,
            replyToId: dictionary["reply_to_id"] as? String,
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date(),
            readAt: Date.fromSupabase(dictionary["read_at"] as? String ?? ""),
            deliveredAt: Date.fromSupabase(dictionary["delivered_at"] as? String ?? ""),
            deletedAt: Date.fromSupabase(dictionary["deleted_at"] as? String ?? "")
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "chat_id": chatId,
            "sender_id": senderId,
            "receiver_id": receiverId,
            "content": content,
            "type": type.rawValue,
            "status": status.rawValue,
            "is_read": isRead,
            "is_delivered": isDelivered,
            "is_edited": isEdited,
            "is_deleted": isDeleted,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let mediaUrl = mediaUrl {
            dict["media_url"] = mediaUrl
        }
        
        if let thumbnailUrl = thumbnailUrl {
            dict["thumbnail_url"] = thumbnailUrl
        }
        
        if let mediaType = mediaType {
            dict["media_type"] = mediaType
        }
        
        if let mediaDuration = mediaDuration {
            dict["media_duration"] = mediaDuration
        }
        
        if let metadata = metadata {
            dict["metadata"] = metadata
        }
        
        if let replyToId = replyToId {
            dict["reply_to_id"] = replyToId
        }
        
        if let readAt = readAt {
            dict["read_at"] = readAt.supabaseTimestamp
        }
        
        if let deliveredAt = deliveredAt {
            dict["delivered_at"] = deliveredAt.supabaseTimestamp
        }
        
        if let deletedAt = deletedAt {
            dict["deleted_at"] = deletedAt.supabaseTimestamp
        }
        
        return dict
    }
}

extension Chat {
    
    /// Create from dictionary (Supabase response)
    static func from(dictionary: [String: Any]) -> Chat? {
        guard let id = dictionary["id"] as? String,
              let participantIds = dictionary["participant_ids"] as? [String] else {
            return nil
        }
        
        return Chat(
            id: id,
            itemId: dictionary["item_id"] as? String,
            bookingId: dictionary["booking_id"] as? String,
            participantIds: participantIds,
            lastMessage: nil, // Populated separately
            lastMessageAt: Date.fromSupabase(dictionary["last_message_at"] as? String ?? ""),
            unreadCount: dictionary["unread_count"] as? Int ?? 0,
            isArchived: dictionary["is_archived"] as? Bool ?? false,
            isMuted: dictionary["is_muted"] as? Bool ?? false,
            isPinned: dictionary["is_pinned"] as? Bool ?? false,
            createdAt: Date.fromSupabase(dictionary["created_at"] as? String ?? "") ?? Date(),
            updatedAt: Date.fromSupabase(dictionary["updated_at"] as? String ?? "") ?? Date()
        )
    }
    
    /// Convert to dictionary (for Supabase insert/update)
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "participant_ids": participantIds,
            "unread_count": unreadCount,
            "is_archived": isArchived,
            "is_muted": isMuted,
            "is_pinned": isPinned,
            "created_at": createdAt.supabaseTimestamp,
            "updated_at": updatedAt.supabaseTimestamp
        ]
        
        if let itemId = itemId {
            dict["item_id"] = itemId
        }
        
        if let bookingId = bookingId {
            dict["booking_id"] = bookingId
        }
        
        if let lastMessageAt = lastMessageAt {
            dict["last_message_at"] = lastMessageAt.supabaseTimestamp
        }
        
        return dict
    }
}

// MARK: - Mock Data

extension Message {
    
    static var mock: Message {
        Message(
            id: "msg_1",
            chatId: "chat_1",
            senderId: "user_1",
            receiverId: "user_2",
            content: "Hi! Is the camera still available for rent?",
            type: .text,
            status: .read,
            isRead: true,
            isDelivered: true,
            createdAt: Date().adding(hours: -2)
        )
    }
    
    static var mockReply: Message {
        Message(
            id: "msg_2",
            chatId: "chat_1",
            senderId: "user_2",
            receiverId: "user_1",
            content: "Yes, it's available! When do you need it?",
            type: .text,
            status: .read,
            isRead: true,
            isDelivered: true,
            replyToId: "msg_1",
            createdAt: Date().adding(hours: -1)
        )
    }
    
    static var mockImage: Message {
        Message(
            id: "msg_3",
            chatId: "chat_1",
            senderId: "user_1",
            receiverId: "user_2",
            content: "Here's a photo",
            type: .image,
            status: .read,
            mediaUrl: "https://example.com/photo.jpg",
            thumbnailUrl: "https://example.com/photo_thumb.jpg",
            mediaType: "image/jpeg",
            isRead: true,
            isDelivered: true,
            createdAt: Date().adding(minutes: -30)
        )
    }
    
    static var mockAudio: Message {
        Message(
            id: "msg_4",
            chatId: "chat_1",
            senderId: "user_2",
            receiverId: "user_1",
            content: "Voice message",
            type: .audio,
            status: .delivered,
            mediaUrl: "https://example.com/audio.m4a",
            mediaType: "audio/m4a",
            mediaDuration: 45.5,
            isDelivered: true,
            createdAt: Date().adding(minutes: -10)
        )
    }
    
    static var mockSystem: Message {
        Message(
            id: "msg_5",
            chatId: "chat_1",
            senderId: "system",
            receiverId: "user_1",
            content: "Booking confirmed for 3 days",
            type: .system,
            status: .delivered,
            metadata: ["booking_id": "booking_1"],
            isDelivered: true,
            createdAt: Date().adding(minutes: -5)
        )
    }
    
    static var mockList: [Message] {
        [
            mock,
            mockReply,
            mockImage,
            mockAudio,
            mockSystem
        ]
    }
}

extension Chat {
    
    static var mock: Chat {
        Chat(
            id: "chat_1",
            itemId: "item_1",
            bookingId: nil,
            participantIds: ["user_1", "user_2"],
            lastMessage: Message.mock,
            lastMessageAt: Date().adding(hours: -1),
            unreadCount: 2,
            isArchived: false,
            isMuted: false,
            isPinned: false,
            createdAt: Date().adding(days: -3),
            updatedAt: Date().adding(hours: -1)
        )
    }
    
    static var mockList: [Chat] {
        [
            mock,
            Chat(
                id: "chat_2",
                itemId: "item_2",
                bookingId: "booking_1",
                participantIds: ["user_1", "user_3"],
                lastMessage: Message.mockReply,
                lastMessageAt: Date().adding(hours: -5),
                unreadCount: 0,
                isArchived: false,
                isMuted: false,
                isPinned: true,
                createdAt: Date().adding(days: -7),
                updatedAt: Date().adding(hours: -5)
            ),
            Chat(
                id: "chat_3",
                itemId: "item_3",
                bookingId: nil,
                participantIds: ["user_1", "user_4"],
                lastMessage: Message.mockImage,
                lastMessageAt: Date().adding(days: -1),
                unreadCount: 5,
                isArchived: false,
                isMuted: true,
                isPinned: false,
                createdAt: Date().adding(days: -14),
                updatedAt: Date().adding(days: -1)
            )
        ]
    }
}

// MARK: - Message Grouping Helper

extension Array where Element == Message {
    
    /// Group messages by date for display
    func groupedByDate() -> [(date: String, messages: [Message])] {
        let grouped = Dictionary(grouping: self) { message in
            message.dateHeaderString
        }
        
        return grouped.map { (date: $0.key, messages: $0.value) }
            .sorted { $0.messages.first?.createdAt ?? Date() < $1.messages.first?.createdAt ?? Date() }
    }
}

// MARK: - Preview

#Preview("Message Bubble") {
    VStack(spacing: Theme.Spacing.md) {
        // Sent message
        HStack {
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(Message.mock.content)
                    .padding(Theme.Spacing.md)
                    .background(Theme.Colors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(Theme.Layout.cornerRadiusMD)
                
                Text(Message.mock.timeString)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        
        // Received message
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Message.mockReply.content)
                    .padding(Theme.Spacing.md)
                    .background(Theme.Colors.surface)
                    .foregroundColor(Theme.Colors.text)
                    .cornerRadius(Theme.Layout.cornerRadiusMD)
                
                Text(Message.mockReply.timeString)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            Spacer()
        }
        
        // System message
        HStack {
            Spacer()
            Text(Message.mockSystem.content)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.surface.opacity(0.5))
                .cornerRadius(Theme.Layout.cornerRadiusCircular)
            Spacer()
        }
    }
    .padding()
    .background(Theme.Colors.background)
}

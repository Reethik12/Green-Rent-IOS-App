//
//  ChatViewModel.swift
//  GreenRent
//
//  ViewModel for chat and messaging
//

import Foundation
import SwiftUI
import Combine

// MARK: - Chat View Model

@MainActor
class ChatViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Chats
    @Published var chats: [Chat] = []
    @Published var selectedChat: Chat?
    @Published var selectedChatId: String?
    
    // Messages for currently selected chat
    @Published var messages: [Message] = []
    
    // UI state
    @Published var isLoading = false
    @Published var isLoadingMessages = false
    @Published var isSending = false
    @Published var error: String?
    @Published var successMessage: String?
    
    // Composer
    @Published var messageText = ""
    @Published var isAttachmentPickerPresented = false
    @Published var isShowingScrollToBottomButton = false
    
    // Typing indicators
    @Published var isOtherUserTyping = false
    @Published var typingUserName: String?
    
    // Filters & search
    @Published var chatFilter: ChatFilter = .all
    @Published var searchText = ""
    
    // Unread count for badge
    @Published var totalUnreadCount: Int = 0
    
    // MARK: - Private Properties
    
    private let chatService = ChatService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Debounce search text
        $searchText
            .debounce(for: 0.4, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateUnreadCount()
            }
            .store(in: &cancellables)
        
        // Recalculate unread count whenever chats change
        $chats
            .sink { [weak self] _ in
                self?.updateUnreadCount()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    /// Load all chats for current user
    func loadChats(refresh: Bool = false) async {
        guard let userId = authService.currentUser?.id else {
            error = "Please sign in to view chats"
            return
        }
        
        if !refresh && !chats.isEmpty {
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let fetchedChats = try await chatService.fetchUserChats(userId: userId)
            chats = fetchedChats.sorted { ($0.lastMessageAt ?? $0.createdAt) > ($1.lastMessageAt ?? $1.createdAt) }
            isLoading = false
            print("✅ Loaded \(chats.count) chats")
        } catch {
            isLoading = false
            self.error = "Failed to load chats: \(error.localizedDescription)"
            print("❌ Failed to load chats: \(error)")
        }
    }
    
    /// Load messages for a specific chat
    func loadMessages(for chat: Chat) async {
        selectedChat = chat
        selectedChatId = chat.id
        isLoadingMessages = true
        error = nil
        
        do {
            let fetchedMessages = try await chatService.fetchMessages(chatId: chat.id)
            messages = fetchedMessages.sorted { $0.createdAt < $1.createdAt }
            isLoadingMessages = false
            
            // Mark messages as read
            await markChatAsRead(chat)
            
            print("✅ Loaded \(messages.count) messages for chat \(chat.id)")
        } catch {
            isLoadingMessages = false
            self.error = "Failed to load messages"
            print("❌ Failed to load messages: \(error)")
        }
    }
    
    /// Reload current chat messages
    func reloadCurrentChat() async {
        guard let chat = selectedChat else { return }
        await loadMessages(for: chat)
    }
    
    // MARK: - Start / Open Chat
    
    /// Open existing chat (used when user taps a chat item)
    func openChat(_ chat: Chat) async {
        await loadMessages(for: chat)
    }
    
    /// Start chat for an item (owner vs renter)
    func startChat(for item: Item) async {
        guard let currentUser = authService.currentUser else {
            error = "Please sign in to start a chat"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let chat = try await chatService.startChat(
                itemId: item.id,
                ownerId: item.ownerId,
                renterId: currentUser.id
            )
            
            // Add to chats if not already
            if !chats.contains(where: { $0.id == chat.id }) {
                chats.insert(chat, at: 0)
            }
            
            isLoading = false
            await openChat(chat)
            
            print("✅ Chat started for item \(item.id)")
        } catch {
            isLoading = false
            self.error = "Failed to start chat: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Sending Messages
    
    /// Send a text message
    func sendTextMessage() async {
        guard let currentUser = authService.currentUser else {
            error = "Please sign in to send messages"
            return
        }
        
        guard let chat = selectedChat else {
            error = "No chat selected"
            return
        }
        
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        // Determine receiver
        let receiverId = chat.participantIds.first { $0 != currentUser.id } ?? chat.participantIds.first ?? currentUser.id
        
        // Create optimistic message
        let tempMessage = Message(
            id: UUID().uuidString,
            chatId: chat.id,
            senderId: currentUser.id,
            receiverId: receiverId,
            content: trimmed,
            type: .text,
            status: .sending,
            isRead: false,
            isDelivered: false,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        messages.append(tempMessage)
        messageText = ""
        isSending = true
        
        do {
            let sentMessage = try await chatService.sendMessage(tempMessage)
            
            // Replace temp message with real one
            if let index = messages.firstIndex(where: { $0.id == tempMessage.id }) {
                messages[index] = sentMessage
            }
            
            // Update chat last message
            if let chatIndex = chats.firstIndex(where: { $0.id == chat.id }) {
                var updatedChat = chats[chatIndex]
                updatedChat.lastMessage = sentMessage
                updatedChat.lastMessageAt = sentMessage.createdAt
                chats[chatIndex] = updatedChat
            }
            
            isSending = false
            print("✅ Message sent: \(sentMessage.id)")
        } catch {
            isSending = false
            self.error = "Failed to send message"
            print("❌ Failed to send message: \(error)")
        }
    }
    
    /// Send system/booking message (for internal flows)
    func sendSystemMessage(content: String, metadata: [String: String]? = nil) async {
        guard let currentUser = authService.currentUser,
              let chat = selectedChat else { return }
        
        let receiverId = chat.participantIds.first { $0 != currentUser.id } ?? chat.participantIds.first ?? currentUser.id
        
        let systemMessage = Message(
            chatId: chat.id,
            senderId: currentUser.id,
            receiverId: receiverId,
            content: content,
            type: .system,
            status: .sent,
            metadata: metadata,
            isRead: false,
            isDelivered: true,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        do {
            let sent = try await chatService.sendMessage(systemMessage)
            messages.append(sent)
        } catch {
            print("⚠️ Failed to send system message: \(error)")
        }
    }
    
    // MARK: - Message State
    
    /// Mark chat as read for current user
    func markChatAsRead(_ chat: Chat) async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            try await chatService.markMessagesAsRead(chatId: chat.id, userId: userId)
            
            // Update local unread count
            if let index = chats.firstIndex(where: { $0.id == chat.id }) {
                var updated = chats[index]
                updated.unreadCount = 0
                chats[index] = updated
            }
            
            updateUnreadCount()
        } catch {
            print("⚠️ Failed to mark messages as read: \(error)")
        }
    }
    
    /// Delete chat
    func deleteChat(_ chat: Chat) async {
        isLoading = true
        error = nil
        
        do {
            try await chatService.deleteChat(chatId: chat.id)
            
            chats.removeAll { $0.id == chat.id }
            if selectedChat?.id == chat.id {
                selectedChat = nil
                selectedChatId = nil
                messages = []
            }
            
            isLoading = false
            successMessage = "Chat deleted"
            
            print("✅ Chat deleted: \(chat.id)")
        } catch {
            isLoading = false
            self.error = "Failed to delete chat"
        }
    }
    
    // MARK: - Typing Indicator
    
    /// Call when current user starts typing
    func userStartedTyping() {
        guard let chat = selectedChat else { return }
        chatService.setTypingState(chatId: chat.id, isTyping: true)
    }
    
    /// Call when current user stops typing
    func userStoppedTyping() {
        guard let chat = selectedChat else { return }
        chatService.setTypingState(chatId: chat.id, isTyping: false)
    }
    
    /// Handle remote typing updates (hook from ChatService)
    func handleTypingUpdate(isTyping: Bool, userName: String?) {
        isOtherUserTyping = isTyping
        typingUserName = isTyping ? userName : nil
    }
    
    // MARK: - Filtering & Search
    
    private func filterChats() {
        // Filtering is handled by computed property `filteredChats`
        // This method is here for future extended logic if needed
    }
    
    /// Computed filtered chats for UI
    var filteredChats: [Chat] {
        var result = chats
        
        // Filter
        switch chatFilter {
        case .all:
            break
        case .unread:
            result = result.filter { $0.unreadCount > 0 }
        case .archived:
            result = result.filter { $0.isArchived }
        case .muted:
            result = result.filter { $0.isMuted }
        case .pinned:
            result = result.filter { $0.isPinned }
        }
        
        // Search
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { chat in
                let otherName = chat.participants?.first(where: { $0.id != authService.currentUser?.id })?.name.lowercased() ?? ""
                let lastPreview = chat.lastMessagePreview.lowercased()
                return otherName.contains(query) || lastPreview.contains(query)
            }
        }
        
        // Sort by last message
        return result.sorted { ($0.lastMessageAt ?? $0.createdAt) > ($1.lastMessageAt ?? $1.createdAt) }
    }
    
    /// Grouped messages for current chat (for sectioned UI)
    var groupedMessages: [(date: String, messages: [Message])] {
        messages.groupedByDate()
    }
    
    /// Update total unread count
    private func updateUnreadCount() {
        totalUnreadCount = chats.reduce(0) { $0 + $1.unreadCount }
    }
    
    // MARK: - Helpers
    
    /// Check if a message is from current user
    func isMessageFromCurrentUser(_ message: Message) -> Bool {
        guard let userId = authService.currentUser?.id else { return false }
        return message.senderId == userId
    }
    
    /// Scroll to bottom indicator control
    func handleScrollPosition(isAtBottom: Bool) {
        isShowingScrollToBottomButton = !isAtBottom && !messages.isEmpty
    }
}

// MARK: - Chat Filter

enum ChatFilter: String, CaseIterable {
    case all = "All"
    case unread = "Unread"
    case archived = "Archived"
    case muted = "Muted"
    case pinned = "Pinned"
    
    var icon: String {
        switch self {
        case .all:
            return "text.bubble"
        case .unread:
            return "envelope.badge"
        case .archived:
            return "archivebox"
        case .muted:
            return "bell.slash"
        case .pinned:
            return "pin"
        }
    }
}

// MARK: - Chat Service Protocol (for reference / mocking)

protocol ChatServiceProtocol {
    func fetchUserChats(userId: String) async throws -> [Chat]
    func fetchMessages(chatId: String) async throws -> [Message]
    func sendMessage(_ message: Message) async throws -> Message
    func markMessagesAsRead(chatId: String, userId: String) async throws
    func startChat(itemId: String, ownerId: String, renterId: String) async throws -> Chat
    func deleteChat(chatId: String) async throws
    func setTypingState(chatId: String, isTyping: Bool)
}

// MARK: - Chat Service Stub Singleton

class ChatService: ChatServiceProtocol {
    static let shared = ChatService()
    private init() {}
    
    func fetchUserChats(userId: String) async throws -> [Chat] {
        // Implement with Supabase / backend
        return MockData.chats(for: userId)
    }
    
    func fetchMessages(chatId: String) async throws -> [Message] {
        // Implement with Supabase / backend
        return MockData.messages(for: chatId)
    }
    
    func sendMessage(_ message: Message) async throws -> Message {
        // Implement with Supabase / backend
        return message
    }
    
    func markMessagesAsRead(chatId: String, userId: String) async throws {
        // Implement with Supabase / backend
    }
    
    func startChat(itemId: String, ownerId: String, renterId: String) async throws -> Chat {
        // Implement with Supabase / backend
        return Chat.mock
    }
    
    func deleteChat(chatId: String) async throws {
        // Implement with Supabase / backend
    }
    
    func setTypingState(chatId: String, isTyping: Bool) {
        // Implement realtime typing state with backend if needed
    }
}

// MARK: - Preview Helper

#if DEBUG
extension ChatViewModel {
    static var preview: ChatViewModel {
        let vm = ChatViewModel()
        vm.chats = MockData.chats
        vm.selectedChat = Chat.mock
        vm.selectedChatId = Chat.mock.id
        vm.messages = MockData.messages(for: Chat.mock.id)
        return vm
    }
}
#endif

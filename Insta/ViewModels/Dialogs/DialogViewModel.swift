import Foundation

@MainActor
class DialogViewModel: ObservableObject {
    
    @Published var messages: [Message] = []
    
    @Published var text = ""
    
    @Published var isLoading = false
    @Published var isSending = false
    
    private let dialogId: String
    
    private var currentPage = 1
    private let limit = 30
    
    private var canLoadMore = true
    
    init(dialogId: String) {
        self.dialogId = dialogId
    }
    
    // MARK: - Load messages
    
    func loadMessages() async {
        
        guard !isLoading,
              canLoadMore else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let newMessages = try await ChatService.shared
                .getMessagesInDialog(
                    dialogId: dialogId,
                    page: currentPage,
                    limit: limit
                )
            
            if newMessages.count < limit {
                canLoadMore = false
            }
            
            messages.insert(
                contentsOf: newMessages.reversed(),
                at: 0
            )
            
            currentPage += 1
            
        } catch {
            print("Messages loading error:", error)
        }
    }
    
    // MARK: - Send
    
    func sendMessage() async {
        
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty else {
            return
        }
        
        isSending = true
        defer { isSending = false }
        
        do {
            let message = try await ChatService.shared
                .sendMessage(
                    dialogId: dialogId,
                    text: text
                )
            
            await MainActor.run {
                messages.append(message)
                self.text = ""
            }
            
        } catch {
            print("Send message error:", error)
        }
    }
    
    // MARK: - Edit
    
    func editMessage(
        messageId: String,
        text: String
    ) async {
        
        do {
            let updated = try await ChatService.shared
                .editMessage(
                    messageId: messageId,
                    text: text
                )
            
            guard let index = messages.firstIndex(
                where: { $0.id == messageId }
            ) else { return }
            
            messages[index] = updated
            
        } catch {
            print("Edit message error:", error)
        }
    }
    
    // MARK: - Delete
    
    func deleteMessage(messageId: String) async {
        
        do {
            _ = try await ChatService.shared
                .deleteMessage(messageId: messageId)
            
            messages.removeAll {
                $0.id == messageId
            }
            
        } catch {
            print("Delete message error:", error)
        }
    }
}

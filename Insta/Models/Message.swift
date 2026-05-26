import Foundation

struct Message: Decodable, Identifiable {
    let id: String
    let dialogId: String
    let senderId: String
    let text: String
    let sentAt: String
}

struct MessageList: Decodable {
    let messages: [Message]
}

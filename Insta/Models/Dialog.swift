import Foundation

struct CreationOfDialogResponse: Decodable {
    let id: String
}

struct Dialog: Decodable {
    let id: String
    let title: String
    let lastMessage: String
    let lastSendMessageAt: String
}

struct DialogList: Decodable {
    let dialogs: [Dialog]
}

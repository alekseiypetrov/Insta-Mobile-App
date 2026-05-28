import Foundation

struct GestureRule: Codable, Identifiable {
    let id: UUID
    var type: GestureType
    var context: GestureContext
    var action: GestureAction
    var priority: Int
    var isEnabled: Bool
}


enum GestureType: String, Codable, CaseIterable {
//    case peaceInverted
    case palm
    case like
    case fist
    case thumbIndex
//    case call
    case ok
    case none
}

enum GestureContext: String, Codable, CaseIterable {
    case feedView
    case userProfileView
    case createPostView
    case profileView
}

enum GestureAction: String, Codable, CaseIterable {
    case logout
    case openDialog
    case likePost
    case publishPost
    case followUser
}

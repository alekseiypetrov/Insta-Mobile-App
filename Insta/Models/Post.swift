import Foundation

struct Post: Decodable, Identifiable {
    let id: String
    let authorId: String
    let authorTag: String
    let content: String
    var likesCount: Int
    let createdAt: String
    var isLiked: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id
        case authorId
        case authorTag
        case content
        case likesCount
        case createdAt
    }
}

struct PostList: Decodable {
    let data: [Post]
}

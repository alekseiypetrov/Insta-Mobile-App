import Foundation

struct User: Decodable {
    let id: String
    let tag: String
    let avatarUrl: String
    var followingCount: Int
    var followersCount: Int
    var following: [String]
    
    mutating func addFollowing(id: String) {
        self.followingCount += 1
        self.following.append(id)
    }
    
    mutating func deleteFollowing(id: String) {
        self.followingCount -= 1
        self.following.removeAll {
            $0 == id
        }
    }
}

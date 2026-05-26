import Foundation

class ProfileService: Service {
    
    static let shared = ProfileService()
    
    private init() {}
    
//    private let baseURLAuth = "http://10.5.3.189:8081/users" 
    private let baseURLAuth = "http://192.168.254.81:8081"
//    private let baseURLPosts = "http://10.5.3.189:8082" 
    private let baseURLPosts = "http://192.168.254.81:8082"
    
    // MARK: - User
    
    func fetchMe() async throws -> User {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURLAuth + "/users/me") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(User.self, from: data)
    }
    
    func follow(targetId: String) async throws {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURLAuth + "/users/\(targetId)/follow") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
    }
    
    func unfollow(targetId: String) async throws {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURLAuth + "/users/\(targetId)/follow") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
    }
}

extension ProfileService {
    
    // MARK: - Posts
    
    func fetchPosts(userId: String) async throws -> [Post] {
        guard KeychainService.shared.getToken() != nil else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURLPosts + "/users/\(userId)/posts") else {
            throw URLError(.badURL)
        }
        let request = URLRequest(url: url)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(PostList.self, from: data).data
    }
    
    func fetchUser(by id: String) async throws -> User {
        let url = URL(string: baseURLAuth + "/users/\(id)")!
        let request = URLRequest(url: url)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(User.self, from: data)
    }
}

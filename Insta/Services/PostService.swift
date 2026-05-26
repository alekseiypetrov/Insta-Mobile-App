import Foundation

class PostService: Service {
    
    static let shared = PostService()
    
    private init() {}
    
//    private let baseURL = "http://10.5.3.189:8082/posts" 
    private let baseURL = "http://192.168.254.81:8082/posts"
    
    func createPost(text: String) async throws {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        let body = ["content": text]
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
    }
}

extension PostService {
    func like(postId: String) async throws {
        try await sendLikeRequest(
            postId: postId,
            method: "POST"
        )
    }
    
    func unlike(postId: String) async throws {
        try await sendLikeRequest(
            postId: postId,
            method: "DELETE"
        )
    }
    
    private func sendLikeRequest(postId: String, method: String) async throws {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/\(postId)/like") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
    }
}

import Foundation

class FeedService: Service {
    
    static let shared = FeedService()
    
    private init() {}

//    private let baseURL = "http://10.5.3.189:8083" //"http://172.20.10.13:8083"
    private let baseURL = "http://192.168.254.81:8083"
    
    func fetchFeed() async throws -> [Post] {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/feed/me") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(PostList.self, from: data).data
    }
}

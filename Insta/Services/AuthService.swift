import Foundation

enum AuthError: Error {
    case invalidURL
    case invalidResponse
    case decodingError
}

class AuthService {
    
    static let shared = AuthService()
    
    private init() {}
    
//    private let baseURL = "http://10.5.3.189:8081/auth" 
    private let baseURL = "http://192.168.254.81:8081/auth"
    
    // MARK: - Login
    func login(username: String, password: String) async throws -> String {
        try await request(
            endpoint: "/login",
            username: username,
            password: password
        )
    }
    
    // MARK: - Register
    func register(username: String, password: String, secretAnswer: String) async throws -> String {
        try await request(
            endpoint: "/register",
            username: username,
            password: password,
            secretAnswer: secretAnswer
        )
    }
    
    // MARK: - Common Request
    private func request(endpoint: String,
                         username: String,
                         password: String,
                         secretAnswer: String? = nil) async throws -> String {
        
        guard let url = URL(string: baseURL + endpoint) else {
            throw AuthError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        var body: [String: String] = [
            "tag": username,
            "password": password
        ]
        if let secretAnswer {
            body["secret_answer"] = secretAnswer
        }
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw AuthError.invalidResponse
        }
        
        do {
            let decoded = try JSONDecoder().decode(AuthResponse.self, from: data)
            
            // 💾 сохраняем токен
            KeychainService.shared.save(token: decoded.token)
            
            return decoded.token
            
        } catch {
            throw AuthError.decodingError
        }
    }
}

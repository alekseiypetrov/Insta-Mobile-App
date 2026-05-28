import Foundation

class ChatService: Service {
    static let shared = ChatService()
    
    private init() {}
    
//    private let baseURL = "http://10.5.3.189:8084"
    private let baseURL = "http://192.168.254.81:8084"
    
    func createDialog(targetId: String) async throws -> CreationOfDialogResponse {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/dialogs") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        let body = ["target_id": targetId]
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(CreationOfDialogResponse.self, from: data)
    }
    
    func getDialogs() async throws -> [Dialog] {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/dialogs") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(DialogList.self, from: data).dialogs
    }
    
    func deleteDialog(dialogId: String) async throws -> Bool {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/dialogs/\(dialogId)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return true
    }
    
    func getMessagesInDialog(dialogId: String, page: Int, limit: Int) async throws -> [Message] {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        var components = URLComponents(string: baseURL + "/dialogs/\(dialogId)/messages")
        components?.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        guard let url = components?.url else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(MessageList.self, from: data).messages
    }
}

extension ChatService {
    func sendMessage(dialogId: String, text: String) async throws -> Message {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/dialogs/\(dialogId)/messages") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        let body = ["text": text]
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(Message.self, from: data)
    }
    
    func editMessage(messageId: String, text: String) async throws -> Message {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/messages/\(messageId)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        let body = ["text": text]
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return try basedDecoder.decode(Message.self, from: data)
    }
    
    func deleteMessage(messageId: String) async throws -> Bool {
        guard let token = KeychainService.shared.getToken() else {
            throw URLError(.userAuthenticationRequired)
        }
        guard let url = URL(string: baseURL + "/messages/\(messageId)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (_, response) = try await URLSession.shared.data(for: request)
        _ = try checkResponse(fromRequest: response)
        return true
    }
}

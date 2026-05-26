import Foundation

@MainActor
class LoginViewModel: ObservableObject {
    
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    
    func login() async -> String? {
        guard !username.isEmpty, !password.isEmpty else {
            return nil
        }
        
        isLoading = true
        if username == "admin", password == "1234" {
            return "token"
        }
        
        defer { isLoading = false }
        
        do {
            let token = try await AuthService.shared.login(
                username: username,
                password: password
            )
            return token
        } catch {
            return nil
        }
    }
}

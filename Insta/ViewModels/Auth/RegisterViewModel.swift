import Foundation

@MainActor
class RegisterViewModel: ObservableObject {
    
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var selectedQuestion: SecurityQuestion = .pet
    @Published var answer: String = ""
    
    @Published var isLoading: Bool = false
    
    func register() async -> Bool {
        
        // Валидация
        guard !username.isEmpty,
              !password.isEmpty,
              !confirmPassword.isEmpty,
              !answer.isEmpty else {
            return false
        }
        
        guard password.count >= 6 else {
            return false
        }
        
        guard password == confirmPassword else {
            return false
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            _ = try await AuthService.shared.register(
                username: username,
                password: password,
                secretAnswer: answer
            )
            return true
        } catch {
            print("Register error:", error)
            return false
        }
    }
}

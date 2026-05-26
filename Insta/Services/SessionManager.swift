import Foundation

@MainActor
class SessionManager: ObservableObject {
    
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    
    init() {
        checkAuth()
    }
    
    func checkAuth() {
        let token = KeychainService.shared.getToken()
        isAuthenticated = token != nil
        if isAuthenticated {
            Task {
                await loadCurrentUser()
            }
        }
    }
    
    func login(token: String) {
        KeychainService.shared.save(token: token)
        isAuthenticated = true
        Task {
            await loadCurrentUser()
        }
    }
    
    func logout() {
        KeychainService.shared.deleteToken()
        currentUser = nil
        isAuthenticated = false
    }
    
    func loadCurrentUser() async {
        do {
            currentUser = try await ProfileService
                .shared
                .fetchMe()
        } catch {
            print(error)
        }
    }
}

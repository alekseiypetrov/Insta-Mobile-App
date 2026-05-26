import Foundation

@MainActor
class UserProfileViewModel: ObservableObject {
    
    @Published var user: User?
    @Published var posts: [Post] = []
    
    @Published var isLoadingUser = false
    @Published var isLoadingPosts = false
    
    func load(userId: String) async {
        
        isLoadingUser = true
        defer { isLoadingUser = false }
        
        do {
            let user = try await ProfileService.shared.fetchUser(by: userId)
            self.user = user
            isLoadingUser = false
            
            // грузим посты отдельно
            Task {
                await loadPosts(userId: userId)
            }
            
        } catch {
            print(error)
        }
    }
    
    func loadPosts(userId: String) async {
        isLoadingPosts = true
        defer { isLoadingPosts = false }
        
        do {
            posts = try await ProfileService.shared.fetchPosts(userId: userId)
        } catch {
            print(error)
        }
    }
}

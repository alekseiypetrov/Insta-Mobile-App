import Foundation

@MainActor
class ProfileViewModel: ObservableObject {
    
    @Published var posts: [Post] = []
    @Published var isLoadingPosts = false
    
    func loadPosts(userId: String) async {
        isLoadingPosts = true
        defer { isLoadingPosts = false }
        
        do {
            posts = try await ProfileService.shared.fetchPosts(userId: userId)
        } catch {
            print("Posts error:", error)
        }
    }
    
    func toggleLike(post: Post) {
        
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        // 🔥 оптимистично меняем UI
        posts[index].isLiked.toggle()
        posts[index].likesCount += posts[index].isLiked ? 1 : -1
        let isNowLiked = posts[index].isLiked
        
        Task {
            do {
                if isNowLiked {
                    try await PostService.shared.like(postId: post.id)
                } else {
                    try await PostService.shared.unlike(postId: post.id)
                }
            } catch {
                // ❌ откатываем если ошибка
                await MainActor.run {
                    posts[index].isLiked.toggle()
                    posts[index].likesCount += posts[index].isLiked ? 1 : -1
                }
            }
        }
    }
}

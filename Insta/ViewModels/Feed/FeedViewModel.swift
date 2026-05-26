import Foundation

@MainActor
class FeedViewModel: ObservableObject {
    
    @Published var posts: [Post] = []
    @Published var isLoading = false
    
    func loadFeed() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            posts = try await FeedService.shared.fetchFeed()
        } catch {
            print("Feed error:", error)
        }
    }
    
    // ❤️ тот же toggleLike
    func toggleLike(post: Post) {
        
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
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
                await MainActor.run {
                    posts[index].isLiked.toggle()
                    posts[index].likesCount += posts[index].isLiked ? 1 : -1
                }
            }
        }
    }
}

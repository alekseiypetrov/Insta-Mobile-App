import SwiftUI

struct PostRow: View {
    
    @EnvironmentObject var session: SessionManager
    let post: Post
    let onLike: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let currentUserId = session.currentUser?.id,
               currentUserId != post.authorId {
                
                NavigationLink {
                    UserProfileView(
                        userId: post.authorId,
                        isFollowing: session.currentUser?
                            .following
                            .contains(post.authorId) ?? false
                    )
                } label: {
                    headerView
                }
                .buttonStyle(.plain)
                
            } else {
                headerView
            }
            
            // Content
            Text(post.content)
            
            // ❤️ Likes
            HStack(spacing: 8) {
                Button(action: onLike) {
                    Image(systemName: post.isLiked ? "heart.fill" : "heart")
                        .foregroundColor(post.isLiked ? .red : .gray)
                }
                
                Text("\(post.likesCount)")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "person.crop.circle.fill")
                .foregroundColor(.gray)
            
            VStack(alignment: .leading) {
                Text(post.authorTag)
                    .font(.subheadline)
                    .bold()
                
                Text(post.createdAt.toLocalDateString())
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

#Preview {
    PostRow(post: Post(id: "1", authorId: "5", authorTag: "tag", content: "Hello, Post", likesCount: 4, createdAt: "Jan 1, 2020", isLiked: true), onLike: {})
}

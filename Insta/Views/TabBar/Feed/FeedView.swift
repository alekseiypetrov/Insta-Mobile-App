import SwiftUI

struct FeedView: View {
    
    @StateObject private var viewModel = FeedViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.posts) { post in
                        PostRow(
                            post: post
                        ) {
                            viewModel.toggleLike(post: post)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Лента")
        }
        .task {
            await viewModel.loadFeed()
        }
    }
}

#Preview {
    FeedView()
}

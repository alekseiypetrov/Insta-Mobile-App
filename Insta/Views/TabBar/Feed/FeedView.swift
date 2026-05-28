import SwiftUI

struct FeedView: View {
    
    @StateObject private var viewModel = FeedViewModel()
    @ObservedObject private var gestureManager = GestureManager.shared
    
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
        .onAppear {
            
            gestureManager.currentContext = .feedView
        }

        .onReceive(
            gestureManager.$action
        ) { action in
            
            guard action == .likePost else {
                return
            }
            
            guard let firstPost = viewModel.posts.first else {
                return
            }
            
            viewModel.toggleLike(post: firstPost)
            
            gestureManager.consumeAction()
        }
    }
}

#Preview {
    FeedView()
}

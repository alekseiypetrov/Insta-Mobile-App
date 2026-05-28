import SwiftUI

struct ProfileView: View {
    
    @EnvironmentObject var session: SessionManager
    @StateObject private var viewModel = ProfileViewModel()
    @ObservedObject private var gestureManager = GestureManager.shared
    @State private var showLogoutConfirm = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // 🔝 Header
                HStack(alignment: .top) {
                    
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 70, height: 70)
                        .foregroundColor(.gray)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        
                        Text(session.currentUser?.tag ?? "...")
                            .font(.headline)
                        
                        HStack(spacing: 12) {
                            Text("Подписчики: \(session.currentUser?.followersCount ?? 0)")
                            Text("Подписки: \(session.currentUser?.followingCount ?? 0)")
                        }
                        .font(.caption)
                        .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    // 🚪 Logout
                    Button {
                        showLogoutConfirm = true
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.title2)
                            .foregroundColor(.red)
                    }
                }
                
                Divider()
                
                if viewModel.isLoadingPosts {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
                
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.posts) { post in
                        PostRow(
                            post: post,
                            onLike: {
                                viewModel.toggleLike(post: post)
                            }
                        )
                    }
                }
            }
            .padding()
        }
        .task {
            guard let userId = session.currentUser?.id else {
                return
            }
            await viewModel.loadPosts(userId: userId)
        }
        
        // ✅ Подтверждение выхода
        .confirmationDialog(
            "Вы уверены, что хотите выйти?",
            isPresented: $showLogoutConfirm,
            titleVisibility: .visible
        ) {
            Button("Выйти", role: .destructive) {
                session.logout()
            }
            
            Button("Отмена", role: .cancel) { }
        }
        .onAppear {
            
            gestureManager.currentContext = .profileView
        }

        .onReceive(
            gestureManager.$action
        ) { action in
            
            guard action == .logout else {
                return
            }
            
            showLogoutConfirm = true
            
            gestureManager.consumeAction()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(SessionManager())
}

import SwiftUI

struct UserProfileView: View {
    
    let userId: String
    
    @EnvironmentObject var session: SessionManager
    @StateObject private var viewModel = UserProfileViewModel()
    @ObservedObject private var gestureManager = GestureManager.shared
    @State private var isFollowing: Bool
    @State private var createdDialogId: String?
    
    init(userId: String, isFollowing: Bool) {
        self.userId = userId
        _isFollowing = State(initialValue: isFollowing)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Header
                HStack(alignment: .top) {
                    
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 70, height: 70)
                        .foregroundColor(.gray)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        
                        Text(viewModel.user?.tag ?? "...")
                            .font(.headline)
                        
                        HStack(spacing: 12) {
                            Text("Подписчики: \(viewModel.user?.followersCount ?? 0)")
                            Text("Подписки: \(viewModel.user?.followingCount ?? 0)")
                            Button {
                                Task {
                                    do {
                                        if isFollowing {
                                            try await ProfileService.shared.unfollow(targetId: userId)
                                            session.currentUser?.deleteFollowing(id: userId)
                                            viewModel.user?.followersCount -= 1
                                        } else {
                                            try await ProfileService.shared.follow(targetId: userId)
                                            session.currentUser?.addFollowing(id: userId)
                                            viewModel.user?.followersCount += 1
                                        }
                                        isFollowing.toggle()
                                    } catch {
                                        print(error)
                                    }
                                }
                            } label: {
                                Text(isFollowing ? "Отписаться" : "Подписаться")
                            }
                            .padding(4)
                            .background(.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        .font(.caption)
                        .foregroundColor(.gray)
                        
                        Button {
                            Task {
                                do {
                                    let response = try await ChatService.shared
                                        .createDialog(targetId: userId)
                                    createdDialogId = response.id
                                    
                                } catch {
                                    print(error)
                                }
                            }
                        } label: {
                            Text("Написать сообщение")
                        }
                        .padding(4)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .navigationDestination(
                            isPresented: Binding(
                                get: {
                                    createdDialogId != nil
                                },
                                set: { value in
                                    if !value {
                                        createdDialogId = nil
                                    }
                                }
                            )
                        ) {
                            
                            if let dialogId = createdDialogId {
                                DialogView(
                                    dialogId: dialogId,
                                    title: viewModel.user?.tag ?? ""
                                )
                            }
                        }
                    }
                    
                    Spacer()
                }
                
                Divider()
                
                if viewModel.isLoadingPosts {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
                
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.posts) { post in
                        PostRow(
                            post: post
                        ) { }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(viewModel.user?.tag ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(userId: userId)
        }
        .onAppear {
            
            gestureManager.currentContext = .userProfileView
        }
        .onReceive(
            gestureManager.$action
        ) { action in
            
            switch action {
                
            case .followUser:
                
                Task {
                    do {
                        
                        if isFollowing {
                            
                            try await ProfileService.shared
                                .unfollow(targetId: userId)
                            
                            session.currentUser?
                                .deleteFollowing(id: userId)
                            
                            viewModel.user?
                                .followersCount -= 1
                            
                        } else {
                            
                            try await ProfileService.shared
                                .follow(targetId: userId)
                            
                            session.currentUser?
                                .addFollowing(id: userId)
                            
                            viewModel.user?
                                .followersCount += 1
                        }
                        
                        isFollowing.toggle()
                        
                    } catch {
                        print(error)
                    }
                }
                
            case .openDialog:
                
                Task {
                    do {
                        
                        let response = try await ChatService
                            .shared
                            .createDialog(targetId: userId)
                        
                        createdDialogId = response.id
                        
                    } catch {
                        print(error)
                    }
                }
                
            default:
                break
            }
            
            gestureManager.consumeAction()
        }
    }
}

#Preview {
    UserProfileView(userId: "4", isFollowing: false)
}

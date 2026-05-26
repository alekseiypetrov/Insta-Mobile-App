import SwiftUI

struct MainTabBarView: View {
    
    var body: some View {
        TabView {
            
            FeedView()
                .tabItem {
                    Image(systemName: "house")
                }
            
            CreatePostView()
                .tabItem {
                    Image(systemName: "plus")
                }
            
            DialogsView()
                .tabItem {
                    Image(systemName: "message")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                }
        }
    }
}

#Preview {
    MainTabBarView()
}

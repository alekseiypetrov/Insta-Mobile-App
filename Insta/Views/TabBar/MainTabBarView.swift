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
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape")
                }
        }
        .onAppear {
            let _ = GestureRecognitionService.shared
            GestureRecognitionService
                .shared
                .startSession()
        }
        .onDisappear {

            GestureRecognitionService
                .shared
                .stopSession()
        }
    }
}

#Preview {
    MainTabBarView()
}

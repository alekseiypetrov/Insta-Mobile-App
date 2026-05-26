import SwiftUI

struct RootView: View {
    
    @StateObject private var session = SessionManager()
    
    var body: some View {
        Group {
            if session.isAuthenticated {
                MainTabBarView()
            } else {
                LoginView()
            }
        }
        .environmentObject(session)
    }
}

#Preview {
    RootView()
}

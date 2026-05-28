import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    GestureRulesView()
                } label: {
                    Label(
                        "Настроить жесты",
                        systemImage: "hand.raised"
                    )
                }
                NavigationLink {
                    GestureDebugView()
                } label: {
                    Label(
                        "Проверить распознавание жестов",
                        systemImage: "hammer"
                    )
                }
            }
            .navigationTitle("Настройки")
        }
    }
}

#Preview {
    SettingsView()
}

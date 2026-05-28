import SwiftUI

struct GestureRulesView: View {
    
    @State private var rules: [GestureRule] = []
    
    var body: some View {
        List {
            ForEach(rules) { rule in
                NavigationLink {
                    GestureRuleEditView(rule: rule) { updatedRule in
                        GestureSettingsService
                            .shared
                            .updateRule(updatedRule)
                        
                        loadRules()
                    }
                } label: {
                    VStack(alignment: .leading) {
                        Text(rule.type.rawValue)
                            .font(.headline)
                        Text(rule.action.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .navigationTitle("Жесты")
        .onAppear {
            loadRules()
        }
    }
    
    private func loadRules() {
        GestureSettingsService.shared.loadRules()
        rules = GestureSettingsService.shared.rules
    }
}

#Preview {
    GestureRulesView()
}

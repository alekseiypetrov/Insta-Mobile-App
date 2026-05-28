import SwiftUI

struct GestureRuleEditView: View {
    
    @State var rule: GestureRule
    let onSave: (GestureRule) -> Void
    
    var body: some View {
        Form {
            Picker(
                "Действие",
                selection: $rule.action
            ) {
                ForEach(
                    GestureAction.allCases,
                    id: \.self
                ) {
                    Text($0.rawValue)
                }
            }
            Stepper(
                "Приоритет: \(rule.priority)",
                value: Binding(
                    get: {
                        rule.priority
                    },
                    set: {
                        rule = GestureRule(
                            id: rule.id,
                            type: rule.type,
                            context: rule.context,
                            action: rule.action,
                            priority: $0,
                            isEnabled: rule.isEnabled
                        )
                    }
                ),
                in: 1...10
            )
            Toggle(
                "Включено",
                isOn: Binding(
                    get: {
                        rule.isEnabled
                    },
                    set: {
                        rule = GestureRule(
                            id: rule.id,
                            type: rule.type,
                            context: rule.context,
                            action: rule.action,
                            priority: rule.priority,
                            isEnabled: $0
                        )
                    }
                )
            )
        }
        .navigationTitle(rule.type.rawValue)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Сохранить") {
                    onSave(rule)
                }
            }
        }
    }
}

#Preview {
    GestureRuleEditView(
        rule: GestureRule(
            id: UUID.init(),
            type: .like,
            context: .profileView,
            action: .followUser,
            priority: 1,
            isEnabled: true),
        onSave: {_ in }
    )
}

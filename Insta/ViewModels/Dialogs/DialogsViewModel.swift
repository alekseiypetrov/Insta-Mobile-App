import Foundation

@MainActor
class DialogsViewModel: ObservableObject {
    
    @Published var dialogs: [Dialog] = []
    @Published var isLoading = false
    
    func loadDialogs() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            dialogs = try await ChatService.shared.getDialogs()
        } catch {
            print("Dialogs loading error:", error)
        }
    }
    
    func deleteDialog(dialog: Dialog) async {
        do {
            _ = try await ChatService.shared.deleteDialog(
                dialogId: dialog.id
            )
            
            dialogs.removeAll { $0.id == dialog.id }
            
        } catch {
            print("Delete dialog error:", error)
        }
    }
}

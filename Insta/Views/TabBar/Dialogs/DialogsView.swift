import SwiftUI

struct DialogsView: View {
    
    @StateObject private var viewModel = DialogsViewModel()
    
    @State private var selectedDialog: Dialog?
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.isLoading {
                case true:
                    ProgressView()
                case _ where viewModel.dialogs.isEmpty:
                    Text("Нет диалогов")
                        .foregroundColor(.gray)
                default:
                    List(viewModel.dialogs, id: \.id) { dialog in
                        NavigationLink {
                            DialogView(dialogId: dialog.id, title: dialog.title)
                        } label: {
                            DialogRow(dialog: dialog)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                selectedDialog = dialog
                                showDeleteAlert = true
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Диалоги")
            .alert(
                "Удалить диалог?",
                isPresented: $showDeleteAlert
            ) {
                Button("Удалить", role: .destructive) {
                    guard let dialog = selectedDialog else { return }
                    Task {
                        await viewModel.deleteDialog(dialog: dialog)
                    }
                }
                Button("Отмена", role: .cancel) {}
            } message: {
                Text("Это действие нельзя отменить")
            }
        }
        .onAppear {
            Task {
                await viewModel.loadDialogs()
            }
        }
    }
}

#Preview {
    DialogsView()
}

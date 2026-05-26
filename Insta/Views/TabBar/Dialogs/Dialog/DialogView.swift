import SwiftUI

struct DialogView: View {
    
    let dialogId: String
    let title: String
    
    @EnvironmentObject var session: SessionManager
    @StateObject private var viewModel: DialogViewModel
    
    @State private var editingMessage: Message?
    @State private var editText = ""
    
    init(dialogId: String, title: String) {
        self.dialogId = dialogId
        self.title = title
        
        _viewModel = StateObject(
            wrappedValue: DialogViewModel(
                dialogId: dialogId
            )
        )
    }
    
    var body: some View {
        VStack(spacing: 0) {
            
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        
                        ForEach(viewModel.messages) { message in
                            
                            MessageRow(
                                message: message,
                                currentUserId: session.currentUser?.id ?? "9"
                            )
                            .id(message.id)
                            
                            // Pagination trigger
                            .onAppear {
                                if message.id == viewModel.messages.first?.id {
                                    Task {
                                        await viewModel.loadMessages()
                                    }
                                }
                            }
                            .swipeActions {
                                if message.senderId == session.currentUser?.id {
                                    
                                    Button(role: .destructive) {
                                        Task {
                                            await viewModel.deleteMessage(
                                                messageId: message.id
                                            )
                                        }
                                    } label: {
                                        Label("Удалить", systemImage: "trash")
                                    }
                                    
                                    Button {
                                        editingMessage = message
                                        editText = message.text
                                    } label: {
                                        Label("Изменить", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.last?.id) {
                    
                    guard let lastId = viewModel.messages.last?.id
                    else { return }
                    
                    withAnimation {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
            
            Divider()
            
            // Input
            HStack {
                
                TextField(
                    "Сообщение...",
                    text: $viewModel.text
                )
                .textFieldStyle(.roundedBorder)
                
                Button {
                    Task {
                        await viewModel.sendMessage()
                    }
                } label: {
                    Image(systemName: "paperplane.fill")
                }
                .disabled(
                    viewModel.text
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .isEmpty
                )
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadMessages()
        }
        // Edit alert
        .alert(
            "Редактировать сообщение",
            isPresented: Binding(
                get: {
                    editingMessage != nil
                },
                set: { value in
                    if !value {
                        editingMessage = nil
                    }
                }
            )
        ) {
            TextField(
                "Текст сообщения",
                text: $editText
            )
            Button("Сохранить") {
                
                guard let message = editingMessage
                else { return }
                
                Task {
                    await viewModel.editMessage(
                        messageId: message.id,
                        text: editText
                    )
                }
            }
            Button(
                "Отмена",
                role: .cancel
            ) {}
        }
    }
}

#Preview {
    let session = SessionManager()
    
    session.currentUser = User(
        id: "9",
        tag: "preview_user",
        avatarUrl: "",
        followingCount: 0, 
        followersCount: 0,
        following: []
    )
    
    return NavigationStack {
        DialogView(
            dialogId: "1",
            title: "title"
        )
    }
    .environmentObject(session)
}

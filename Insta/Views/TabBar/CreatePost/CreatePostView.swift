import SwiftUI

struct CreatePostView: View {
    
    @StateObject private var viewModel = CreatePostViewModel()
    @ObservedObject private var gestureManager = GestureManager.shared
    @State private var showAlert = false
    @FocusState private var isTextEditorFocused: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            
            // 📝 Text input
            TextEditor(text: $viewModel.text)
                .focused($isTextEditorFocused)
                .frame(height: 200)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
                .disabled(viewModel.isLoading)
                .onChange(of: viewModel.text) { newValue in
                    if newValue.count > viewModel.maxLength {
                        viewModel.text = String(newValue.prefix(viewModel.maxLength))
                    }
                }
            
            // 🔢 Counter
            Text("\(viewModel.characterCount)/\(viewModel.maxLength)")
                .frame(maxWidth: .infinity, alignment: .trailing)
                .foregroundColor(.gray)
            
            // 🚀 Button
            Button {
                isTextEditorFocused = false
                
                Task {
                    let success = await viewModel.createPost()
                    if !success {
                        showAlert = true
                    }
                }
            } label: {
                ZStack {
                    Text("Опубликовать")
                        .opacity(viewModel.isLoading ? 0 : 1)
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isValid ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(!viewModel.isValid || viewModel.isLoading)
            
            Spacer()
        }
        .padding()
        
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Готово") {
                    isTextEditorFocused = false
                }
            }
        }
        
        .alert("Ошибка публикации", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
        .onAppear {
            
            gestureManager.currentContext = .createPostView
        }

        .onReceive(
            gestureManager.$action
        ) { action in
            
            guard action == .publishPost else {
                return
            }
            
            guard viewModel.isValid else {
                return
            }
            
            Task {
                let success = await viewModel.createPost()
                
                if !success {
                    showAlert = true
                }
            }
            
            gestureManager.action = nil
        }
        .onTapGesture {
            isTextEditorFocused = false
        }
    }
}

#Preview {
    CreatePostView()
}

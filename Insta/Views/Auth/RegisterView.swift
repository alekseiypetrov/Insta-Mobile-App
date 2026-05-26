import SwiftUI

struct RegisterView: View {
    
    @StateObject private var viewModel = RegisterViewModel()
    @EnvironmentObject var session: SessionManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var showAlert = false
    @State private var navigateToMain = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // 👤 Avatar
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.gray)
                        .padding(.top, 40)
                    
                    // Username
                    TextField("Введите тег", text: $viewModel.username)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .disabled(viewModel.isLoading)
                    
                    // Password
                    SecureField("Введите пароль", text: $viewModel.password)
                        .textFieldStyle(.roundedBorder)
                        .disabled(viewModel.isLoading)
                    
                    // Confirm Password
                    SecureField("Подтвердите пароль", text: $viewModel.confirmPassword)
                        .textFieldStyle(.roundedBorder)
                        .disabled(viewModel.isLoading)
                    
                    // Question Picker
                    Picker("Выберите вопрос", selection: $viewModel.selectedQuestion) {
                        ForEach(SecurityQuestion.allCases) { question in
                            Text(question.rawValue).tag(question)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(viewModel.isLoading)
                    
                    // Answer
                    TextField("Ответ", text: $viewModel.answer)
                        .textFieldStyle(.roundedBorder)
                        .disabled(viewModel.isLoading)
                    
                    // Register Button
                    Button {
                        Task {
                            let success = await viewModel.register()
                            
                            if success {
                                if let token = KeychainService.shared.getToken() {
                                    session.login(token: token)
                                }
                            } else {
                                dismiss()
                            }
                        }
                    } label: {
                        ZStack {
                            Text("Зарегистрироваться")
                                .opacity(viewModel.isLoading ? 0 : 1)
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.isLoading ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.isLoading)
                    
                    Spacer(minLength: 40)
                }
                .padding()
            }
            .navigationTitle("Регистрация")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    RegisterView()
}

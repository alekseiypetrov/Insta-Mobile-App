import SwiftUI

struct LoginView: View {
    
    @EnvironmentObject var session: SessionManager
    @StateObject private var viewModel = LoginViewModel()
    @State private var showAlert = false
    @State private var navigateToRegister = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                
                Spacer()
                
                Text("Insta")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                TextField("Введите тег", text: $viewModel.username)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .disabled(viewModel.isLoading)
                
                SecureField("Введите пароль", text: $viewModel.password)
                    .textFieldStyle(.roundedBorder)
                    .disabled(viewModel.isLoading)
                
                Button(action: {
                    Task {
                        if let token = await viewModel.login() {
                            session.login(token: token)
                        } else {
                            showAlert = true
                        }
                    }
                }) {
                    ZStack {
                        Text("Войти")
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
                
                Button(action: {
                    navigateToRegister = true
                }) {
                    Text("Регистрация")
                        .foregroundColor(.blue)
                }
                .disabled(viewModel.isLoading)
                
                Spacer()
            }
            .padding()
            .alert("Ошибка", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            }
            .navigationDestination(isPresented: $navigateToRegister) {
                RegisterView()
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(SessionManager())
}

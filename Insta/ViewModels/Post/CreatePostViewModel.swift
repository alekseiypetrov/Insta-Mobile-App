import Foundation

@MainActor
class CreatePostViewModel: ObservableObject {
    
    @Published var text: String = ""
    @Published var isLoading: Bool = false
    
    let maxLength = 500
    
    var characterCount: Int {
        text.count
    }
    
    var isValid: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && text.count <= maxLength
    }
    
    func createPost() async -> Bool {
        guard isValid else { return false }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await PostService.shared.createPost(text: text)
            text = "" // очистка после успеха
            return true
        } catch {
            print("Post error:", error)
            return false
        }
    }
}

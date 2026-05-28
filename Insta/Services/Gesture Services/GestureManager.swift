import Foundation
import Combine

final class GestureManager: ObservableObject {
    
    static let shared = GestureManager()
    
    @Published var action: GestureAction?
    var currentContext: GestureContext?
    
    private var rules: [GestureRule] = []
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        loadRules()
        observeGestures()
    }
    
    func consumeAction() {
        DispatchQueue.main.async {
            self.action = nil
        }
    }
    
    // MARK: - Load Rules
    
    private func loadRules() {
        
        guard let url = Bundle.main.url(
            forResource: "gesture_setup",
            withExtension: "json"
        ) else {
            print("gesture_setup.json not found")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            
            rules = try JSONDecoder()
                .decode([GestureRule].self, from: data)
            
            print("Loaded \(rules.count) gesture rules")
            
        } catch {
            print("Failed to load rules:", error)
        }
    }
    
    // MARK: - Observe Gestures
    
    private func observeGestures() {
        
        GestureRecognitionService.shared
            .$detectedGesture
            .sink { [weak self] gesture in
                
                guard let self else {
                    return
                }
                
                guard gesture != .none else {
                    return
                }
                
                guard let currentContext else {
                    return
                }
                
                let availableRules = rules
                    .filter {
                        $0.isEnabled
                    }
                    .filter {
                        $0.context == currentContext
                    }
                    .filter {
                        $0.type == gesture
                    }
                    .sorted {
                        $0.priority < $1.priority
                    }
                
                guard let selectedRule = availableRules.first else {
                    return
                }
                
                DispatchQueue.main.async {
                    self.action = selectedRule.action
                }
            }
            .store(in: &cancellables)
    }
}

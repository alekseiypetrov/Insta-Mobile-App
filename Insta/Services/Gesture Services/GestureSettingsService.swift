import Foundation

enum SettingsError: Error {
    case emptyDocument
}

final class GestureSettingsService {
    
    private init() { }
    
    static let shared = GestureSettingsService()
    
    @Published private(set) var rules: [GestureRule] = []
    private let fileName = "gesture_setup.json"
    
    // MARK: - Public methods
    
    func loadRules() {
        do {
            let url = try getFileURL()
            let data = try Data(contentsOf: url)
            let decodedRules = try JSONDecoder().decode([GestureRule].self, from: data)
            self.rules = decodedRules
        } catch {
            print("Failed to load gesture rules:", error)
        }
    }
    
    func saveRules(_ rules: [GestureRule]) {
        do {
            let url = try getFileURL()
            let data = try JSONEncoder().encode(rules)
            try data.write(to: url)
            self.rules = rules
        } catch {
            print("Failed to save gesture rules:", error)
        }
    }
    
    func updateRule(_ updatedRule: GestureRule) {
        var currentRules = rules
        guard let index = currentRules.firstIndex(where: { $0.id == updatedRule.id })
        else { return }
        
        currentRules[index] = updatedRule
        saveRules(currentRules)
    }
    
    // MARK: - Private methods
    
    private func getFileURL() throws -> URL {
        guard let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first
        else { throw SettingsError.emptyDocument }
        
        let fileURL = documents.appendingPathComponent(fileName)
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            try copyInitialFile(to: fileURL)
        }
        
        return fileURL
    }
    
    private func copyInitialFile(to destinationURL: URL) throws {
        guard let bundleURL = Bundle.main.url(
            forResource: "gesture_setup",
            withExtension: "json"
        ) else {
            throw NSError(
                domain: "GestureSettings",
                code: 404
            )
        }
        
        try FileManager.default.copyItem(
            at: bundleURL,
            to: destinationURL
        )
    }
}

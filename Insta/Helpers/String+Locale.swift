import Foundation

extension String {
    
    func toLocalDateString() -> String {
        
        let inputFormatter = ISO8601DateFormatter()
        
        guard let date = inputFormatter.date(from: self) else {
            return self
        }
        
        let outputFormatter = DateFormatter()
        
        outputFormatter.locale = Locale.current
        outputFormatter.timeZone = TimeZone.current
        
        outputFormatter.dateStyle = .medium
        outputFormatter.timeStyle = .short
        
        return outputFormatter.string(from: date)
    }
}

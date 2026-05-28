import Foundation

enum SecurityQuestion: String, CaseIterable, Identifiable {
    case pet = "Имя вашего питомца?"
    case city = "В каком городе вы родились?"
    case school = "Название вашей первой школы?"
    
    var id: String { rawValue }
}

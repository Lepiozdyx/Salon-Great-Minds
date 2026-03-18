import SwiftData
import Foundation

@Model
class UserChallendge {
    var id = UUID()
    
    var currentDate: Date
    var streak: Int

    var currentChallendge: ChallendgeModel?
    var completedChallendges: [ChallendgeModel] = []
    
    init(id: UUID = UUID(), currentDate: Date, streak: Int, currentChallendge: ChallendgeModel? = nil, completedChallendges: [ChallendgeModel]) {
        self.id = id
        self.currentDate = currentDate
        self.streak = streak
        self.currentChallendge = currentChallendge
        self.completedChallendges = completedChallendges
    }
}

@Model
class ChallendgeModel {
    var id = UUID()
    
    var chellandge: Challenge
    var percentComplection: Int
    var date: Date
    
    init(id: UUID = UUID(), chellandge: Challenge, percentComplection: Int, date: Date) {
        self.id = id
        self.chellandge = chellandge
        self.percentComplection = percentComplection
        self.date = date
    }
}

@Model
class ReflectionModel {
    var id = UUID()
    
    var quote: Quote
    var date: Date
    var text: String
    
    init(id: UUID = UUID(), quote: Quote, date: Date, text: String) {
        self.id = id
        self.quote = quote
        self.date = date
        self.text = text
    }
}

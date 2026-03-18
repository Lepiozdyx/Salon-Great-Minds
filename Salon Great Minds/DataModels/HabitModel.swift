import SwiftData
import Foundation

@Model
class UserHabitModel {
    var id = UUID()
    
    var currentDate: Date
    var selectedHabits: [HabitType] = []
    var arvhieve: [Date: [HabitType: Bool]]
    
    init(id: UUID = UUID(), currentDate: Date, selectedHabits: [HabitType], arvhieve: [Date : [HabitType : Bool]]) {
        self.id = id
        self.currentDate = currentDate
        self.selectedHabits = selectedHabits
        self.arvhieve = arvhieve
    }
}

enum HabitType: String, CaseIterable, Codable {
    case read20min
    case writeThought
    case askExpert
    case meditate10min
    case learn5Words
    case noNewsMorning
    case planTomorrow
    case readArticle
    case activeListening
    case trackReading
    case hourlyBreak
    case walkNoPhone
    case handwritingPage
    case podcastOnRoad
    case analyzeMistakes
    case thank3People
    case studyMap
    case logicPuzzle
    case learnPoem
    case sleepBefore11
    
    var title: String {
        switch self {
        case .read20min: return "Read for 20 minutes"
        case .writeThought: return "Write today's thought"
        case .askExpert: return "Ask an expert a question"
        case .meditate10min: return "Meditate for 10 minutes"
        case .learn5Words: return "Learn 5 foreign words"
        case .noNewsMorning: return "No news in the morning"
        case .planTomorrow: return "Plan tomorrow in the evening"
        case .readArticle: return "Read an article instead of a post"
        case .activeListening: return "Practice active listening"
        case .trackReading: return "Keep a reading list"
        case .hourlyBreak: return "Take a break every hour"
        case .walkNoPhone: return "Go for a walk without a phone"
        case .handwritingPage: return "Handwrite 1 page"
        case .podcastOnRoad: return "Listen to a podcast on the road"
        case .analyzeMistakes: return "Analyze mistakes of the day"
        case .thank3People: return "Thank 3 people"
        case .studyMap: return "Study the world map"
        case .logicPuzzle: return "Solve a logic puzzle"
        case .learnPoem: return "Memorize a poem or a passage"
        case .sleepBefore11: return "Go to bed before 11:00 PM"
        }
    }
    
    var category: String {
        switch self {
        case .read20min, .readArticle, .trackReading: return "Reading"
        case .writeThought, .handwritingPage: return "Writing"
        case .askExpert, .activeListening: return "Communication"
        case .meditate10min, .walkNoPhone: return "Focus"
        case .learn5Words: return "Languages"
        case .noNewsMorning: return "Information Hygiene"
        case .planTomorrow: return "Planning"
        case .hourlyBreak: return "Productivity"
        case .podcastOnRoad: return "Learning"
        case .analyzeMistakes: return "Reflection"
        case .thank3People: return "Social"
        case .studyMap: return "Geography"
        case .logicPuzzle: return "Brain"
        case .learnPoem: return "Memory"
        case .sleepBefore11: return "Routine"
        }
    }
    
    var frequency: String {
        switch self {
        case .read20min, .writeThought, .meditate10min, .learn5Words, .noNewsMorning, .planTomorrow, .readArticle,
             .walkNoPhone, .handwritingPage, .analyzeMistakes, .thank3People, .sleepBefore11:
            return "Daily"
        case .askExpert, .studyMap, .learnPoem:
            return "Once a week"
        case .activeListening:
            return "During conversations"
        case .trackReading, .podcastOnRoad:
            return "As needed"
        case .hourlyBreak:
            return "During work"
        case .logicPuzzle:
            return "Once a day"
        }
    }
}

import Foundation

enum Challenge: String, CaseIterable, Codable {
    case philosophyReading
    case tedLecture
    case essayWriting
    case calmDebate
    case rareWord
    case philosopherBio
    case digitalDetox
    case onlineMuseum
    case studyTerm
    case letterToSelf
    case documentary
    case learnPoem
    case explainChild

    var title: String {
        switch self {
        case .philosophyReading: return "50 Pages of Philosophy"
        case .tedLecture: return "TED Lecture"
        case .essayWriting: return "Write a 1-Page Essay"
        case .calmDebate: return "Debate Without Emotions"
        case .rareWord: return "New Word"
        case .philosopherBio: return "Thinker’s Biography"
        case .digitalDetox: return "Digital Detox"
        case .onlineMuseum: return "Online Museum"
        case .studyTerm: return "Study a Term"
        case .letterToSelf: return "Write a Letter to Yourself"
        case .documentary: return "Documentary Film"
        case .learnPoem: return "Learn a Poem"
        case .explainChild: return "Explain to a Child"
        }
    }
    
    var description: String {
        switch self {
        case .philosophyReading:
            return "Read any philosophical work."
        case .tedLecture:
            return "Watch a talk on a complex topic."
        case .essayWriting:
            return "Write an extended thought on the topic of the day."
        case .calmDebate:
            return "Have a discussion without raising your voice."
        case .rareWord:
            return "Learn the meaning and context of a rare word."
        case .philosopherBio:
            return "Read a chapter from a great person’s life."
        case .digitalDetox:
            return "Spend 2 hours without social media or news."
        case .onlineMuseum:
            return "Take a virtual museum tour."
        case .studyTerm:
            return "Understand a complex scientific term."
        case .letterToSelf:
            return "Send a message to your future self through an online service."
        case .documentary:
            return "Watch a film about nature or society."
        case .learnPoem:
            return "Memorize a classic poem."
        case .explainChild:
            return "Try to simply explain a complex theory."
        }
    }
    
    var category: String {
        switch self {
        case .philosophyReading:
            return "Reading"
        case .tedLecture:
            return "Learning"
        case .essayWriting:
            return "Writing"
        case .calmDebate:
            return "Communication"
        case .rareWord:
            return "Vocabulary"
        case .philosopherBio:
            return "History"
        case .digitalDetox:
            return "Focus"
        case .onlineMuseum:
            return "Art"
        case .studyTerm:
            return "Science"
        case .letterToSelf:
            return "Reflection"
        case .documentary:
            return "Film"
        case .learnPoem:
            return "Memory"
        case .explainChild:
            return "Understanding"
        }
    }
}

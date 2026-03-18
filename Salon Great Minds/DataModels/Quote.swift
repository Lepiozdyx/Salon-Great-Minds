import Foundation

enum Quote: String, CaseIterable, Codable {
    case descartes, socrates, emerson, aristotle, goethe, camus, spinoza, bacon, shakespeare, protagoras, heraclitus, kant, sartre, dostoevsky, franklin

    var fullAuthorName: String {
        switch self {
        case .descartes:    return "René Descartes"
        case .socrates:     return "Socrates"
        case .emerson:      return "Ralph Waldo Emerson"
        case .aristotle:    return "Aristotle"
        case .goethe:       return "Johann Wolfgang von Goethe"
        case .camus:        return "Albert Camus"
        case .spinoza:      return "Baruch Spinoza"
        case .bacon:        return "Francis Bacon"
        case .shakespeare:  return "William Shakespeare"
        case .protagoras:   return "Protagoras"
        case .heraclitus:   return "Heraclitus"
        case .kant:         return "Immanuel Kant"
        case .sartre:       return "Jean-Paul Sartre"
        case .dostoevsky:   return "Fyodor Dostoevsky"
        case .franklin:     return "Benjamin Franklin"
        }
    }

    var shortQuote: String {
        switch self {
        case .descartes:    return "I think, therefore I am."
        case .socrates:     return "Know thyself."
        case .emerson:      return "Happiness depends upon ourselves."
        case .aristotle:    return "Happiness depends upon ourselves."
        case .goethe:       return "He who does not move forward, retreats."
        case .camus:        return "Life is worth living."
        case .spinoza:      return "Freedom is understood necessity."
        case .bacon:        return "Knowledge is power."
        case .shakespeare:  return "To be or not to be."
        case .protagoras:   return "Man is the measure of all things."
        case .heraclitus:   return "Everything flows, everything changes."
        case .kant:         return "Have the courage to use your own understanding."
        case .sartre:       return "Hell is other people."
        case .dostoevsky:   return "One must love life more than the meaning of life."
        case .franklin:     return "Time is money."
        }
    }

    var fullQuote: String {
        switch self {
        case .descartes:
            return "\"I think, therefore I am.\""
        case .socrates:
            return "\"Know thyself.\""
        case .emerson:
            return "\"Happiness depends upon ourselves.\""
        case .aristotle:
            return "\"Happiness depends upon ourselves.\""
        case .goethe:
            return "\"He who does not move forward, retreats.\""
        case .camus:
            return "\"Life is worth living.\""
        case .spinoza:
            return "\"Freedom is understood necessity.\""
        case .bacon:
            return "\"Knowledge is power.\""
        case .shakespeare:
            return "\"To be or not to be.\""
        case .protagoras:
            return "\"Man is the measure of all things.\""
        case .heraclitus:
            return "\"Everything flows, everything changes.\""
        case .kant:
            return "\"Have the courage to use your own understanding.\""
        case .sartre:
            return "\"Hell is other people.\""
        case .dostoevsky:
            return "\"One must love life more than the meaning of life.\""
        case .franklin:
            return "\"Time is money.\""
        }
    }
    
    var reflection: String {
        switch self {
        case .descartes:
            return "What did you realize about yourself today?"
        case .socrates:
            return "Which of your qualities needs attention?"
        case .emerson, .aristotle:
            return "What made you happy today?"
        case .goethe:
            return "What step did you take towards your goal today?"
        case .camus:
            return "What did you wake up for today?"
        case .spinoza:
            return "Where did you choose discipline over laziness today?"
        case .bacon:
            return "What new knowledge did you put into practice today?"
        case .shakespeare:
            return "What important choice did you make today?"
        case .protagoras:
            return "How did your opinion affect a situation today?"
        case .heraclitus:
            return "What left your life for good today, and what arrived?"
        case .kant:
            return "Where did you show independence today?"
        case .sartre:
            return "How did you interact with others today?"
        case .dostoevsky:
            return "What did you feel today beyond your thoughts?"
        case .franklin:
            return "What did you spend your most valuable resource on?"
        }
    }
}

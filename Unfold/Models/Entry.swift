import Foundation
import SwiftData

@Model
final class Entry {
    var date: String
    var questionId: Int
    var answer: String
    var savedAt: Date

    init(date: String, questionId: Int, answer: String, savedAt: Date = Date()) {
        self.date = date
        self.questionId = questionId
        self.answer = answer
        self.savedAt = savedAt
    }
}

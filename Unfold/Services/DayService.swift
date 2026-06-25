import Foundation

struct DayService {
    private static let firstLaunchKey = "firstLaunchDate"
    private static let calendar = Calendar.current

    static func currentDay(questionCount: Int = QuestionBank.all.count) -> Int {
        let first = firstLaunchDate()
        let today = calendar.startOfDay(for: Date())
        let elapsed = calendar.dateComponents([.day], from: first, to: today).day ?? 0
        return (elapsed % questionCount) + 1
    }

    static func firstLaunchDate() -> Date {
        if let stored = UserDefaults.standard.object(forKey: firstLaunchKey) as? Date {
            return calendar.startOfDay(for: stored)
        }
        let today = calendar.startOfDay(for: Date())
        UserDefaults.standard.set(today, forKey: firstLaunchKey)
        return today
    }

    static func todayString() -> String {
        dateString(for: Date())
    }

    static func dateString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func date(from string: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: string)
    }

    static func thirtyDaysAgoString() -> String {
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return dateString(for: thirtyDaysAgo)
    }
}

import Foundation

struct StreakService {
    static func consecutiveDays(entries: [Entry]) -> Int {
        let calendar = Calendar.current
        let dateStrings = Set(entries.map { $0.date })

        var count = 0
        var checkDate = calendar.startOfDay(for: Date())

        while true {
            let key = DayService.dateString(for: checkDate)
            if dateStrings.contains(key) {
                count += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        return count
    }
}

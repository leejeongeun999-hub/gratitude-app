import XCTest
@testable import Unfold

final class StreakServiceTests: XCTestCase {
    func testEmptyEntriesReturnsZero() {
        let streak = StreakService.consecutiveDays(entries: [])
        XCTAssertEqual(streak, 0)
    }

    func testTodayOnlyReturnsOne() {
        let today = DayService.todayString()
        let entry = Entry(date: today, questionId: 1, answer: "test")
        let streak = StreakService.consecutiveDays(entries: [entry])
        XCTAssertEqual(streak, 1)
    }

    func testMissingTodayReturnsZero() {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!
        let key = DayService.dateString(for: yesterday)
        let entry = Entry(date: key, questionId: 1, answer: "test")
        let streak = StreakService.consecutiveDays(entries: [entry])
        XCTAssertEqual(streak, 0)
    }

    func testConsecutiveDays() {
        let calendar = Calendar.current
        let today = DayService.todayString()
        let yesterday = DayService.dateString(for: calendar.date(byAdding: .day, value: -1, to: Date())!)
        let dayBefore = DayService.dateString(for: calendar.date(byAdding: .day, value: -2, to: Date())!)

        let entries = [
            Entry(date: today, questionId: 1, answer: "a"),
            Entry(date: yesterday, questionId: 2, answer: "b"),
            Entry(date: dayBefore, questionId: 3, answer: "c"),
        ]
        let streak = StreakService.consecutiveDays(entries: entries)
        XCTAssertEqual(streak, 3)
    }

    func testGapBreaksStreak() {
        let calendar = Calendar.current
        let today = DayService.todayString()
        let twoDaysAgo = DayService.dateString(for: calendar.date(byAdding: .day, value: -2, to: Date())!)

        let entries = [
            Entry(date: today, questionId: 1, answer: "a"),
            Entry(date: twoDaysAgo, questionId: 2, answer: "b"),
        ]
        let streak = StreakService.consecutiveDays(entries: entries)
        XCTAssertEqual(streak, 1)
    }
}

import XCTest
@testable import Unfold

final class DayServiceTests: XCTestCase {
    func testFirstLaunchIsDay1() {
        let key = "firstLaunchDate"
        UserDefaults.standard.removeObject(forKey: key)
        let day = DayService.currentDay(questionCount: 85)
        XCTAssertEqual(day, 1)
        UserDefaults.standard.removeObject(forKey: key)
    }

    func testDayAdvances() {
        let key = "firstLaunchDate"
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: Date()))!
        UserDefaults.standard.set(yesterday, forKey: key)
        let day = DayService.currentDay(questionCount: 85)
        XCTAssertEqual(day, 2)
        UserDefaults.standard.removeObject(forKey: key)
    }

    func testDayWrapsAround() {
        let key = "firstLaunchDate"
        let calendar = Calendar.current
        let day85ago = calendar.date(byAdding: .day, value: -85, to: calendar.startOfDay(for: Date()))!
        UserDefaults.standard.set(day85ago, forKey: key)
        let day = DayService.currentDay(questionCount: 85)
        XCTAssertEqual(day, 1)
        UserDefaults.standard.removeObject(forKey: key)
    }

    func testTodayString() {
        let result = DayService.todayString()
        XCTAssertEqual(result.count, 10)
        XCTAssertTrue(result.contains("-"))
    }

    func testThirtyDaysAgoString() {
        let today = DayService.todayString()
        let thirtyAgo = DayService.thirtyDaysAgoString()
        XCTAssertNotEqual(today, thirtyAgo)
    }
}

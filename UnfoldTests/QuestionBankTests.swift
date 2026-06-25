import XCTest
@testable import Unfold

final class QuestionBankTests: XCTestCase {
    func testTotalCount() {
        XCTAssertEqual(QuestionBank.all.count, 85)
    }

    func testAllDayNumbersUnique() {
        let days = QuestionBank.all.map { $0.dayNumber }
        XCTAssertEqual(Set(days).count, days.count)
    }

    func testDayRange() {
        let days = QuestionBank.all.map { $0.dayNumber }
        XCTAssertEqual(days.min(), 1)
        XCTAssertEqual(days.max(), 85)
    }

    func testQuestionForDay1() {
        let q = QuestionBank.question(for: 1)
        XCTAssertNotNil(q)
        XCTAssertEqual(q?.dayNumber, 1)
    }

    func testQuestionForDay85() {
        let q = QuestionBank.question(for: 85)
        XCTAssertNotNil(q)
        XCTAssertEqual(q?.dayNumber, 85)
    }

    func testNoEmptyQuestions() {
        for q in QuestionBank.all {
            XCTAssertFalse(q.text.isEmpty, "Day \(q.dayNumber) has empty text")
        }
    }
}

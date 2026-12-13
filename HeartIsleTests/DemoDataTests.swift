import XCTest
@testable import HeartIsle

final class DemoDataTests: XCTestCase {
    func testDemoDataIsRichAndComplete() {
        let state = DemoData.makeState(appVersion: "1.0.0")
        XCTAssertGreaterThanOrEqual(state.entries.count, 50)
        let moods = Set(state.entries.map { $0.mood })
        XCTAssertEqual(moods.count, Mood.allCases.count)
        XCTAssertEqual(state.profileName, "小满")
        XCTAssertTrue(state.settings.onboarded)
    }

    func testDemoTodayHasTwoEntries() {
        let state = DemoData.makeState(appVersion: "1.0.0")
        let todayEntries = state.entries.filter { Calendar.current.isDateInToday($0.createdAt) }
        XCTAssertEqual(todayEntries.count, 2)
    }
}

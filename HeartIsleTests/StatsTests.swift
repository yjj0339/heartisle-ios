import XCTest
@testable import HeartIsle

final class StatsTests: XCTestCase {
    private func makeEntries() -> [MoodEntry] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var entries: [MoodEntry] = []
        for offset in 0..<4 {
            if let day = cal.date(byAdding: .day, value: -offset, to: today) {
                entries.append(MoodEntry(createdAt: day, mood: .calm, intensity: 3, note: "第 \(offset) 天"))
            }
        }
        entries.append(MoodEntry(createdAt: today, mood: .joy, intensity: 5, note: "开心的一天"))
        return entries
    }

    func testStreakCountsBackwardsFromToday() {
        let stats = MoodStats(entries: makeEntries())
        XCTAssertEqual(stats.streak, 4)
    }

    func testDistributionCounts() {
        let stats = MoodStats(entries: makeEntries())
        XCTAssertEqual(stats.totalCount, 5)
        let calm = stats.distribution.first { $0.mood == .calm }
        XCTAssertEqual(calm?.count, 4)
        XCTAssertEqual(stats.distribution.first?.mood, .calm)
    }

    func testWeekInsightAndSummaryAreNotEmpty() {
        let stats = MoodStats(entries: makeEntries())
        XCTAssertFalse(stats.weekInsight.isEmpty)
        XCTAssertFalse(stats.aiSummaryText.isEmpty)
        XCTAssertGreaterThan(stats.averageScore, 0)
    }

    func testEmptyStatsAreSafe() {
        let stats = MoodStats(entries: [])
        XCTAssertEqual(stats.totalCount, 0)
        XCTAssertEqual(stats.streak, 0)
        XCTAssertEqual(stats.averageScore, 0)
        XCTAssertTrue(stats.distribution.isEmpty)
        XCTAssertTrue(stats.trend.isEmpty)
        XCTAssertFalse(stats.weekInsight.isEmpty)
    }

    func testDaySummariesAggregate() {
        let stats = MoodStats(entries: makeEntries())
        XCTAssertEqual(stats.daySummaries.count, 4)
        XCTAssertEqual(stats.recordedDays, 4)
        let todaySummary = stats.daySummaries.last
        XCTAssertEqual(todaySummary?.entryCount, 2)
    }
}

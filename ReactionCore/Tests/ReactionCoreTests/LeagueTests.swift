import Foundation
import Testing
@testable import ReactionCore

@Suite struct LeagueTests {
    private let now = Date(timeIntervalSince1970: 1_800_014_400) // 12:00 UTC

    private func round(daysAgo: Int, _ average: Double) -> RoundSummary {
        RoundSummary(date: now.addingTimeInterval(-86_400 * Double(daysAgo)), average: average)
    }

    private func standing(_ rounds: [RoundSummary]) -> LeagueStanding {
        LeagueStanding(leagueRounds: rounds, now: now)
    }

    @Test func noRoundsMeansNoScores() {
        let standing = standing([])
        #expect(standing.todaysBest == nil)
        #expect(standing.allTimeBest == nil)
        #expect(standing.rollingScore == nil)
        #expect(standing.daysPlayed == 0)
    }

    @Test func rollingScoreAveragesEachDaysBest() {
        var rounds = (0..<7).map { round(daysAgo: $0, 200 + Double($0) * 10) }
        rounds.append(round(daysAgo: 0, 400))
        let standing = standing(rounds)
        #expect(standing.todaysBest == 200)
        #expect(standing.daysPlayed == 7)
        #expect(standing.rollingScore == 230)
    }

    @Test func sixDaysIsNotEnoughToQualify() {
        let standing = standing((0..<6).map { round(daysAgo: $0, 200) })
        #expect(standing.averageOfDailyBests == 200)
        #expect(!standing.qualifies)
        #expect(standing.rollingScore == nil)
    }

    @Test func rollingScoreNeedsARoundToday() {
        let standing = standing((1...7).map { round(daysAgo: $0, 200) })
        #expect(standing.qualifies)
        #expect(standing.rollingScore == nil)
    }

    @Test func windowIsThirtyDaysCountingToday() {
        #expect(standing([round(daysAgo: 29, 200)]).daysPlayed == 1)
        let tooOld = standing([round(daysAgo: 30, 200)])
        #expect(tooOld.daysPlayed == 0)
        #expect(tooOld.allTimeBest == 200)
    }

    @Test func daysChangeAtMidnightUTC() {
        let midnight = LeagueStanding.calendar.startOfDay(for: now)
        let standing = standing([
            RoundSummary(date: midnight.addingTimeInterval(-1), average: 200),
            RoundSummary(date: midnight, average: 300),
        ])
        #expect(standing.daysPlayed == 2)
        #expect(standing.todaysBest == 300)
    }

    @Test func trendNeedsSixRounds() {
        #expect(Trend(rounds: (0..<5).map { round(daysAgo: $0, 200) }) == nil)
        #expect(Trend(rounds: (0..<6).map { round(daysAgo: $0, 200) }) != nil)
    }

    @Test func trendComparesLatestRoundsWithTheOnesBefore() throws {
        // Unsorted on purpose, with an old outlier that must be ignored.
        let rounds = (0..<5).map { round(daysAgo: $0, 220) }
            + (5..<10).map { round(daysAgo: $0, 250) }
            + [round(daysAgo: 40, 900)]
        let trend = try #require(Trend(rounds: rounds))
        #expect(trend.roundsCompared == 5)
        #expect(trend.improvement == 30)
    }
}

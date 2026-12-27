import Foundation

/// A finished round, reduced to what the league and the trend need.
public struct RoundSummary: Equatable, Sendable {
    public let date: Date
    public let average: Double

    public init(date: Date, average: Double) {
        self.date = date
        self.average = average
    }
}

/// Where a player stands, worked out from their own league rounds.
public struct LeagueStanding: Equatable, Sendable {
    /// Days in the rolling window, counting today.
    public static let windowDays = 30
    /// Days a player must have played within the window to have a 30-day score.
    public static let qualifyingDays = 7

    public let todaysBest: Double?
    public let allTimeBest: Double?
    public let daysPlayed: Int
    /// The mean of each played day's best round, whether or not the player qualifies yet.
    public let averageOfDailyBests: Double?

    public var qualifies: Bool { daysPlayed >= Self.qualifyingDays }

    /// The score for the 30-day table. It needs a round today as well as enough days,
    /// because that table restarts daily.
    public var rollingScore: Double? {
        qualifies && todaysBest != nil ? averageOfDailyBests : nil
    }

    public init(leagueRounds: [RoundSummary], now: Date) {
        let calendar = Self.calendar
        let today = calendar.startOfDay(for: now)
        let dailyBests = Self.dailyBests(of: leagueRounds)

        let firstDay = calendar.date(byAdding: .day, value: 1 - Self.windowDays, to: today)!
        let window = dailyBests.filter { (firstDay...today).contains($0.key) }.map(\.value)

        todaysBest = dailyBests[today]
        allTimeBest = dailyBests.values.min()
        daysPlayed = window.count
        averageOfDailyBests = window.isEmpty ? nil : window.reduce(0, +) / Double(window.count)
    }

    /// League days run midnight to midnight UTC, because Game Center restarts
    /// a daily leaderboard at the same instant for the whole world.
    public static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    static func dailyBests(of rounds: [RoundSummary]) -> [Date: Double] {
        Dictionary(
            rounds.map { (calendar.startOfDay(for: $0.date), $0.average) },
            uniquingKeysWith: min
        )
    }
}

/// Whether a player is getting quicker: their latest rounds against the ones just before.
public struct Trend: Equatable, Sendable {
    public static let largestGroup = 5
    public static let smallestGroup = 3

    /// Rounds in each of the two groups compared.
    public let roundsCompared: Int
    /// Milliseconds gained. Negative means the player has slowed down.
    public let improvement: Double

    /// Nil until there are enough rounds to say anything sensible.
    public init?(rounds: [RoundSummary]) {
        let size = min(Self.largestGroup, rounds.count / 2)
        guard size >= Self.smallestGroup else { return nil }
        let averages = rounds.sorted { $0.date < $1.date }.map(\.average)
        let recent = averages.suffix(size)
        let earlier = averages.dropLast(size).suffix(size)
        roundsCompared = size
        improvement = (earlier.reduce(0, +) - recent.reduce(0, +)) / Double(size)
    }
}

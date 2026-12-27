import Foundation
import ReactionCore
import SwiftData

/// One player's saved round.
///
/// Every property has a default and none is unique, because iCloud sync requires that.
@Model
final class RoundRecord {
    /// The name that marks rounds belonging to the owner of the device.
    static let owner = "Me"

    var date: Date = Date.now
    var player: String = RoundRecord.owner
    var isLeague: Bool = false
    var goes: Int = 0
    var average: Double = 0
    var best: Int?
    var falseStarts: Int = 0

    init(date: Date, player: String, isLeague: Bool, goes: Int, standing: RoundScore.Standing) {
        self.date = date
        self.player = player
        self.isLeague = isLeague
        self.goes = goes
        average = standing.average
        best = standing.best
        falseStarts = standing.falseStarts
    }

    var summary: RoundSummary { RoundSummary(date: date, average: average) }
}

extension LeagueStanding {
    init(records: [RoundRecord]) {
        self.init(
            leagueRounds: records.filter { $0.isLeague && $0.player == RoundRecord.owner }.map(\.summary),
            now: .now
        )
    }

    @MainActor
    init(savedIn context: ModelContext) {
        self.init(records: (try? context.fetch(FetchDescriptor<RoundRecord>())) ?? [])
    }
}

import Foundation
import ReactionCore

/// What is being played, by whom, and under which rules.
struct GameMode: Identifiable {
    let id = UUID()
    let players: [String]
    let rules: GameRules
    let isLeague: Bool

    var isMultiplayer: Bool { players.count > 1 }

    static func league() -> GameMode {
        GameMode(players: [RoundRecord.owner], rules: .league, isLeague: true)
    }

    static func practice(rules: GameRules) -> GameMode {
        GameMode(players: [RoundRecord.owner], rules: rules, isLeague: false)
    }

    static func multiplayer(players: [String], rules: GameRules) -> GameMode {
        GameMode(players: players, rules: rules, isLeague: false)
    }
}

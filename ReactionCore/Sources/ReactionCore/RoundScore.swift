import Foundation

/// The running score for a round of goes.
public struct RoundScore: Equatable, Sendable {
    public struct Standing: Equatable, Sendable, Identifiable {
        public let player: Int
        /// 1 for first place. Players who can't be separated share a position.
        public let position: Int
        public let points: Int
        public let average: Double
        public let best: Int?
        public let falseStarts: Int
        public var id: Int { player }
    }

    public let players: Int
    /// Results by go, then by player.
    public private(set) var goes: [[GoResult]] = []

    public init(players: Int) {
        self.players = players
    }

    public mutating func add(_ results: [GoResult]) {
        precondition(results.count == players)
        goes.append(results)
    }

    public func results(for player: Int) -> [GoResult] {
        goes.map { $0[player] }
    }

    /// Points for one go: with four players, 4 for first, then 3, 2 and 1.
    /// Equal times earn equal points. A false start or a miss earns nothing.
    public static func points(for results: [GoResult]) -> [Int] {
        results.map { result in
            guard let time = result.milliseconds else { return 0 }
            let quicker = results.filter { ($0.milliseconds ?? .max) < time }.count
            return results.count - quicker
        }
    }

    /// Everyone in finishing order: most points first, with the quicker average breaking ties.
    public var standings: [Standing] {
        let pointsByGo = goes.map(Self.points(for:))
        let rows = (0..<players).map { player in
            let own = results(for: player)
            return (
                player: player,
                points: pointsByGo.reduce(0) { $0 + $1[player] },
                total: own.reduce(0) { $0 + $1.scoredMilliseconds },
                best: own.compactMap(\.milliseconds).min(),
                falseStarts: own.filter { $0 == .falseStart }.count
            )
        }
        return rows.map { row in
            let ahead = rows.filter { ($0.points, -$0.total) > (row.points, -row.total) }.count
            return Standing(
                player: row.player,
                position: ahead + 1,
                points: row.points,
                average: goes.isEmpty ? 0 : Double(row.total) / Double(goes.count),
                best: row.best,
                falseStarts: row.falseStarts
            )
        }
        .sorted { ($0.position, $0.player) < ($1.position, $1.player) }
    }
}

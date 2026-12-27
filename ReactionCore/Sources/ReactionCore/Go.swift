import Foundation

/// What one player did in one go.
public enum GoResult: Equatable, Sendable {
    case time(milliseconds: Int)
    case falseStart
    case missed

    /// The reaction time, if there was a valid one.
    public var milliseconds: Int? {
        if case .time(let milliseconds) = self { milliseconds } else { nil }
    }

    /// What this go contributes to the round's average.
    public var scoredMilliseconds: Int {
        switch self {
        case .time(let milliseconds): milliseconds
        case .falseStart: GameRules.falseStartPenalty
        case .missed: Int(GameRules.timeout * 1000)
        }
    }
}

/// One go: the wait, the colour change, and each player's single tap.
///
/// Times are system uptimes, the clock that touches and display frames share.
public struct Go: Equatable, Sendable {
    public private(set) var changedAt: TimeInterval?
    public private(set) var results: [GoResult?]

    public init(players: Int) {
        results = Array(repeating: nil, count: players)
    }

    public var isComplete: Bool { results.allSatisfy { $0 != nil } }

    public mutating func colourChanged(at time: TimeInterval) {
        changedAt = time
    }

    /// Records a tap. Only a player's first tap in a go counts.
    public mutating func tap(player: Int, at time: TimeInterval) {
        guard results.indices.contains(player), results[player] == nil else { return }
        guard let changedAt, time - changedAt >= GameRules.falseStartThreshold else {
            results[player] = .falseStart
            return
        }
        let elapsed = time - changedAt
        results[player] = elapsed > GameRules.timeout
            ? .missed
            : .time(milliseconds: Int((elapsed * 1000).rounded()))
    }

    /// Marks everyone who has not tapped as having missed the go.
    public mutating func timeOut() {
        results = results.map { $0 ?? .missed }
    }
}

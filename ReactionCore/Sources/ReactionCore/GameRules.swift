import Foundation

/// Every tunable number in the game. Change a rule here and nowhere else.
public struct GameRules: Equatable, Sendable {
    public static let playerRange = 1...4
    public static let goesOptions = [5, 10, 15, 20]
    public static let maximumDelayRange = 2...10

    /// Quicker than this counts as a false start, as it does for Olympic sprinters.
    public static let falseStartThreshold: TimeInterval = 0.100
    /// How long the changed colour stays up before a go counts as missed.
    public static let timeout: TimeInterval = 2
    /// What a false start contributes to a round's average, in milliseconds.
    /// Without a cost, guessing early would be a free way to a better average.
    public static let falseStartPenalty = 500
    /// The shortest wait before the colour changes.
    public static let minimumDelay: TimeInterval = 1

    public let goes: Int
    public let maximumDelay: TimeInterval

    public init(goes: Int = 10, maximumDelay: TimeInterval = 5) {
        self.goes = max(1, goes)
        self.maximumDelay = max(Self.minimumDelay, maximumDelay)
    }

    /// League rounds always use these, so that every score is comparable.
    public static let league = GameRules(goes: 10, maximumDelay: 5)

    public func randomDelay() -> TimeInterval {
        .random(in: Self.minimumDelay...maximumDelay)
    }
}

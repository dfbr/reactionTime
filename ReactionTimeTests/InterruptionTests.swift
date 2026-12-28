import ReactionCore
import Testing
import UIKit
@testable import ReactionTime

/// Four or five fingers can set off an iPad gesture, which cancels every touch.
/// These tests stand in for that, because a simulator can't produce it.
@MainActor
@Suite struct InterruptionTests {
    /// A four-player round whose colour has just changed.
    private func changedSession() -> GameSession {
        let session = GameSession(mode: .multiplayer(
            players: ["Me", "Ada", "Bo", "Cy"],
            rules: GameRules(goes: 2, maximumDelay: 10)
        ))
        session.surface.onTap?(0, 99)
        session.surface.onChange?(100)
        return session
    }

    private func cancelTouches(in session: GameSession) {
        session.surface.touchesCancelled([], with: nil)
    }

    @Test func aGoEveryoneFinishedStandsWhenTouchesAreCancelled() {
        let session = changedSession()
        for player in 0..<4 {
            session.surface.onTap?(player, 100.2 + Double(player) / 100)
        }
        cancelTouches(in: session)
        #expect(session.phase == .result)
        #expect(session.score.goes == [[
            .time(milliseconds: 200), .time(milliseconds: 210),
            .time(milliseconds: 220), .time(milliseconds: 230),
        ]])
    }

    @Test func anUnfinishedGoIsPlayedAgainByEveryone() async throws {
        let session = changedSession()
        session.surface.onTap?(0, 100.2)
        cancelTouches(in: session)
        #expect(session.phase == .interrupted)
        #expect(session.go.results == [nil, nil, nil, nil])
        #expect(session.score.goes.isEmpty)
        #expect(session.goNumber == 1)

        try await Task.sleep(for: GameSession.resultDuration + .seconds(0.5))
        #expect(session.phase == .waiting)
    }

    @Test func leavingTheAppKeepsTheScoreAndReplaysTheGo() {
        let session = changedSession()
        session.surface.onTap?(0, 100.2)
        session.pause()
        cancelTouches(in: session)
        #expect(session.isPaused)
        session.resume()
        #expect(session.phase == .waiting)
        #expect(session.go.results == [nil, nil, nil, nil])
        #expect(session.score.goes.isEmpty)
    }

    @Test func cancelledTouchesBeforeTheRoundStartsDoNothing() {
        let session = GameSession(mode: .league())
        cancelTouches(in: session)
        #expect(session.phase == .ready)
    }
}

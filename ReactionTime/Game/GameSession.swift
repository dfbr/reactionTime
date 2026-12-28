import Observation
import ReactionCore
import UIKit

/// Runs one round, from the first wait to the final score.
@MainActor
@Observable
final class GameSession {
    enum Phase {
        /// Waiting for a tap to begin the round.
        case ready
        /// The colour is about to change.
        case waiting
        /// The colour has changed and at least one player hasn't tapped.
        case changed
        /// Showing how the go went.
        case result
        /// The system cut the go short. Everyone is about to play it again.
        case interrupted
        case finished
    }

    static let resultDuration: Duration = .seconds(2.5)

    let mode: GameMode
    let surface: ReactionSurface

    private(set) var phase = Phase.ready
    private(set) var isPaused = false
    private(set) var go: Go
    private(set) var score: RoundScore
    /// Chooses this go's comparison.
    private(set) var seed = 0

    private var nextGo: Task<Void, Never>?

    var goNumber: Int { min(score.goes.count + (phase == .result ? 0 : 1), mode.rules.goes) }

    init(mode: GameMode) {
        self.mode = mode
        go = Go(players: mode.players.count)
        score = RoundScore(players: mode.players.count)
        surface = ReactionSurface(players: mode.players.count)
        surface.onTap = { [weak self] in self?.tapped(player: $0, at: $1) }
        surface.onChange = { [weak self] in self?.colourChanged(at: $0) }
        surface.onTimeout = { [weak self] in self?.timedOut() }
        surface.onInterruption = { [weak self] in self?.interrupted() }
        updateSurface()
    }

    /// Stops the clock. A go in progress is thrown away and played again on resuming.
    func pause() {
        guard !isPaused, phase != .ready, phase != .finished else { return }
        isPaused = true
        nextGo?.cancel()
        surface.disarm()
    }

    func resume() {
        guard isPaused else { return }
        isPaused = false
        phase == .result ? advance() : startGo()
    }

    private func startGo() {
        go = Go(players: mode.players.count)
        seed = .random(in: 0..<1_000_000)
        phase = .waiting
        updateSurface()
        surface.arm(delay: mode.rules.randomDelay())
    }

    private func tapped(player: Int, at time: TimeInterval) {
        guard !isPaused else { return }
        switch phase {
        case .ready:
            startGo()
        case .waiting, .changed:
            go.tap(player: player, at: time)
            updateSurface()
            if go.isComplete { finishGo() }
        case .result, .interrupted, .finished:
            break
        }
    }

    private func colourChanged(at time: TimeInterval) {
        go.colourChanged(at: time)
        phase = .changed
        updateSurface()
    }

    private func timedOut() {
        go.timeOut()
        finishGo()
    }

    private func finishGo() {
        surface.disarm()
        score.add(go.results.compactMap { $0 })
        phase = .result
        updateSurface()
        advanceAfterPause()
    }

    /// Throws the go away and plays it again, because the system may have swallowed
    /// the taps of anyone who hadn't gone yet. A go that everyone had finished stands.
    private func interrupted() {
        guard !isPaused, phase == .waiting || phase == .changed else { return }
        surface.disarm()
        go = Go(players: mode.players.count)
        phase = .interrupted
        updateSurface()
        advanceAfterPause()
    }

    private func advanceAfterPause() {
        nextGo = Task { [weak self] in
            try? await Task.sleep(for: Self.resultDuration)
            guard !Task.isCancelled else { return }
            self?.advance()
        }
    }

    private func advance() {
        if score.goes.count < mode.rules.goes {
            startGo()
        } else {
            phase = .finished
        }
    }

    private func updateSurface() {
        for (player, result) in go.results.enumerated() {
            surface.setColour(Palette.colour(for: result, hasChanged: phase == .changed), player: player)
        }
        surface.accessibilityLabel = switch phase {
        case .ready: "Tap to start"
        case .waiting: "Wait"
        case .changed: "Tap now"
        case .result, .finished: "Result"
        case .interrupted: "Go again"
        }
    }
}

/// Indigo and yellow differ in brightness as well as hue, so colour-blind players
/// see the change as clearly as anyone. Red and green would not do that.
enum Palette {
    static let waiting = UIColor(red: 0.16, green: 0.13, blue: 0.42, alpha: 1)
    static let changed = UIColor(red: 1.00, green: 0.84, blue: 0.10, alpha: 1)
    static let tapped = UIColor(red: 0.13, green: 0.16, blue: 0.20, alpha: 1)
    static let falseStart = UIColor(red: 0.66, green: 0.12, blue: 0.16, alpha: 1)

    static func colour(for result: GoResult?, hasChanged: Bool) -> UIColor {
        switch result {
        case nil: hasChanged ? changed : waiting
        case .falseStart: falseStart
        case .time, .missed: tapped
        }
    }
}

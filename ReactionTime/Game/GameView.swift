import ReactionCore
import SwiftData
import SwiftUI

/// The full-screen game: the surface, each player's text, and the final result.
struct GameView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @Environment(GameCenter.self) private var gameCenter
    @AppStorage(SettingsKey.savesResults) private var savesResults = true
    @AppStorage(SettingsKey.sharesScores) private var sharesScores = false
    @State private var session: GameSession
    @State private var leagueOutcome: LeagueOutcome?

    init(mode: GameMode) {
        _session = State(initialValue: GameSession(mode: mode))
    }

    var body: some View {
        Group {
            if session.phase == .finished {
                RoundResultView(session: session, leagueOutcome: leagueOutcome) {
                    leagueOutcome = nil
                    session = GameSession(mode: session.mode)
                } onDone: {
                    dismiss()
                }
            } else {
                board
            }
        }
        .onChange(of: session.phase) {
            if session.phase == .finished { recordRound() }
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { session.pause() }
        }
    }

    private var board: some View {
        ZStack {
            ReactionSurfaceView(surface: session.surface)
                .id(ObjectIdentifier(session))
            PlayerLabels(session: session)
                .allowsHitTesting(false)
        }
        .ignoresSafeArea()
        .overlay(alignment: .topTrailing) {
            if session.phase == .ready || session.phase == .result {
                Button("Stop", systemImage: "xmark.circle.fill") {
                    if session.phase == .ready { dismiss() } else { session.pause() }
                }
                .labelStyle(.iconOnly)
                .font(.title)
                .foregroundStyle(.white)
                .padding()
            }
        }
        .overlay {
            if session.isPaused {
                PauseView(onResume: session.resume) { dismiss() }
            }
        }
        .sensoryFeedback(trigger: session.go.results) { _, results in
            if results.contains(.falseStart) { return .error }
            return results.contains { $0?.milliseconds != nil } ? .impact : nil
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }

    private func recordRound() {
        let records = session.score.standings.map { standing in
            RoundRecord(
                date: .now,
                player: session.mode.players[standing.player],
                isLeague: session.mode.isLeague,
                goes: session.mode.rules.goes,
                standing: standing
            )
        }
        let previousBest = LeagueStanding(savedIn: modelContext).allTimeBest
        if savesResults {
            for record in records where !MultiplayerSetupView.isPlaceholder(record.player) {
                modelContext.insert(record)
            }
        }
        guard session.mode.isLeague else { return }
        let standing = savesResults ? LeagueStanding(savedIn: modelContext) : LeagueStanding(records: records)
        leagueOutcome = LeagueOutcome(
            standing: standing,
            isPersonalBest: previousBest.map { records[0].average < $0 } ?? false,
            countsTowardsThirtyDays: savesResults
        )
        if sharesScores {
            Task { await gameCenter.submit(standing) }
        }
    }
}

private struct PauseView: View {
    let onResume: () -> Void
    let onQuit: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Paused").font(.title.bold())
            Button("Resume", action: onResume).buttonStyle(.borderedProminent)
            Button("Quit round", role: .destructive, action: onQuit).buttonStyle(.bordered)
        }
        .controlSize(.large)
        .padding(32)
        .background(.regularMaterial, in: .rect(cornerRadius: 24))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.5))
    }
}

private struct PlayerLabels: View {
    let session: GameSession

    var body: some View {
        GeometryReader { geometry in
            let segments = SegmentLayout.segments(players: session.mode.players.count, in: geometry.size)
            ForEach(segments.indices, id: \.self) { player in
                let segment = segments[player]
                PlayerLabel(session: session, player: player)
                    .padding(24)
                    .frame(width: segment.frame.width, height: segment.frame.height)
                    .rotationEffect(segment.facesTop ? .degrees(180) : .zero)
                    .position(x: segment.frame.midX, y: segment.frame.midY)
            }
        }
    }
}

private struct PlayerLabel: View {
    let session: GameSession
    let player: Int

    private var result: GoResult? { session.go.results[player] }

    var body: some View {
        VStack(spacing: 12) {
            if session.mode.isMultiplayer {
                Text(session.mode.players[player]).font(.headline)
            }
            Text(headline)
                .font(.system(size: 56, weight: .heavy, design: .rounded))
                .lineLimit(1)
            if let detail {
                Text(detail).font(.title3)
            }
            if session.phase != .ready {
                Text("Go \(session.goNumber) of \(session.mode.rules.goes)")
                    .font(.footnote.monospacedDigit())
                    .opacity(0.8)
            }
        }
        .minimumScaleFactor(0.5)
        .multilineTextAlignment(.center)
        .foregroundStyle(session.phase == .changed && result == nil ? .black : .white)
    }

    private var headline: String {
        switch result {
        case .time(let milliseconds): milliseconds.asMilliseconds
        case .falseStart: "False start!"
        case .missed: "Too slow!"
        case nil:
            switch session.phase {
            case .ready: "Tap to start"
            case .changed: "TAP!"
            case .interrupted: "Go again!"
            default: "Wait…"
            }
        }
    }

    private var detail: String? {
        if let result {
            return Comparison.line(for: result, seed: session.seed + player)
        }
        return switch session.phase {
        case .ready: "Then wait for yellow."
        case .interrupted: "The device interrupted that go, so it doesn’t count."
        default: nil
        }
    }
}

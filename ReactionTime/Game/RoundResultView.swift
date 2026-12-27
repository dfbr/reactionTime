import ReactionCore
import SwiftUI

/// What a finished league round did for the player.
struct LeagueOutcome {
    let standing: LeagueStanding
    let isPersonalBest: Bool
    /// The 30-day score is worked out from saved results, so it needs saving switched on.
    let countsTowardsThirtyDays: Bool
}

struct RoundResultView: View {
    let session: GameSession
    let leagueOutcome: LeagueOutcome?
    let onPlayAgain: () -> Void
    let onDone: () -> Void

    private var standings: [RoundScore.Standing] { session.score.standings }

    var body: some View {
        NavigationStack {
            List {
                if session.mode.isMultiplayer {
                    multiplayerSections
                } else {
                    soloSections(standings[0])
                }
                Section {
                    Button("Play again", systemImage: "arrow.clockwise", action: onPlayAgain)
                }
            }
            .navigationTitle(session.mode.isLeague ? "League round" : "Round over")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: onDone)
                }
            }
        }
    }

    @ViewBuilder
    private func soloSections(_ standing: RoundScore.Standing) -> some View {
        Section {
            VStack(spacing: 8) {
                Text("Your average").foregroundStyle(.secondary)
                Text(standing.average.asMilliseconds)
                    .font(.system(size: 52, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                ComparisonText(average: standing.average, seed: session.seed)
            }
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .padding(.vertical)
        }
        if let leagueOutcome {
            leagueSection(leagueOutcome)
        }
        Section {
            LabeledContent("Quickest", value: standing.best?.asMilliseconds ?? "–")
            LabeledContent("False starts", value: "\(standing.falseStarts)")
        }
        Section("Every go") {
            ForEach(Array(session.score.results(for: 0).enumerated()), id: \.offset) { index, result in
                LabeledContent("Go \(index + 1)", value: Self.describe(result))
            }
        }
    }

    private func leagueSection(_ outcome: LeagueOutcome) -> some View {
        Section("League") {
            if outcome.isPersonalBest {
                Label("Your best round ever!", systemImage: "star.fill")
            }
            LabeledContent("Best round today", value: outcome.standing.todaysBest?.asMilliseconds ?? "–")
            if outcome.countsTowardsThirtyDays {
                if let score = outcome.standing.rollingScore {
                    LabeledContent("30-day average", value: score.asMilliseconds)
                } else {
                    LabeledContent(
                        "Days towards the 30-day table",
                        value: "\(outcome.standing.daysPlayed) of \(LeagueStanding.qualifyingDays)"
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var multiplayerSections: some View {
        let winners = standings.filter { $0.position == 1 }
        Section {
            VStack(spacing: 8) {
                Text(headline(for: winners))
                    .font(.largeTitle.bold())
                ComparisonText(average: winners[0].average, seed: session.seed)
            }
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .padding(.vertical)
        }
        Section("Final table") {
            ForEach(standings) { standing in
                HStack {
                    Text("\(standing.position)").font(.title2.bold()).frame(width: 32)
                    VStack(alignment: .leading) {
                        Text(name(standing)).font(.headline)
                        Text("Average \(standing.average.asMilliseconds), false starts: \(standing.falseStarts)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(standing.points) pts").font(.headline)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func headline(for winners: [RoundScore.Standing]) -> String {
        if winners[0].points == 0 { return "Nobody wins!" }
        return winners.count == 1 ? "\(name(winners[0])) wins!" : "It’s a draw!"
    }

    private func name(_ standing: RoundScore.Standing) -> String {
        session.mode.players[standing.player]
    }

    private static func describe(_ result: GoResult) -> String {
        switch result {
        case .time(let milliseconds): milliseconds.asMilliseconds
        case .falseStart: "False start (+\(result.scoredMilliseconds.asMilliseconds))"
        case .missed: "Missed (+\(result.scoredMilliseconds.asMilliseconds))"
        }
    }
}

private struct ComparisonText: View {
    let average: Double
    let seed: Int

    var body: some View {
        let milliseconds = Int(average.rounded())
        Text(Comparison.line(forMilliseconds: milliseconds, seed: seed)).font(.title3)
        Text(Comparison.fact(forMilliseconds: milliseconds, seed: seed))
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

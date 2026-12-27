import ReactionCore
import SwiftData
import SwiftUI

struct LeagueView: View {
    @Environment(GameCenter.self) private var gameCenter
    @Query private var rounds: [RoundRecord]
    @AppStorage(SettingsKey.sharesScores) private var sharesScores = false
    @AppStorage(SettingsKey.savesResults) private var savesResults = true

    var body: some View {
        let standing = LeagueStanding(records: rounds)
        NavigationStack {
            Form {
                Section {
                    score("Best round today", standing.todaysBest)
                    score("30-day average", standing.averageOfDailyBests)
                    score("Best round ever", standing.allTimeBest)
                    LabeledContent("Days played", value: "\(standing.daysPlayed) of the last \(LeagueStanding.windowDays)")
                } header: {
                    Text("Your scores")
                } footer: {
                    Text(advice(for: standing))
                }

                Section {
                    Toggle("Share my league scores", isOn: $sharesScores)
                    if let problem = gameCenter.problem, sharesScores {
                        Label(problem, systemImage: "exclamationmark.triangle")
                    }
                } footer: {
                    Text("Posts the scores above to Apple’s Game Center under your Game Center nickname, where any player can see them. Nothing else is shared. Switching this off stops new scores but doesn’t remove old ones.")
                }

                if gameCenter.isSignedIn {
                    Section("Tables") {
                        ForEach(LeagueBoard.allCases) { board in
                            Button(board.title) { gameCenter.show(board) }
                        }
                    }
                }
            }
            .navigationTitle("League")
        }
    }

    private func score(_ title: String, _ value: Double?) -> some View {
        LabeledContent(title, value: value?.asMilliseconds ?? "–")
    }

    private func advice(for standing: LeagueStanding) -> String {
        let resets = "League days start at midnight UTC."
        if !savesResults {
            return "Your 30-day score needs saved results. You can switch saving on in Settings. \(resets)"
        }
        let daysNeeded = LeagueStanding.qualifyingDays - standing.daysPlayed
        if daysNeeded > 0 {
            return "The 30-day table averages your best round from each day. Days still needed to join it: \(daysNeeded). \(resets)"
        }
        if standing.todaysBest == nil {
            return "Play a league round today to appear in today’s 30-day table. \(resets)"
        }
        return "You’re in today’s 30-day table. Come back tomorrow to stay in it. \(resets)"
    }
}

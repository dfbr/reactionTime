import ReactionCore
import SwiftUI

struct HomeView: View {
    @AppStorage(SettingsKey.goesPerRound) private var goesPerRound = 10
    @AppStorage(SettingsKey.maximumDelay) private var maximumDelay = 5
    @State private var game: GameMode?

    private var rules: GameRules {
        GameRules(goes: goesPerRound, maximumDelay: TimeInterval(maximumDelay))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Wait for the screen to turn yellow, then tap as quickly as you can. Tap too soon and it’s a false start.")
                }
                Section {
                    Button { game = .league() } label: {
                        Label("League round", systemImage: "trophy")
                    }
                } footer: {
                    Text("10 goes under the same rules as everyone else.")
                }
                Section {
                    Button { game = .practice(rules: rules) } label: {
                        Label("Practice", systemImage: "figure.run")
                    }
                } footer: {
                    Text("Goes: \(goesPerRound). Longest wait: \(maximumDelay) seconds. Change these in Settings.")
                }
                Section {
                    NavigationLink {
                        MultiplayerSetupView(rules: rules)
                    } label: {
                        Label("Multiplayer", systemImage: "person.2")
                    }
                } footer: {
                    Text("Two to four players around one screen.")
                }
            }
            .navigationTitle("Reaction Time")
        }
        .fullScreenCover(item: $game) { GameView(mode: $0) }
    }
}

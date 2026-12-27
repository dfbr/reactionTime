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
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("When the screen turns yellow, tap. Tap too soon and it’s a false start.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)

                    Button { game = .league() } label: {
                        GameCard(
                            title: "League round",
                            detail: "10 goes, same rules for everyone",
                            symbol: "trophy.fill",
                            background: Palette.waiting,
                            foreground: .white
                        )
                    }
                    Button { game = .practice(rules: rules) } label: {
                        GameCard(
                            title: "Practice",
                            detail: "\(goesPerRound) goes, wait up to \(maximumDelay) seconds",
                            symbol: "bolt.fill",
                            background: Palette.changed,
                            foreground: .black
                        )
                    }
                    NavigationLink {
                        MultiplayerSetupView(rules: rules)
                    } label: {
                        GameCard(
                            title: "Multiplayer",
                            detail: "2 to 4 players around one screen",
                            symbol: "person.2.fill",
                            background: Palette.falseStart,
                            foreground: .white
                        )
                    }
                }
                .buttonStyle(.plain)
                .padding()
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Reaction Time")
        }
        .fullScreenCover(item: $game) { GameView(mode: $0) }
    }
}

private struct GameCard: View {
    let title: String
    let detail: String
    let symbol: String
    let background: UIColor
    let foreground: Color

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: symbol)
                .font(.largeTitle)
                .frame(width: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.title2.bold())
                Text(detail).font(.subheadline)
            }
            Spacer(minLength: 0)
        }
        .padding(24)
        .foregroundStyle(foreground)
        .background(Color(background), in: .rect(cornerRadius: 24))
        .contentShape(.rect(cornerRadius: 24))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityHint(detail)
    }
}

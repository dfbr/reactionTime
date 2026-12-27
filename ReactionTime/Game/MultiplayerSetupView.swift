import ReactionCore
import SwiftUI

struct MultiplayerSetupView: View {
    let rules: GameRules

    @AppStorage(SettingsKey.playerCount) private var playerCount = 2
    @AppStorage(SettingsKey.secondPlayer) private var secondPlayer = ""
    @AppStorage(SettingsKey.thirdPlayer) private var thirdPlayer = ""
    @AppStorage(SettingsKey.fourthPlayer) private var fourthPlayer = ""
    @State private var game: GameMode?

    private var players: [String] {
        let guests = [secondPlayer, thirdPlayer, fourthPlayer].enumerated().map { index, name in
            let name = name.trimmingCharacters(in: .whitespaces)
            return name.isEmpty ? Self.placeholder(forPlayer: index + 2) : name
        }
        return Array(([RoundRecord.owner] + guests).prefix(playerCount))
    }

    private var hasDuplicateNames: Bool {
        Set(players.map { $0.lowercased() }).count < players.count
    }

    static func placeholder(forPlayer number: Int) -> String { "Player \(number)" }

    /// Whether this is a stand-in name, whose results aren't worth keeping.
    static func isPlaceholder(_ name: String) -> Bool {
        GameRules.playerRange.contains { name == placeholder(forPlayer: $0) }
    }

    var body: some View {
        Form {
            Section("How many players?") {
                Picker("Players", selection: $playerCount) {
                    ForEach(2...GameRules.playerRange.upperBound, id: \.self) { Text("\($0)") }
                }
                .pickerStyle(.segmented)
            }
            Section {
                LabeledContent("Player 1", value: RoundRecord.owner)
                nameField(2, $secondPlayer)
                if playerCount > 2 { nameField(3, $thirdPlayer) }
                if playerCount > 3 { nameField(4, $fourthPlayer) }
            } header: {
                Text("Names")
            } footer: {
                Text(hasDuplicateNames
                    ? "Each player needs a different name."
                    : "Named players get their own history on this device. Leave a name blank to skip that.")
            }
            Section {
                Button("Start") { game = .multiplayer(players: players, rules: rules) }
                    .disabled(hasDuplicateNames)
            } footer: {
                Text("The quickest player in each go scores \(playerCount) points, the next scores \(playerCount - 1), and so on. A false start scores nothing. The most points after \(rules.goes) goes wins.")
            }
        }
        .navigationTitle("Multiplayer")
        .fullScreenCover(item: $game) { GameView(mode: $0) }
    }

    private func nameField(_ number: Int, _ name: Binding<String>) -> some View {
        TextField(Self.placeholder(forPlayer: number), text: name)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
    }
}

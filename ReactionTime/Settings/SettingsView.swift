import ReactionCore
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var rounds: [RoundRecord]
    @AppStorage(SettingsKey.goesPerRound) private var goesPerRound = 10
    @AppStorage(SettingsKey.maximumDelay) private var maximumDelay = 5
    @AppStorage(SettingsKey.savesResults) private var savesResults = true
    @State private var isConfirmingDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Goes per round", selection: $goesPerRound) {
                        ForEach(GameRules.goesOptions, id: \.self) { Text("\($0)") }
                    }
                    Stepper(value: $maximumDelay, in: GameRules.maximumDelayRange) {
                        LabeledContent("Longest wait", value: "\(maximumDelay) seconds")
                    }
                } header: {
                    Text("Practice and multiplayer")
                } footer: {
                    Text("League rounds are always 10 goes with a wait of up to 5 seconds, so that every score is comparable.")
                }

                Section {
                    Toggle("Save my results", isOn: $savesResults)
                    Button("Delete all saved results", role: .destructive) {
                        isConfirmingDelete = true
                    }
                    .disabled(rounds.isEmpty)
                } header: {
                    Text("Saved results")
                } footer: {
                    Text("Saved results power your history and your 30-day league score. They stay on your devices and in your own iCloud. Sharing scores is a separate switch on the League tab.")
                }

                Section("House rules") {
                    Text("Tapping before the colour changes, or within 100 milliseconds of it, is a false start. Nobody reacts that quickly, so it must have been a guess. The same limit catches out Olympic sprinters.")
                    Text("A false start loses the go and counts as \(GameRules.falseStartPenalty) milliseconds in your average.")
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Delete all saved results?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete all", role: .destructive) {
                    for round in rounds { modelContext.delete(round) }
                }
            } message: {
                Text("This removes them from all your devices. Scores already shared to Game Center stay there.")
            }
        }
    }
}

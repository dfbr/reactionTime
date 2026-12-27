import ReactionCore
import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(GameCenter.self) private var gameCenter
    @Environment(\.modelContext) private var modelContext
    @AppStorage(SettingsKey.sharesScores) private var sharesScores = false

    var body: some View {
        TabView {
            Tab("Play", systemImage: "hand.tap") { HomeView() }
            Tab("History", systemImage: "chart.xyaxis.line") { HistoryView() }
            Tab("League", systemImage: "trophy") { LeagueView() }
            Tab("Settings", systemImage: "gearshape") { SettingsView() }
        }
        .onChange(of: sharesScores, initial: true) {
            if sharesScores { gameCenter.signIn() }
        }
        .onChange(of: gameCenter.isSignedIn) {
            guard sharesScores, gameCenter.isSignedIn else { return }
            // Catches up on anything played while offline or signed out.
            let standing = LeagueStanding(savedIn: modelContext)
            Task { await gameCenter.submit(standing) }
        }
    }
}

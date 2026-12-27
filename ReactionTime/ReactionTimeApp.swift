import SwiftData
import SwiftUI

@main
struct ReactionTimeApp: App {
    @State private var gameCenter = GameCenter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(gameCenter)
        }
        // SwiftData syncs through the player's iCloud when the app has the iCloud
        // capability, and stays on the device when it doesn't. See docs/RELEASE.md.
        .modelContainer(for: RoundRecord.self)
    }
}

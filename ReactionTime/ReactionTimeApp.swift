import SwiftData
import SwiftUI

@main
struct ReactionTimeApp: App {
    @State private var gameCenter = GameCenter()
    private let results: ModelContainer

    init() {
        do {
            #if DEBUG
            if SampleData.isRequested {
                results = try SampleData.makeContainer()
                return
            }
            #endif
            // SwiftData syncs through the player's iCloud when the app has the iCloud
            // capability, and stays on the device when it doesn't. See docs/RELEASE.md.
            results = try ModelContainer(for: RoundRecord.self)
        } catch {
            fatalError("Couldn't open the saved results: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(gameCenter)
        }
        .modelContainer(results)
    }
}

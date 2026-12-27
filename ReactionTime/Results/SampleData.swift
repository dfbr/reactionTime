#if DEBUG
import Foundation
import ReactionCore
import SwiftData

/// Made-up results for UI tests and store screenshots.
/// Launch a debug build with `-sampleData` to use them. They are never written to disk.
enum SampleData {
    static var isRequested: Bool { ProcessInfo.processInfo.arguments.contains("-sampleData") }

    @MainActor
    static func makeContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: RoundRecord.self, configurations: configuration)
        for daysAgo in 1...12 {
            let wobble = [0, 14, -9, 6, -12][daysAgo % 5]
            var score = RoundScore(players: 1)
            for go in 0..<10 {
                score.add([.time(milliseconds: 236 + daysAgo * 4 + wobble + (go * 7) % 20)])
            }
            container.mainContext.insert(RoundRecord(
                date: .now.addingTimeInterval(-86_400 * Double(daysAgo)),
                player: RoundRecord.owner,
                isLeague: true,
                goes: 10,
                standing: score.standings[0]
            ))
        }
        return container
    }
}
#endif

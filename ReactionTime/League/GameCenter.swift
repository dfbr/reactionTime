import GameKit
import Observation
import ReactionCore
import UIKit

/// The league tables, which live entirely on Apple's Game Center.
///
/// The raw values must match the leaderboard IDs in App Store Connect.
enum LeagueBoard: String, CaseIterable, Identifiable {
    /// Restarts daily and keeps the best score.
    case today = "reactiontime.today"
    /// Restarts daily and keeps the most recent score, so that it can go up as well as down.
    case thirtyDays = "reactiontime.thirtydays"
    /// Never restarts and keeps the best score.
    case allTime = "reactiontime.alltime"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: "Today"
        case .thirtyDays: "30 days"
        case .allTime: "All time"
        }
    }

    func score(in standing: LeagueStanding) -> Double? {
        switch self {
        case .today: standing.todaysBest
        case .thirtyDays: standing.rollingScore
        case .allTime: standing.allTimeBest
        }
    }
}

@MainActor
@Observable
final class GameCenter {
    private(set) var isSignedIn = false
    /// Why the league isn't working, in words for the player.
    private(set) var problem: String?

    func signIn() {
        guard !isSignedIn else { return }
        GKLocalPlayer.local.authenticateHandler = { [weak self] signInScreen, error in
            Task { @MainActor in
                self?.signInChanged(signInScreen: signInScreen, error: error)
            }
        }
    }

    private func signInChanged(signInScreen: UIViewController?, error: Error?) {
        if let signInScreen {
            Self.topViewController?.present(signInScreen, animated: true)
            return
        }
        isSignedIn = GKLocalPlayer.local.isAuthenticated
        problem = isSignedIn
            ? nil
            : "Game Center isn’t available. \(error?.localizedDescription ?? "Check that you’re signed in under Settings.")"
    }

    /// Posts every score the player has earned. Posting the same score again is harmless.
    func submit(_ standing: LeagueStanding) async {
        guard isSignedIn else { return }
        do {
            for board in LeagueBoard.allCases {
                guard let score = board.score(in: standing) else { continue }
                // Game Center stores whole numbers, so scores are tenths of a millisecond.
                try await GKLeaderboard.submitScore(
                    Int((score * 10).rounded()),
                    context: 0,
                    player: GKLocalPlayer.local,
                    leaderboardIDs: [board.rawValue]
                )
            }
            problem = nil
        } catch {
            problem = "Your score wasn’t shared. \(error.localizedDescription)"
        }
    }

    func show(_ board: LeagueBoard) {
        GKAccessPoint.shared.trigger(leaderboardID: board.rawValue, playerScope: .global, timeScope: .allTime)
    }

    private static var topViewController: UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        var top = scenes.compactMap(\.keyWindow).first?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}

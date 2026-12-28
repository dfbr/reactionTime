# Reaction Time

A reaction time game for iPhone and iPad. Wait for the screen to turn yellow, then tap.
One player, or up to four around one screen.

## Run it

You need Xcode 26 or later. A free Apple account is enough.

1. Open `ReactionTime.xcodeproj`.
2. Choose a simulator and press Run.
3. To run on your own device, first pick your personal team under
   **Signing & Capabilities**. Xcode may ask you to change the bundle identifier.

Use a real device to judge the timing, because the simulator adds its own delay.

## How it's built

| Part | What it does |
| --- | --- |
| `ReactionCore/` | Rules, scoring, league maths and comparisons. Plain Swift, unit tested. |
| `ReactionTime/` | The app: SwiftUI, SwiftData, Swift Charts and GameKit. No third-party code. |
| `ReactionTimeTests/` | Tests how a round copes with interruptions. |
| `ReactionTimeUITests/` | Plays whole rounds in the simulator. |

Every rule you might want to tune is in `GameRules.swift` and `LeagueStanding` in `League.swift`.

## The rules

- **False start:** a tap before the change, or less than 100 ms after it. The player loses that go,
  and it counts as 500 ms in their average, so that guessing never pays.
- **Miss:** no tap within 2 seconds. It counts as 2000 ms.
- **Multiplayer:** with four players, each go is worth 4, 3, 2 and 1 points in finishing order.
  Equal times earn equal points. False starts and misses earn none. The average breaks ties.
- **League:** rounds of 10 goes with a wait of up to 5 seconds. The 30-day score averages each
  day's best round. It needs 7 days played out of the last 30, including today.

## How accurate is it?

The clock starts when the frame with the new colour is due on screen and stops at the time the
system gives for the touch. Screens and touch sensors add a small delay of their own, which differs
between devices, so scores from different models aren't perfectly comparable.

## Four fingers on an iPad

iPadOS can take four or five fingers for one of its own gestures, and apps can't switch that off.
The game is built to cope, so players don't need to change any settings:

- A tap counts the moment a finger lands, so a system gesture can't take it back.
- If the system interrupts a go before everyone has tapped, the go is played again for everyone.
- If the app leaves the screen, the round pauses and keeps its score.

## Releasing

See [docs/RELEASE.md](docs/RELEASE.md).

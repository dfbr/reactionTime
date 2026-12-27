# Switching on the league and iCloud, and releasing

Everything here needs a paid Apple Developer account. Until then the app runs without these
features: results stay on the device, and the League tab says that Game Center isn't available.

## Game Center

1. In Xcode, add the **Game Center** capability to the ReactionTime target.
2. In App Store Connect, create the app, then create these three leaderboards.

| Setting | Today | 30 days | All time |
| --- | --- | --- | --- |
| Leaderboard ID | `reactiontime.today` | `reactiontime.thirtydays` | `reactiontime.alltime` |
| Type | Recurring | Recurring | Classic |
| Start | 00:00 UTC | 00:00 UTC | |
| Duration and restart | 1 day | 1 day | |
| Submission type | Best score | **Most recent score** | Best score |
| Sort order | Low to high | Low to high | Low to high |
| Score format | Fixed point, 1 decimal | Fixed point, 1 decimal | Fixed point, 1 decimal |
| Suffix | ms | ms | ms |
| Score range | 1000 to 20000 | 1000 to 20000 | 1000 to 20000 |

The app submits tenths of a millisecond, so 2345 shows as 234.5 ms.

The 30-day table must use **most recent score**. With best score, a player's average could never
get worse during the day. Restarting daily means that only people who played that day appear.

Leaderboard IDs can't be changed later. The app's copies are in `GameCenter.swift`.

## iCloud

1. Add the **iCloud** capability, tick **CloudKit** and create a container.
2. Add the **Background Modes** capability and tick **Remote notifications**.
3. Run the app and play a round, so that the development schema is created.
4. Before release, deploy the schema to production in the CloudKit console.

No code changes are needed. SwiftData finds the container from the app's entitlements.

## Before submitting

- Settle the name, and change the display name and bundle identifier. The identifier is permanent.
- Test the timing on real devices, and multiplayer with real fingers.
- Test two devices on one iCloud account, and two Game Center players.
- Publish a privacy policy page. App Store Connect asks for its address.
- Complete the age rating and privacy questionnaires.
- Take store screenshots.

import Charts
import ReactionCore
import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RoundRecord.date, order: .reverse) private var allRounds: [RoundRecord]
    @State private var player = RoundRecord.owner

    private var players: [String] {
        let others = Set(allRounds.map(\.player)).subtracting([RoundRecord.owner])
        return [RoundRecord.owner] + others.sorted()
    }

    private var rounds: [RoundRecord] { allRounds.filter { $0.player == player } }

    var body: some View {
        NavigationStack {
            List {
                if players.count > 1 {
                    Picker("Player", selection: $player) {
                        ForEach(players, id: \.self) { Text($0) }
                    }
                }
                if rounds.isEmpty {
                    ContentUnavailableView(
                        "No rounds yet",
                        systemImage: "chart.xyaxis.line",
                        description: Text("Finish a round with saving switched on and it will appear here.")
                    )
                } else {
                    Section {
                        TrendLabel(trend: Trend(rounds: rounds.map(\.summary)))
                        if rounds.count > 1 {
                            RoundsChart(rounds: Array(rounds.prefix(RoundsChart.limit).reversed()))
                        }
                    }
                    Section("Rounds") {
                        ForEach(rounds) { RoundRow(round: $0) }
                            .onDelete { offsets in
                                offsets.map { rounds[$0] }.forEach(modelContext.delete)
                            }
                    }
                }
            }
            .navigationTitle("History")
            .onChange(of: players) {
                if !players.contains(player) { player = RoundRecord.owner }
            }
        }
    }
}

private struct TrendLabel: View {
    let trend: Trend?

    var body: some View {
        if let trend {
            let change = Double(abs(trend.improvement)).asMilliseconds
            let comparison = "over the last \(trend.roundsCompared) rounds than the \(trend.roundsCompared) before"
            if abs(trend.improvement) < 1 {
                Label("Rock steady. No real change over your last \(trend.roundsCompared) rounds.", systemImage: "equal.circle")
            } else if trend.improvement > 0 {
                Label("\(change) quicker \(comparison).", systemImage: "arrow.down.circle")
            } else {
                Label("\(change) slower \(comparison). We’ll blame the lighting.", systemImage: "arrow.up.circle")
            }
        } else {
            Label("Play \(Trend.smallestGroup * 2) rounds to see whether you’re getting quicker.", systemImage: "hourglass")
        }
    }
}

private struct RoundsChart: View {
    static let limit = 30

    /// Oldest first.
    let rounds: [RoundRecord]
    @State private var selection: Int?

    private var selectedRound: (number: Int, record: RoundRecord)? {
        guard let selection, rounds.indices.contains(selection - 1) else { return nil }
        return (selection, rounds[selection - 1])
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Average per round, in milliseconds")
                .font(.headline)
            Text("Latest \(rounds.count) rounds. Lower is quicker.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Chart {
                ForEach(Array(rounds.enumerated()), id: \.element.id) { index, round in
                    LineMark(x: .value("Round", index + 1), y: .value("Average", round.average))
                        .lineStyle(StrokeStyle(lineWidth: 2))
                    PointMark(x: .value("Round", index + 1), y: .value("Average", round.average))
                }
                if let selectedRound {
                    RuleMark(x: .value("Round", selectedRound.number))
                        .foregroundStyle(.secondary)
                        .annotation(position: .top, overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                            VStack {
                                Text(selectedRound.record.average.asMilliseconds).bold()
                                Text(selectedRound.record.date, format: .dateTime.day().month().hour().minute())
                                    .foregroundStyle(.secondary)
                            }
                            .font(.caption)
                        }
                }
            }
            .foregroundStyle(.tint)
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXScale(domain: 1...rounds.count)
            .chartXAxis(.hidden)
            .chartXSelection(value: $selection)
            .frame(height: 200)
            .padding(.top, 32)
        }
        .padding(.vertical, 8)
    }
}

private struct RoundRow: View {
    let round: RoundRecord

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(round.average.asMilliseconds).font(.headline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(round.date, format: .dateTime.day().month().hour().minute())
                if round.isLeague {
                    Label("League", systemImage: "trophy")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        var parts = ["\(round.goes) goes"]
        if let best = round.best { parts.append("best \(best.asMilliseconds)") }
        if round.falseStarts > 0 { parts.append("false starts: \(round.falseStarts)") }
        return parts.joined(separator: ", ")
    }
}

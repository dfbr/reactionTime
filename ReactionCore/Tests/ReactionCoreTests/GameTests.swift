import Testing
@testable import ReactionCore

@Suite struct GoTests {
    private func go(tappingAfter interval: Double) -> GoResult? {
        var go = Go(players: 1)
        go.colourChanged(at: 1000)
        go.tap(player: 0, at: 1000 + interval)
        return go.results[0]
    }

    @Test func tapBeforeTheChangeIsAFalseStart() {
        var go = Go(players: 1)
        go.tap(player: 0, at: 999)
        #expect(go.results == [.falseStart])
    }

    @Test(arguments: [-0.02, 0, 0.05, 0.099, 0.0996])
    func quickerThanTheOlympicLimitIsAFalseStart(interval: Double) {
        #expect(go(tappingAfter: interval) == .falseStart)
    }

    @Test func validTimesAreRoundedToTheMillisecond() {
        #expect(go(tappingAfter: 0.1001) == .time(milliseconds: 100))
        #expect(go(tappingAfter: 0.2346) == .time(milliseconds: 235))
    }

    @Test func tapAfterTheTimeoutIsAMiss() {
        #expect(go(tappingAfter: 2.01) == .missed)
    }

    @Test func onlyTheFirstTapCounts() {
        var go = Go(players: 2)
        go.tap(player: 0, at: 5)
        go.colourChanged(at: 10)
        go.tap(player: 0, at: 10.2)
        #expect(go.results == [.falseStart, nil])
        #expect(!go.isComplete)
        go.tap(player: 1, at: 10.3)
        #expect(go.results == [.falseStart, .time(milliseconds: 300)])
        #expect(go.isComplete)
    }

    @Test func timingOutKeepsEarlierResults() {
        var go = Go(players: 2)
        go.colourChanged(at: 10)
        go.tap(player: 1, at: 10.25)
        go.timeOut()
        #expect(go.results == [.missed, .time(milliseconds: 250)])
    }

    @Test func delayStaysWithinTheConfiguredMaximum() {
        let rules = GameRules(goes: 5, maximumDelay: 3)
        for _ in 0..<1000 {
            #expect((1...3).contains(rules.randomDelay()))
        }
    }
}

@Suite struct RoundScoreTests {
    @Test func pointsFollowFinishingPosition() {
        let results: [GoResult] = [
            .time(milliseconds: 300), .time(milliseconds: 200), .falseStart, .time(milliseconds: 250),
        ]
        #expect(RoundScore.points(for: results) == [2, 4, 0, 3])
    }

    @Test func equalTimesShareTheHigherPoints() {
        let results: [GoResult] = [
            .time(milliseconds: 200), .time(milliseconds: 200), .time(milliseconds: 300),
        ]
        #expect(RoundScore.points(for: results) == [3, 3, 1])
    }

    @Test func mostPointsWinsEvenWithASlowerAverage() {
        var score = RoundScore(players: 2)
        score.add([.time(milliseconds: 200), .time(milliseconds: 201)])
        score.add([.time(milliseconds: 200), .time(milliseconds: 201)])
        score.add([.time(milliseconds: 900), .time(milliseconds: 201)])
        #expect(score.standings.map(\.player) == [0, 1])
        #expect(score.standings.map(\.points) == [5, 4])
    }

    @Test func averageBreaksATieOnPoints() {
        var score = RoundScore(players: 2)
        score.add([.time(milliseconds: 300), .time(milliseconds: 200)])
        score.add([.time(milliseconds: 210), .time(milliseconds: 220)])
        #expect(score.standings.map(\.player) == [1, 0])
        #expect(score.standings.map(\.position) == [1, 2])
    }

    @Test func inseparablePlayersShareAPosition() {
        var score = RoundScore(players: 3)
        score.add([.time(milliseconds: 200), .time(milliseconds: 200), .time(milliseconds: 250)])
        #expect(score.standings.map(\.position) == [1, 1, 3])
    }

    @Test func falseStartsAndMissesCostTheAverageButNeverSetABest() {
        var score = RoundScore(players: 1)
        score.add([.time(milliseconds: 200)])
        score.add([.falseStart])
        score.add([.missed])
        let standing = score.standings[0]
        #expect(standing.average == 900)
        #expect(standing.best == 200)
        #expect(standing.falseStarts == 1)
    }
}

@Suite struct ComparisonTests {
    @Test func bandsAscendAndCoverEveryTime() {
        let limits = Comparison.bands.map(\.below)
        #expect(limits == limits.sorted())
        #expect(limits.last == .max)
        #expect(Comparison.bands.allSatisfy { !$0.lines.isEmpty })
    }

    @Test func bandLimitsAreExclusive() {
        #expect(Comparison.line(forMilliseconds: 129, seed: 0) == Comparison.bands[0].lines[0])
        #expect(Comparison.line(forMilliseconds: 130, seed: 0) == Comparison.bands[1].lines[0])
    }

    @Test func anySeedWorks() {
        for seed in [Int.min, -1, 0, 7, Int.max] {
            #expect(!Comparison.line(for: .falseStart, seed: seed).isEmpty)
            #expect(!Comparison.fact(forMilliseconds: 250, seed: seed).isEmpty)
        }
    }

    @Test func factsUseTheRightArithmetic() {
        #expect(Comparison.fact(forMilliseconds: 250, seed: 0).contains("1.9 times"))
        #expect(Comparison.fact(forMilliseconds: 250, seed: 1).contains("86 metres"))
    }
}

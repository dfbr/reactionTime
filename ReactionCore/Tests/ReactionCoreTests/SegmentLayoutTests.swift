#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
import Testing
@testable import ReactionCore

@Suite struct SegmentLayoutTests {
    @Test(arguments: GameRules.playerRange, [CGSize(width: 390, height: 844), CGSize(width: 1180, height: 820)])
    func segmentsAreEqualAndFillTheScreen(players: Int, size: CGSize) {
        let frames = SegmentLayout.segments(players: players, in: size).map(\.frame)
        #expect(frames.count == players)
        #expect(frames.allSatisfy { $0.size == frames[0].size })
        let area = frames.reduce(0) { $0 + $1.width * $1.height }
        #expect(abs(area - size.width * size.height) < 0.01)
        for (index, frame) in frames.enumerated() {
            for other in frames.dropFirst(index + 1) {
                let overlap = frame.intersection(other)
                #expect(overlap.isNull || overlap.width * overlap.height < 0.01)
            }
        }
    }

    @Test func playersAtTheTopReadTheirTextFromTheTop() {
        let portrait = CGSize(width: 390, height: 844)
        #expect(SegmentLayout.segments(players: 1, in: portrait).map(\.facesTop) == [false])
        #expect(SegmentLayout.segments(players: 2, in: portrait).map(\.facesTop) == [true, false])
        #expect(SegmentLayout.segments(players: 4, in: portrait).map(\.facesTop) == [true, true, false, false])
    }
}

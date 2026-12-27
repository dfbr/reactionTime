#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

/// Divides the screen into equal segments, one per player.
public enum SegmentLayout {
    public struct Segment: Equatable, Sendable {
        public let frame: CGRect
        /// Whether the player sits at the top edge, so their text should be upside down.
        public let facesTop: Bool
    }

    /// Four players get a two-by-two grid. Fewer get strips across the longer side.
    public static func segments(players: Int, in size: CGSize) -> [Segment] {
        let isPortrait = size.height >= size.width
        let columns: Int
        if players == 4 {
            columns = 2
        } else {
            columns = isPortrait ? 1 : players
        }
        let rows = players / columns
        let width = size.width / CGFloat(columns)
        let height = size.height / CGFloat(rows)

        return (0..<players).map { player in
            let row = player / columns
            return Segment(
                frame: CGRect(
                    x: CGFloat(player % columns) * width,
                    y: CGFloat(row) * height,
                    width: width,
                    height: height
                ),
                facesTop: rows > 1 && row == 0
            )
        }
    }
}

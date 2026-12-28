import ReactionCore
import SwiftUI
import UIKit

/// The coloured, tappable screen.
///
/// This is UIKit because timing matters: a display link knows when the frame that changes
/// colour is due on screen, and a touch knows when the finger landed. Both use the same clock.
/// SwiftUI gestures expose neither.
final class ReactionSurface: UIView {
    /// Reports a player's tap and the time it landed.
    var onTap: ((_ player: Int, _ time: TimeInterval) -> Void)?
    /// Reports when the frame showing the changed colour is due on screen.
    var onChange: ((_ time: TimeInterval) -> Void)?
    var onTimeout: (() -> Void)?
    /// Reports that the system took over the screen's touches, as it does when
    /// four or five fingers look like an iPad multitasking gesture.
    var onInterruption: (() -> Void)?

    private let segments: [UIView]
    private var displayLink: CADisplayLink?
    private var delay: TimeInterval = 0
    private var armedAt: TimeInterval?
    private var changedAt: TimeInterval?

    init(players: Int) {
        segments = (0..<players).map { _ in UIView() }
        super.init(frame: .zero)
        backgroundColor = .black
        isMultipleTouchEnabled = true
        for segment in segments {
            segment.isUserInteractionEnabled = false
            addSubview(segment)
        }
        isAccessibilityElement = true
        accessibilityTraits = .allowsDirectInteraction
        accessibilityIdentifier = "surface"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let gap: CGFloat = segments.count > 1 ? 2 : 0
        for (view, segment) in zip(segments, SegmentLayout.segments(players: segments.count, in: bounds.size)) {
            view.frame = segment.frame.insetBy(dx: gap, dy: gap)
        }
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { disarm() }
    }

    func setColour(_ colour: UIColor, player: Int) {
        segments[player].backgroundColor = colour
    }

    /// Changes colour after `delay`, then waits for the timeout.
    func arm(delay: TimeInterval) {
        disarm()
        self.delay = delay
        let link = CADisplayLink(target: self, selector: #selector(frameWillDraw))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func disarm() {
        displayLink?.invalidate()
        displayLink = nil
        armedAt = nil
        changedAt = nil
    }

    @objc private func frameWillDraw(_ link: CADisplayLink) {
        guard let armedAt else {
            armedAt = link.timestamp
            return
        }
        if let changedAt {
            if link.timestamp - changedAt > GameRules.timeout {
                disarm()
                onTimeout?()
            }
        } else if link.targetTimestamp - armedAt >= delay {
            changedAt = link.targetTimestamp
            onChange?(link.targetTimestamp)
        }
    }

    /// Stops three fingers from being taken for the system's undo, copy and paste gestures.
    override var editingInteractionConfiguration: UIEditingInteractionConfiguration { .none }

    // Taps count the moment they land, so nothing that happens to a touch later can undo one.
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let layout = SegmentLayout.segments(players: segments.count, in: bounds.size)
            if let player = layout.firstIndex(where: { $0.frame.contains(location) }) {
                onTap?(player, touch.timestamp)
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {}

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        onInterruption?()
    }
}

struct ReactionSurfaceView: UIViewRepresentable {
    let surface: ReactionSurface

    func makeUIView(context: Context) -> ReactionSurface { surface }
    func updateUIView(_ uiView: ReactionSurface, context: Context) {}
}

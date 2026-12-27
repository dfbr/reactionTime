import Foundation

/// Something fun to measure a reaction time against.
///
/// Keep these clean: no alcohol, drugs, gambling, innuendo or real people,
/// because any of those can raise the App Store age rating or cause a rights problem.
public enum Comparison {
    struct Band {
        /// The band covers times below this, down to the previous band's limit.
        let below: Int
        let lines: [String]
    }

    static let bands: [Band] = [
        Band(below: 130, lines: [
            "Olympic sprinter territory. Please report for a kit inspection.",
            "Did you react, or did you see the future?",
            "A mongoose just asked for your autograph.",
        ]),
        Band(below: 160, lines: [
            "An Olympic sprinter leaving the blocks. Sadly, only with your finger.",
            "Quick enough to get the last slice of pizza every time.",
            "The fly never saw you coming.",
        ]),
        Band(below: 190, lines: [
            "A racing driver when the lights go out.",
            "A table tennis champion, minus the headband.",
            "You could catch toast mid-pop.",
        ]),
        Band(below: 220, lines: [
            "A pro gamer on their third energy bar.",
            "A goalkeeper who guessed the right way.",
            "A squirrel that has just heard a crisp packet.",
        ]),
        Band(below: 250, lines: [
            "Quicker than most people. Mention it at every opportunity.",
            "A dog hearing the word “walk”.",
            "A parent catching a cup before it hits the carpet.",
        ]),
        Band(below: 280, lines: [
            "Perfectly human. Your mum is still proud.",
            "A shopper spotting a new till opening.",
            "A cat would have swatted you by now. Twice.",
        ]),
        Band(below: 320, lines: [
            "Someone who was definitely watching. Mostly.",
            "A meerkat on its day off.",
            "The second person to call dibs.",
        ]),
        Band(below: 370, lines: [
            "Dad, asked who left the lights on.",
            "A penalty taker’s shot would be nearly in the net.",
            "Someone waving back at a person who wasn’t waving at them.",
        ]),
        Band(below: 430, lines: [
            "A baby spotting its mum across the room. Adorable, but slow.",
            "A teenager told that dinner is ready.",
            "You, before the alarm’s second snooze.",
        ]),
        Band(below: 520, lines: [
            "A tortoise with somewhere to be.",
            "A video call where everyone says “no, you go”.",
            "Grandad looking for the glasses on his own head.",
        ]),
        Band(below: 700, lines: [
            "A sleepy sloth. An alert sloth would like a word.",
            "A sat nav recalculating after you ignored it.",
            "A teenager asked to empty the dishwasher.",
        ]),
        Band(below: 1000, lines: [
            "A sloth on a Monday.",
            "A printer deciding whether to cooperate.",
            "Did you pop out to put the kettle on?",
        ]),
        Band(below: .max, lines: [
            "A garden gnome. A focused one, but still.",
            "Continental drift sends its regards.",
            "We nearly sent out a search party.",
        ]),
    ]

    static let falseStartLines = [
        "Olympic sprinters get sent home for that.",
        "The starter’s pistol would like a word.",
        "Bold. Wrong, but bold.",
        "Patience is also a skill. Allegedly.",
    ]

    static let missedLines = [
        "Hello? Anyone there?",
        "The colour changed. You had one job.",
        "A nearby houseplant beat you.",
    ]

    /// A cheeky line for one go. `seed` picks among the lines that fit.
    public static func line(for result: GoResult, seed: Int) -> String {
        switch result {
        case .time(let milliseconds): line(forMilliseconds: milliseconds, seed: seed)
        case .falseStart: pick(falseStartLines, seed)
        case .missed: pick(missedLines, seed)
        }
    }

    public static func line(forMilliseconds milliseconds: Int, seed: Int) -> String {
        let band = bands.first { milliseconds < $0.below } ?? bands[bands.count - 1]
        return pick(band.lines, seed)
    }

    /// Something true about how long that was, worked out from real speeds.
    public static func fact(forMilliseconds milliseconds: Int, seed: Int) -> String {
        let seconds = Double(milliseconds) / 1000
        let facts = [
            // Speed of light over the Earth's equatorial circumference.
            "Light could circle the Earth \(tenths(seconds * 299_792 / 40_075)) times in that time.",
            // Speed of sound in air at 20 °C.
            "Sound travels \(whole(seconds * 343)) metres in that time.",
            // Top speed of the quickest 100 m sprints, about 12.3 m/s.
            "The fastest sprinters cover \(tenths(seconds * 12.3)) metres in that time.",
            // Mean orbital speed of the space station.
            "The International Space Station travels \(tenths(seconds * 7.66)) km in that time.",
            // 70 mph is 31.3 m/s.
            "A car at 70 mph travels \(tenths(seconds * 31.3)) metres in that time.",
        ]
        return pick(facts, seed)
    }

    private static func pick(_ options: [String], _ seed: Int) -> String {
        options[Int(seed.magnitude % UInt(options.count))]
    }

    private static func tenths(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    private static func whole(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }
}

import Foundation

extension Double {
    /// Milliseconds to one decimal place, such as "234.5 ms".
    var asMilliseconds: String {
        "\(formatted(.number.precision(.fractionLength(1)).grouping(.never))) ms"
    }
}

extension Int {
    /// Whole milliseconds, such as "234 ms".
    var asMilliseconds: String {
        "\(formatted(.number.grouping(.never))) ms"
    }
}

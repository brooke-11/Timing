import Foundation

public enum TimeTextFormatter {
    public static func string(seconds: Int) -> String {
        let clamped = max(0, seconds)
        return String(
            format: "%02d:%02d",
            clamped / 60,
            clamped % 60
        )
    }
}

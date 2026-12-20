import Foundation

public enum EggTimerFormatting {
    public static func formatCountdown(_ seconds: TimeInterval) -> String {
        let clamped = max(0, seconds)
        let wholeSeconds = Int(ceil(clamped))
        let minutes = wholeSeconds / 60
        let remainingSeconds = wholeSeconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }

    public static func formatSpokenDuration(_ seconds: TimeInterval) -> String {
        let clamped = max(0, seconds)
        let wholeSeconds = Int(ceil(clamped))
        let minutes = wholeSeconds / 60
        let remainingSeconds = wholeSeconds % 60

        switch (minutes, remainingSeconds) {
        case (0, let secs):
            return secs == 1 ? "1 second" : "\(secs) seconds"
        case (let mins, 0):
            return mins == 1 ? "1 minute" : "\(mins) minutes"
        case (let mins, let secs):
            let minutePart = mins == 1 ? "1 minute" : "\(mins) minutes"
            let secondPart = secs == 1 ? "1 second" : "\(secs) seconds"
            return "\(minutePart) \(secondPart)"
        }
    }
}

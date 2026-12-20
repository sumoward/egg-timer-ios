import Foundation

public enum EggPreset: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case soft
    case medium
    case hard

    public static let iceBathDurationSeconds: TimeInterval = 120
    public static let iceBathTitle = "Ice bath"
    public static let iceBathSubtitle = "Stop cooking and make peeling easier"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .soft:
            return "Soft"
        case .medium:
            return "Medium"
        case .hard:
            return "Hard"
        }
    }

    public var subtitle: String {
        switch self {
        case .soft:
            return "runny & golden"
        case .medium:
            return "jammy centre"
        case .hard:
            return "firm all the way"
        }
    }

    public var durationSeconds: TimeInterval {
        switch self {
        case .soft:
            return 360
        case .medium:
            return 480
        case .hard:
            return 660
        }
    }

    public var durationMinutes: Int {
        Int(durationSeconds / 60)
    }
}

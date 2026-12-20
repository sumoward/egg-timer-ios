import Foundation

public enum EggTimerPhase: String, Codable, Equatable, Hashable, Sendable {
    case cooking
    case iceBath

    public var title: String {
        switch self {
        case .cooking:
            return "Cooking"
        case .iceBath:
            return EggPreset.iceBathTitle
        }
    }
}

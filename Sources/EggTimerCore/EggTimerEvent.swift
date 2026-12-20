import Foundation

public enum EggTimerEvent: Equatable, Hashable, Sendable {
    case none
    case cookingCompleted(preset: EggPreset)
    case iceBathCompleted(preset: EggPreset)
}

import Foundation

public enum EggTimerStatus: String, Codable, Equatable, Hashable, Sendable {
    case idle
    case running
    case paused
    case cookingComplete
    case allDone
}

public struct EggTimerSnapshot: Equatable, Hashable, Codable, Sendable {
    public let preset: EggPreset
    public let phase: EggTimerPhase
    public let status: EggTimerStatus
    public let totalDuration: TimeInterval
    public let remainingSeconds: TimeInterval
    public let deadline: Date?

    public init(
        preset: EggPreset,
        phase: EggTimerPhase,
        status: EggTimerStatus,
        totalDuration: TimeInterval,
        remainingSeconds: TimeInterval,
        deadline: Date?
    ) {
        self.preset = preset
        self.phase = phase
        self.status = status
        self.totalDuration = totalDuration
        self.remainingSeconds = remainingSeconds
        self.deadline = deadline
    }

    public var progress: Double {
        guard totalDuration > 0 else {
            return 0
        }
        switch status {
        case .idle:
            return 0
        case .cookingComplete, .allDone:
            return 1
        case .running, .paused:
            let elapsed = totalDuration - remainingSeconds
            return min(1, max(0, elapsed / totalDuration))
        }
    }

    public var formattedRemaining: String {
        EggTimerFormatting.formatCountdown(remainingSeconds)
    }

    public var spokenRemaining: String {
        EggTimerFormatting.formatSpokenDuration(remainingSeconds)
    }

    public var canStartIceBath: Bool {
        status == .cookingComplete
    }

    public var isActive: Bool {
        status == .running || status == .paused
    }
}

import Foundation

public struct EggTimerEngine: Codable, Equatable, Sendable {
    public private(set) var preset: EggPreset
    public private(set) var phase: EggTimerPhase
    public private(set) var status: EggTimerStatus
    public private(set) var totalDuration: TimeInterval
    public private(set) var deadline: Date?
    private var pausedRemaining: TimeInterval?

    public init(preset: EggPreset = .soft) {
        self.preset = preset
        self.phase = .cooking
        self.status = .idle
        self.totalDuration = preset.durationSeconds
        self.deadline = nil
        self.pausedRemaining = nil
    }

    @discardableResult
    public mutating func selectPreset(_ newPreset: EggPreset) -> Bool {
        guard !isActive else {
            return false
        }
        preset = newPreset
        phase = .cooking
        status = .idle
        totalDuration = newPreset.durationSeconds
        deadline = nil
        pausedRemaining = nil
        return true
    }

    @discardableResult
    public mutating func startCooking(now: Date = Date()) -> Bool {
        guard !isActive else {
            return false
        }
        phase = .cooking
        status = .running
        totalDuration = preset.durationSeconds
        deadline = now.addingTimeInterval(preset.durationSeconds)
        pausedRemaining = nil
        return true
    }

    @discardableResult
    public mutating func pause(now: Date = Date()) -> Bool {
        guard status == .running, let currentDeadline = deadline else {
            return false
        }
        let remaining = currentDeadline.timeIntervalSince(now)
        if remaining <= 0 {
            _ = tick(now: now)
            return false
        }
        pausedRemaining = remaining
        deadline = nil
        status = .paused
        return true
    }

    @discardableResult
    public mutating func resume(now: Date = Date()) -> Bool {
        guard status == .paused, let remaining = pausedRemaining, remaining > 0 else {
            return false
        }
        deadline = now.addingTimeInterval(remaining)
        pausedRemaining = nil
        status = .running
        return true
    }

    @discardableResult
    public mutating func startIceBath(now: Date = Date()) -> Bool {
        guard status == .cookingComplete else {
            return false
        }
        phase = .iceBath
        status = .running
        totalDuration = EggPreset.iceBathDurationSeconds
        deadline = now.addingTimeInterval(EggPreset.iceBathDurationSeconds)
        pausedRemaining = nil
        return true
    }

    public mutating func reset() {
        phase = .cooking
        status = .idle
        totalDuration = preset.durationSeconds
        deadline = nil
        pausedRemaining = nil
    }

    @discardableResult
    public mutating func tick(now: Date = Date()) -> EggTimerEvent {
        guard status == .running, let currentDeadline = deadline else {
            return .none
        }
        guard currentDeadline.timeIntervalSince(now) <= 0 else {
            return .none
        }

        deadline = nil
        pausedRemaining = nil

        switch phase {
        case .cooking:
            // Cooking completion never auto-starts the ice bath; the user must start it explicitly.
            status = .cookingComplete
            return .cookingCompleted(preset: preset)
        case .iceBath:
            status = .allDone
            return .iceBathCompleted(preset: preset)
        }
    }

    public func remainingSeconds(at now: Date = Date()) -> TimeInterval {
        switch status {
        case .idle:
            return preset.durationSeconds
        case .running:
            guard let currentDeadline = deadline else {
                return 0
            }
            return max(0, currentDeadline.timeIntervalSince(now))
        case .paused:
            return max(0, pausedRemaining ?? 0)
        case .cookingComplete, .allDone:
            return 0
        }
    }

    public func snapshot(at now: Date = Date()) -> EggTimerSnapshot {
        EggTimerSnapshot(
            preset: preset,
            phase: phase,
            status: status,
            totalDuration: totalDuration,
            remainingSeconds: remainingSeconds(at: now),
            deadline: deadline
        )
    }

    private var isActive: Bool {
        status == .running || status == .paused
    }
}

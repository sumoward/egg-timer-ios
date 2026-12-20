import EggTimerCore
import Foundation

@MainActor
final class TimerViewModel: ObservableObject {
    @Published private(set) var snapshot: EggTimerSnapshot
    @Published private(set) var notificationPermissionDenied = false

    private var engine: EggTimerEngine
    private let notifications: NotificationScheduling
    private let feedback: FeedbackProviding
    private var tickerTask: Task<Void, Never>?

    init(
        engine: EggTimerEngine = EggTimerEngine(),
        notifications: NotificationScheduling = LocalNotificationManager(),
        feedback: FeedbackProviding = FeedbackManager()
    ) {
        self.engine = engine
        self.notifications = notifications
        self.feedback = feedback
        self.snapshot = engine.snapshot(at: Date())
    }

    deinit {
        tickerTask?.cancel()
    }

    func selectPreset(_ preset: EggPreset) {
        guard engine.selectPreset(preset) else {
            return
        }
        feedback.playSelectionTap()
        refreshSnapshot()
    }

    func startCooking() {
        let now = Date()
        guard engine.startCooking(now: now) else {
            return
        }
        feedback.playSelectionTap()
        refreshSnapshot(at: now)
        startTicker()
        scheduleNotificationForCurrentDeadline()
    }

    func pause() {
        let now = Date()
        let paused = engine.pause(now: now)
        notifications.cancelPending()
        stopTicker()
        if paused {
            feedback.playSelectionTap()
        }
        refreshSnapshot(at: now)
    }

    func resume() {
        let now = Date()
        guard engine.resume(now: now) else {
            return
        }
        feedback.playSelectionTap()
        refreshSnapshot(at: now)
        startTicker()
        scheduleNotificationForCurrentDeadline()
    }

    func startIceBath() {
        let now = Date()
        guard engine.startIceBath(now: now) else {
            return
        }
        feedback.playSelectionTap()
        refreshSnapshot(at: now)
        startTicker()
        scheduleNotificationForCurrentDeadline()
    }

    func reset() {
        notifications.cancelPending()
        stopTicker()
        engine.reset()
        feedback.playSelectionTap()
        refreshSnapshot()
    }

    func handleSceneBecameActive() {
        reconcileTick(at: Date())
    }

    private func startTicker() {
        stopTicker()
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled else {
                    break
                }
                self?.reconcileTick(at: Date())
            }
        }
    }

    private func stopTicker() {
        tickerTask?.cancel()
        tickerTask = nil
    }

    private func reconcileTick(at now: Date) {
        let event = engine.tick(now: now)
        refreshSnapshot(at: now)

        switch event {
        case .none:
            break
        case .cookingCompleted, .iceBathCompleted:
            stopTicker()
            notifications.cancelPending()
            feedback.playPhaseComplete()
        }
    }

    private func refreshSnapshot(at now: Date = Date()) {
        snapshot = engine.snapshot(at: now)
    }

    private func scheduleNotificationForCurrentDeadline() {
        guard let deadline = engine.deadline else {
            return
        }
        let phase = engine.phase
        let preset = engine.preset
        Task { [weak self] in
            guard let self else {
                return
            }
            let granted = await self.notifications.requestAuthorizationIfNeeded()
            self.notificationPermissionDenied = !granted
            if granted {
                await self.notifications.scheduleCompletion(
                    for: phase,
                    preset: preset,
                    deadline: deadline
                )
            }
        }
    }
}

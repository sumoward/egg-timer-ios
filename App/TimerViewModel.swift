import EggTimerCore
import Foundation

@MainActor
final class TimerViewModel: ObservableObject {
    @Published private(set) var snapshot: EggTimerSnapshot
    @Published private(set) var notificationPermissionDenied = false

    private var engine: EggTimerEngine
    private let store: TimerStateStoring
    private let notifications: NotificationScheduling
    private let feedback: FeedbackProviding
    private var tickerTask: Task<Void, Never>?

    init(
        engine: EggTimerEngine? = nil,
        store: TimerStateStoring? = nil,
        notifications: NotificationScheduling? = nil,
        feedback: FeedbackProviding? = nil
    ) {
        let resolvedStore = store ?? UserDefaultsTimerStore()
        let resolvedNotifications = notifications ?? LocalNotificationManager()
        let resolvedFeedback = feedback ?? FeedbackManager()
        self.store = resolvedStore
        self.notifications = resolvedNotifications
        self.feedback = resolvedFeedback

        var initialEngine = engine ?? resolvedStore.load() ?? EggTimerEngine()
        let now = Date()
        let launchEvent = initialEngine.tick(now: now)
        self.engine = initialEngine
        self.snapshot = initialEngine.snapshot(at: now)

        if launchEvent != .none {
            resolvedStore.save(initialEngine)
            resolvedNotifications.cancelPending()
        } else if initialEngine.status == .running {
            startTicker()
            scheduleNotificationForCurrentDeadline()
        }
    }

    deinit {
        tickerTask?.cancel()
    }

    func selectPreset(_ preset: EggPreset) {
        guard engine.selectPreset(preset) else {
            return
        }
        store.save(engine)
        feedback.playSelectionTap()
        refreshSnapshot()
    }

    func startCooking() {
        let now = Date()
        guard engine.startCooking(now: now) else {
            return
        }
        store.save(engine)
        feedback.playSelectionTap()
        refreshSnapshot(at: now)
        startTicker()
        scheduleNotificationForCurrentDeadline()
    }

    func pause() {
        let now = Date()
        let paused = engine.pause(now: now)
        store.save(engine)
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
        store.save(engine)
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
        store.save(engine)
        feedback.playSelectionTap()
        refreshSnapshot(at: now)
        startTicker()
        scheduleNotificationForCurrentDeadline()
    }

    func reset() {
        notifications.cancelPending()
        stopTicker()
        engine.reset()
        store.save(engine)
        feedback.playSelectionTap()
        refreshSnapshot()
    }

    func handleSceneBecameActive() {
        reconcileTick(at: Date(), playCompletionFeedback: false)
        if engine.status == .running {
            startTicker()
            scheduleNotificationForCurrentDeadline()
        }
    }

    func handleSceneDidLeaveActive() {
        stopTicker()
    }

    private func startTicker() {
        stopTicker()
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled else {
                    break
                }
                self?.reconcileTick(at: Date(), playCompletionFeedback: true)
            }
        }
    }

    private func stopTicker() {
        tickerTask?.cancel()
        tickerTask = nil
    }

    private func reconcileTick(at now: Date, playCompletionFeedback: Bool) {
        let event = engine.tick(now: now)
        refreshSnapshot(at: now)

        switch event {
        case .none:
            break
        case .cookingCompleted, .iceBathCompleted:
            store.save(engine)
            stopTicker()
            notifications.cancelPending()
            if playCompletionFeedback {
                feedback.playPhaseComplete()
            }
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

import EggTimerCore
import Foundation
import UserNotifications

@MainActor
protocol NotificationScheduling: AnyObject {
    func requestAuthorizationIfNeeded() async -> Bool
    func scheduleCompletion(for phase: EggTimerPhase, preset: EggPreset, deadline: Date) async
    func cancelPending()
}

@MainActor
final class LocalNotificationManager: NSObject, NotificationScheduling {
    private static let notificationIdentifier = "com.sumoward.eggtimer.completion"
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        super.init()
        self.center.delegate = self
    }

    func requestAuthorizationIfNeeded() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound])
            } catch {
                return false
            }
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    func scheduleCompletion(for phase: EggTimerPhase, preset: EggPreset, deadline: Date) async {
        cancelPending()

        let interval = deadline.timeIntervalSinceNow
        guard interval > 0 else {
            return
        }

        let content = UNMutableNotificationContent()
        content.sound = .default

        switch phase {
        case .cooking:
            content.title = "Cooking complete"
            content.body = "\(preset.title) egg (\(preset.subtitle)) is done. Start the 2-minute ice bath when ready."
        case .iceBath:
            content.title = "Ice bath complete"
            content.body = "Your \(preset.title.lowercased()) egg is cooled and ready to peel."
        }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(1, interval),
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: Self.notificationIdentifier,
            content: content,
            trigger: trigger
        )

        try? await center.add(request)
    }

    func cancelPending() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.notificationIdentifier])
    }
}

extension LocalNotificationManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

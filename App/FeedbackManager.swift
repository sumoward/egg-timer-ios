import AudioToolbox
import UIKit

@MainActor
protocol FeedbackProviding: AnyObject {
    func playSelectionTap()
    func playPhaseComplete()
}

@MainActor
final class FeedbackManager: FeedbackProviding {
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let notificationGenerator = UINotificationFeedbackGenerator()

    func playSelectionTap() {
        impactGenerator.prepare()
        impactGenerator.impactOccurred()
    }

    func playPhaseComplete() {
        notificationGenerator.prepare()
        notificationGenerator.notificationOccurred(.success)
        AudioServicesPlaySystemSound(1005)
    }
}

import EggTimerCore
import Foundation

protocol TimerStateStoring: AnyObject {
    func load() -> EggTimerEngine?
    func save(_ engine: EggTimerEngine)
}

final class UserDefaultsTimerStore: TimerStateStoring {
    private static let storageKey = "com.sumoward.eggtimer.engineState"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> EggTimerEngine? {
        guard let data = defaults.data(forKey: Self.storageKey) else {
            return nil
        }
        return try? JSONDecoder().decode(EggTimerEngine.self, from: data)
    }

    func save(_ engine: EggTimerEngine) {
        guard let data = try? JSONEncoder().encode(engine) else {
            return
        }
        defaults.set(data, forKey: Self.storageKey)
    }
}

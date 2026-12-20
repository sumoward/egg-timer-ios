# Topics and Structure

`Package.swift` defines the portable `EggTimerCore` package. `Sources/EggTimerCore/` contains the presets, `EggTimerEngine`, events, phase/state models and display formatting; `Tests/EggTimerCoreTests/` tests that layer without UIKit.

In `App/`, `ContentView.swift` renders the SwiftUI controls. `TimerViewModel.swift` drives the core and responds to scene changes. `TimerStateStore.swift` serializes the engine to UserDefaults, `LocalNotificationManager.swift` schedules iOS alerts, and `FeedbackManager.swift` handles foreground sound and haptics. `project.yml` generates the app project and references the checked-in `App/Info.plist`.

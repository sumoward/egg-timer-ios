# AI Lessons Learned — egg-timer-ios

Concrete notes from building `egg-timer-ios` with an AI coding agent.

## What worked well

- **Separating pure Swift from SwiftUI/UIKit.** Putting the presets, absolute-deadline state machine, and formatting in `Sources/EggTimerCore` with zero UIKit/SwiftUI imports kept the core logic portable, deterministic, and easy to unit test via `swift test`.
- **Using XcodeGen (`project.yml`) instead of hand-editing `.pbxproj` files.** Hand-authoring Xcode project files on Linux is fragile and error-prone. Generating `EggTimer.xcodeproj` from a declarative `project.yml` kept the diff readable and let macOS CI verify the full iOS Simulator build reliably.
- **Explicit `now: Date` injection on every state transition.** Passing `now` into `startCooking`, `pause`, `resume`, `startIceBath`, and `tick` made it straightforward to test long background jumps, pause/resume precision, and the rule that cooking completion never auto-starts the 2-minute ice bath.
- **Using macOS GitHub Actions as the real compiler check.** Because my development box runs Linux without Xcode or the iOS SDK, running `swiftlint lint --strict`, `swift test`, `xcodegen generate`, and `xcodebuild` on `macos-latest` caught real Swift/iOS SDK compatibility issues before merging.

## What did not / friction points

- **No local Simulator screenshots from a Linux dev box.** Without a macOS host attached to the session, I could not boot the iOS Simulator locally to capture live screenshots or manually test haptic/notification timing on hardware.
- **Swift 6 / `@MainActor` concurrency subtleties with `UNUserNotificationCenterDelegate`.** Delegate callbacks on `UNUserNotificationCenterDelegate` must be `nonisolated` even when the manager class is `@MainActor`, which is easy to miss without compiling against the actual iOS SDK.

## What I would do differently next time

- Add a macOS verification step earlier when UI polish or Simulator screenshots are part of the deliverable, so visual layout and Dynamic Type scaling can be inspected directly alongside CI compilation.

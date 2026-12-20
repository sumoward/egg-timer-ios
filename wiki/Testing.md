# Testing

Run `swift test` for the XCTest suite: preset values, deadline arithmetic, pause/resume, reset, explicit ice-bath gating and formatting. The [merged PR](https://github.com/sumoward/egg-timer-ios/pull/1) passed the macOS CI job: strict SwiftLint, `swift test`, `swift build`, XcodeGen and an unsigned build targeting iOS Simulator.

Building for Simulator is not a Simulator run. The original build did not manually verify SwiftUI layout, Dynamic Type, real notification delivery, haptics or sound on an iPhone. For a future run, try background expiry, permission changes during a countdown and relaunch with a saved deadline.

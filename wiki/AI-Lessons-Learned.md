# AI Lessons Learned — Egg, exactly — iOS

## An iOS build, not a Linux core build, checks the app target

[Devin Review on PR #1](https://github.com/sumoward/egg-timer-ios/pull/1) caught a SwiftLint type-body length violation and an XcodeGen configuration that could overwrite app settings. The agent split the controls into smaller views and pointed `INFOPLIST_FILE` at the checked-in plist. A follow-up commit moved default dependency construction inside the `@MainActor` initializer. The final macOS lint, test, package and Simulator-target build job passed.

## A deadline alone does not make background alerts reliable

The same review found lost timers on relaunch and missing alerts when notification permission was re-enabled mid-run. The fixes persist a Codable engine in UserDefaults and re-sync a running notification when the scene becomes active. The agent also stopped the foreground ticker when inactive and suppressed replay of a completion chime on return after background expiry. Injecting `Date` into the core makes time jumps testable; it does not establish delivery, audio or haptics on physical iOS hardware.

# egg, exactly. — iOS

A native Swift and SwiftUI iOS egg timer from my *egg, exactly.* series. It targets iOS 17+ with a pure-Swift core package (`EggTimerCore`) for the timer state machine and a SwiftUI app (`App/`) with local notifications, haptics, and system sound alerts.

## Presets

All timings assume **large, fridge-cold eggs** lowered directly into **gently boiling water**:

| Preset | Duration | Result |
| --- | --- | --- |
| **Soft** | 6 min (360 s) | runny & golden |
| **Medium** | 8 min (480 s) | jammy centre |
| **Hard** | 11 min (660 s) | firm all the way |
| **Ice bath** | 2 min (120 s) | started separately after cooking completes |

The 2-minute ice bath never auto-starts when cooking finishes — I wait for the user to move the egg into cold water and explicitly tap **Start 2-min ice bath**.

## How timing works

`EggTimerEngine` tracks an absolute `Date` deadline whenever a timer is running rather than decrementing a counter on each tick. If iOS suspends the app in the background, returning to the foreground reconciles against the stored deadline with no timer drift, and `UNUserNotificationCenter` delivers a local notification at the deadline if notifications are allowed. Pausing captures the exact remaining interval and sets a fresh deadline on resume.

## Project structure

- `Package.swift` — Swift Package manifest for `EggTimerCore`
- `Sources/EggTimerCore/` — pure-Swift presets, state machine (`EggTimerEngine`), snapshot/event types, and countdown/VoiceOver formatting
- `Tests/EggTimerCoreTests/` — `XCTest` suite covering presets, deadline math, pause/resume, explicit ice-bath gating, and formatting
- `App/` — SwiftUI iOS 17+ app (`EggTimerApp`, `ContentView`, `TimerViewModel`, `LocalNotificationManager`, `FeedbackManager`, `EggVisualView`, `Theme`)
- `project.yml` — [XcodeGen](https://github.com/yonaskolb/XcodeGen) specification that generates `EggTimer.xcodeproj`

## Build and run

### Run core unit tests (macOS or Linux with Swift 5.9+)

```bash
swift test
```

### Build and run the iOS app (macOS required)

Requirements: macOS with Xcode 15+ (iOS 17 SDK) and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
xcodegen generate
open EggTimer.xcodeproj
```

Select the **EggTimer** scheme and an iOS 17+ Simulator (or a connected iPhone), then press **Run** (`Cmd+R`).

To verify the Simulator build from the command line without code signing:

```bash
xcodebuild \
  -project EggTimer.xcodeproj \
  -scheme EggTimer \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Platform limitations

- **Not on the App Store:** I have not published this app to the Apple App Store. You need macOS and Xcode to build it from source.
- **Physical device signing:** Installing on a real iPhone requires signing with your own Apple ID (free personal teams expire after 7 days) or a paid Apple Developer account.
- **Background alerts:** Completion alerts while the app is backgrounded rely on iOS local notifications (`UNUserNotificationCenter`). If you deny notification permission, the timer still reconciles accurately on return to the foreground, but iOS will not chime in the background.
- **No Live Activities yet:** Lock Screen Live Activities and Dynamic Island support are not implemented in this version.

## Documentation

- Wiki: https://github.com/sumoward/egg-timer-ios/wiki
- AI lessons learned: https://github.com/sumoward/egg-timer-ios/wiki/AI-Lessons-Learned

Seed pages for the wiki are kept in [`wiki/`](wiki/) in this repository until they are published to the GitHub wiki.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Participation is covered by [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Accessibility notes are in [ACCESSIBILITY.md](ACCESSIBILITY.md). For security issues, see [SECURITY.md](SECURITY.md).

## Licence

MIT — see [LICENSE](LICENSE).

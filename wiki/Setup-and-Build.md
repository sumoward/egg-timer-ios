# Setup and Build

Use macOS with Xcode 15+ and XcodeGen for the app. The pure Swift package can be checked separately on Linux or macOS with Swift 5.9+.

```sh
swift test
swift build
xcodegen generate
open EggTimer.xcodeproj
```

Choose the **EggTimer** scheme and an iOS 17+ Simulator, or a device with a configured signing team. For a compilation-only check, use:

```sh
xcodebuild -project EggTimer.xcodeproj -scheme EggTimer -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

This builds from source; the project is not on the App Store.

import SwiftUI

@main
struct EggTimerApp: App {
    @StateObject private var viewModel = TimerViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        viewModel.handleSceneBecameActive()
                    } else {
                        viewModel.handleSceneDidLeaveActive()
                    }
                }
        }
    }
}

import SwiftUI

@main
struct TVRemoteApp: App {
    @StateObject private var model = AppModel()

    init() {
        AppAnalytics.start()
        ReviewPolicy.registerLaunch()
    }
    @Environment(\.scenePhase) private var scenePhase
    @State private var wasInBackground = false

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .preferredColorScheme(.dark)
                .tint(Neon.cyan)
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                if wasInBackground {
                    // Coming back from the background is a new visit: the app usually
                    // stays in memory, so cold launches alone would almost never count.
                    wasInBackground = false
                    ReviewPolicy.registerLaunch()
                    model.startNewSession()
                }
                model.reconnectIfNeeded()
            case .background:
                wasInBackground = true
                model.disconnect()
            default: break
            }
        }
    }
}

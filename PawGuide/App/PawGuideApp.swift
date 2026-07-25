import SwiftUI

@main
struct PawGuideApp: App {
    @State private var appState = AppState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootView()
                    .environment(appState)
                    .onOpenURL { url in
                        appState.handleDeepLink(url)
                    }

                if showSplash {
                    // Transparent overlay animation — hard cut when done, no fade.
                    SplashView {
                        showSplash = false
                    }
                    .zIndex(1)
                }
            }
        }
    }
}

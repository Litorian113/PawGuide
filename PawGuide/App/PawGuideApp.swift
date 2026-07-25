import SwiftUI

@main
struct PawGuideApp: App {
    @State private var appState = AppState()
    @State private var showSplash = true

    init() {
        // Tab bar in the studio-gray look: warm gray, thin light top
        // hairline, orange selection — consistent on every tab.
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.40, green: 0.385, blue: 0.37, alpha: 1)
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.22)

        let accent = UIColor(named: "AccentColor") ?? .systemOrange
        for itemAppearance in [
            appearance.stackedLayoutAppearance,
            appearance.inlineLayoutAppearance,
            appearance.compactInlineLayoutAppearance,
        ] {
            itemAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.55)
            itemAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.white.withAlphaComponent(0.55),
            ]
            itemAppearance.selected.iconColor = accent
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: accent]
        }

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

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

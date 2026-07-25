import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Book", systemImage: "calendar.badge.plus")
                }
                .tag(AppState.Tab.home)

            ChatView()
                .tabItem {
                    Label("Mira", systemImage: "pawprint.fill")
                }
                .tag(AppState.Tab.chat)

            ScannerView()
                .tabItem {
                    Label("Scan", systemImage: "qrcode.viewfinder")
                }
                .tag(AppState.Tab.scan)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                .tag(AppState.Tab.profile)
        }
        .fullScreenCover(item: $appState.guidance) { session in
            GuidanceView(session: session)
        }
    }
}

#Preview {
    RootView()
        .environment(AppState())
}

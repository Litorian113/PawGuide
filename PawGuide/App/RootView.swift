import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label(tr("tab.book"), systemImage: "calendar.badge.plus")
                }
                .tag(AppState.Tab.home)

            ChatView()
                .tabItem {
                    Label(tr("tab.mira"), systemImage: "pawprint.fill")
                }
                .tag(AppState.Tab.chat)

            ScannerView()
                .tabItem {
                    Label(tr("tab.scan"), systemImage: "qrcode.viewfinder")
                }
                .tag(AppState.Tab.scan)

            ProfileView()
                .tabItem {
                    Label(tr("tab.profile"), systemImage: "person.crop.circle")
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

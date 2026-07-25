import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        Group {
            switch appState.selectedTab {
            case .home:
                HomeView()
            case .chat:
                ChatView()
            case .scan:
                ScannerView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !appState.isTabBarHidden {
                PawTabBar(selection: $appState.selectedTab, isConnected: appState.isConnected)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: appState.isTabBarHidden)
        .fullScreenCover(item: $appState.guidance) { session in
            GuidanceView(session: session)
        }
    }
}

/// Instagram-style tab bar: two regular tabs with a raised, prominent
/// center button that opens the Mira chat.
private struct PawTabBar: View {
    @Binding var selection: AppState.Tab
    let isConnected: Bool

    var body: some View {
        HStack {
            tabButton(.home, icon: "calendar.badge.plus", label: "Book")
                .frame(maxWidth: .infinity)

            centerButton
                .frame(maxWidth: .infinity)

            tabButton(.scan, icon: "qrcode.viewfinder", label: "Scan")
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(.bar)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private var centerButton: some View {
        Button {
            selection = .chat
        } label: {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.accentColor, .accentColor.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: .accentColor.opacity(0.35), radius: 8, y: 4)

                Image(systemName: "pawprint.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)

                if isConnected {
                    Circle()
                        .fill(.green)
                        .frame(width: 14, height: 14)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                        .offset(x: 2, y: -2)
                }
            }
            .scaleEffect(selection == .chat ? 1.06 : 1)
            .animation(.spring(duration: 0.25), value: selection)
        }
        .offset(y: -14)
        .accessibilityLabel("Talk to Mira")
    }

    private func tabButton(_ tab: AppState.Tab, icon: String, label: String) -> some View {
        Button {
            selection = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.title3)
                Text(label)
                    .font(.caption2)
            }
            .foregroundStyle(selection == tab ? Color.accentColor : .secondary)
        }
    }
}

#Preview {
    RootView()
        .environment(AppState())
}

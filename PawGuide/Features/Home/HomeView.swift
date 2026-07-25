import SwiftUI

/// Landing page in the product-showcase style of the reference design:
/// studio-gray backdrop, big Mira hero render, gallery dots, glass stat
/// chips and a pill-shaped orange CTA. The hero image slot picks up the
/// "MiraHero" asset automatically once it exists (3D render pending).
struct HomeView: View {
    @Environment(AppState.self) private var appState
    @State private var path: [BookingStep] = []
    @State private var draft = BookingDraft()
    @State private var heroPage = 0

    /// Gallery asset names — drop renders with these names into
    /// Assets.xcassets and the pager lights up automatically.
    private let heroAssets = ["MiraHero", "MiraHero2", "MiraHero3"]

    private var availableHeroAssets: [String] {
        let found = heroAssets.filter { UIImage(named: $0) != nil }
        return found.isEmpty ? ["placeholder"] : found
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PawTheme.backdrop
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        topBar
                        heroPager
                        infoSection

                        if let booking = appState.upcomingBooking {
                            upcomingCard(booking)
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
                }
                .scrollIndicators(.hidden)
            }
            .safeAreaInset(edge: .bottom) {
                ctaBar
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: BookingStep.self) { step in
                BookingStepView(step: step, draft: draft, path: $path)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Image("PawGuideIcon")
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()

            Button {
                appState.selectedTab = .scan
            } label: {
                Image(systemName: "qrcode.viewfinder")
                    .font(.title3)
                    .foregroundStyle(PawTheme.ink)
                    .frame(width: 40, height: 40)
            }
        }
    }

    // MARK: - Hero

    private var heroPager: some View {
        VStack(spacing: 14) {
            TabView(selection: $heroPage) {
                ForEach(Array(availableHeroAssets.enumerated()), id: \.offset) { index, asset in
                    heroImage(asset)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 330)

            // Gallery dots (reference style: active = orange pill)
            HStack(spacing: 6) {
                ForEach(0..<max(availableHeroAssets.count, 3), id: \.self) { index in
                    Capsule()
                        .fill(index == heroPage ? Color.accentColor : Color.white.opacity(0.4))
                        .frame(width: index == heroPage ? 20 : 7, height: 7)
                        .animation(.spring(duration: 0.3), value: heroPage)
                }
            }
        }
    }

    @ViewBuilder
    private func heroImage(_ asset: String) -> some View {
        if asset == "placeholder" {
            // Placeholder until the 3D renders land in Assets.xcassets.
            VStack(spacing: 16) {
                Image(systemName: "dog.fill")
                    .font(.system(size: 130))
                    .foregroundStyle(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.3), radius: 30, y: 24)
                Text("3D render coming soon")
                    .font(.caption2)
                    .foregroundStyle(PawTheme.inkTertiary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            // Render floating over a soft elliptical ground shadow,
            // like the product shots in the reference design.
            // Renders are trimmed to ~2% bottom margin; bottom-aligning the
            // stack keeps the paw line identical on all three slides, with
            // a slightly angled contact shadow matching the dog's stance.
            ZStack(alignment: .bottom) {
                Ellipse()
                    .fill(Color.black.opacity(0.34))
                    .frame(width: 260, height: 24)
                    .blur(radius: 10)
                    .rotationEffect(.degrees(-7))
                    .offset(y: -2)

                Image(asset)
                    .resizable()
                    .scaledToFit()
                    .shadow(color: .black.opacity(0.12), radius: 20, y: 12)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mira")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(PawTheme.ink)
                    Text(tr("home.subtitle"))
                        .font(.subheadline)
                        .foregroundStyle(PawTheme.inkSecondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("HGH")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(PawTheme.ink)
                    Text("Terminal 4")
                        .font(.caption)
                        .foregroundStyle(PawTheme.inkSecondary)
                }
            }

            Text(tr("home.desc"))
                .font(.subheadline)
                .foregroundStyle(PawTheme.inkSecondary)
                .lineSpacing(3)

            HStack(spacing: 10) {
                statChip(icon: "battery.75percent", value: "87%", label: tr("conn.battery"))
                statChip(icon: "figure.walk", value: "4 km/h", label: tr("home.pace"))
                statChip(icon: "globe", value: "EN·中文", label: tr("prof.language"))
            }
        }
    }

    private func statChip(icon: String, value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.footnote)
                .foregroundStyle(Color.accentColor)
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(PawTheme.ink)
            Text(label)
                .font(.caption2)
                .foregroundStyle(PawTheme.inkTertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(corner: 18, padding: 12)
    }

    // MARK: - Upcoming booking

    private func upcomingCard(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(tr("home.upcoming"), systemImage: "pawprint.fill")
                    .font(.caption.bold())
                    .foregroundStyle(Color.accentColor)
                Spacer()
                Text(booking.code)
                    .font(.caption.monospaced())
                    .foregroundStyle(PawTheme.inkSecondary)
            }
            Text(tr("home.waiting"))
                .font(.headline)
                .foregroundStyle(PawTheme.ink)
            Text("\(booking.meetingPoint) · \(booking.date.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(PawTheme.inkSecondary)

            HStack {
                Spacer()
                Button(tr("home.cancel"), role: .destructive) {
                    appState.cancelBooking(booking)
                }
                .font(.caption)
                .tint(.white)
            }
        }
        .glassCard()
    }

    // MARK: - Bottom CTA (reference style: square glass button + orange pill)

    private var ctaBar: some View {
        HStack(spacing: 14) {
            Button {
                appState.selectedTab = .chat
            } label: {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.title3)
                    .foregroundStyle(PawTheme.ink)
                    .frame(width: 58, height: 58)
                    .background(.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white.opacity(0.16), lineWidth: 1)
                    )
            }

            Button {
                draft = BookingDraft()
                path = [.airport]
            } label: {
                HStack(spacing: 10) {
                    Text(tr("home.bookCTA"))
                        .font(.body.weight(.semibold))
                    Image(systemName: "chevron.right.2")
                        .font(.subheadline)
                        .opacity(0.7)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 20))
                .shadow(color: Color.accentColor.opacity(0.4), radius: 14, y: 6)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
        .padding(.bottom, 22)
    }
}

#Preview {
    HomeView()
        .environment(AppState())
}

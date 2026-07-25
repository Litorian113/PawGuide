import SwiftUI

/// Main landing tab: booking-first. Shows the upcoming booking (if any),
/// a big "Book Mira" call to action, and a shortcut to the on-site scan flow.
struct HomeView: View {
    @Environment(AppState.self) private var appState
    @State private var path: [BookingStep] = []
    @State private var draft = BookingDraft()

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    if let booking = appState.upcomingBooking {
                        UpcomingBookingCard(booking: booking) {
                            appState.cancelBooking(booking)
                        }
                    }

                    bookCard
                    scanCard
                    howItWorks
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("PawGuide")
            .toolbarBackground(.visible, for: .tabBar)
            .navigationDestination(for: BookingStep.self) { step in
                BookingStepView(step: step, draft: draft, path: $path)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            MiraAvatar(size: 76)
                .overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 2))

            Text(tr("home.hero.title"))
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text(tr("home.hero.sub"))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(LinearGradient.paw, in: RoundedRectangle(cornerRadius: 24))
    }

    private var bookCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(tr("home.plan"), systemImage: "calendar")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(tr("home.bookTitle"))
                .font(.title3)
                .fontWeight(.semibold)

            Text(tr("home.bookText"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            PrimaryButton(title: tr("home.bookCTA"), systemImage: "pawprint.fill") {
                draft = BookingDraft()
                path = [.airport]
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var scanCard: some View {
        Button {
            appState.selectedTab = .scan
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.title)
                    .foregroundStyle(Color.accentColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(tr("home.scanTitle"))
                        .font(.headline)
                    Text(tr("home.scanText"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(tr("home.how"))
                .font(.headline)

            howItWorksRow(number: 1, title: tr("home.step1t"), detail: tr("home.step1d"))
            howItWorksRow(number: 2, title: tr("home.step2t"), detail: tr("home.step2d"))
            howItWorksRow(number: 3, title: tr("home.step3t"), detail: tr("home.step3d"))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func howItWorksRow(number: Int, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color.accentColor, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct UpcomingBookingCard: View {
    let booking: Booking
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(tr("home.upcoming"), systemImage: "pawprint.fill")
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                Spacer()
                StatusBadge(text: tr("home.confirmed"), systemImage: "checkmark.circle.fill")
            }

            Text(tr("home.waiting"))
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(booking.airport.city) · \(booking.terminal)")
                Text(booking.date.formatted(date: .abbreviated, time: .shortened))
                Text(booking.meetingPoint)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack {
                Text("\(tr("home.code")) \(booking.code)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(tr("home.cancel"), role: .destructive, action: onCancel)
                    .font(.caption)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.accentColor.opacity(0.4), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView()
        .environment(AppState())
}

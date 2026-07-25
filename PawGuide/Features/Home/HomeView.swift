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
            .navigationDestination(for: BookingStep.self) { step in
                BookingStepView(step: step, draft: draft, path: $path)
            }
        }
        .onChange(of: path) { _, newPath in
            appState.isTabBarHidden = !newPath.isEmpty
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            MiraAvatar(size: 76)
                .overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 2))

            Text("Wherever you feel lost,\nMira guides the way.")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text("Your robot guide dog at the airport")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(LinearGradient.paw, in: RoundedRectangle(cornerRadius: 24))
    }

    private var bookCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Plan ahead", systemImage: "calendar")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Book Mira before you arrive")
                .font(.title3)
                .fontWeight(.semibold)

            Text("Choose your airport, arrival time and meeting point. Mira will be waiting for you.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            PrimaryButton(title: "Book Mira", systemImage: "pawprint.fill") {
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
                    Text("Already at the airport?")
                        .font(.headline)
                    Text("Scan the QR code on an available Mira to connect on the spot.")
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
            Text("How it works")
                .font(.headline)

            howItWorksRow(number: 1, title: "Book or scan", detail: "Reserve Mira in advance or scan a robot at the airport.")
            howItWorksRow(number: 2, title: "Say where you want to go", detail: "Talk or type — Mira understands your destination.")
            howItWorksRow(number: 3, title: "Follow Mira", detail: "Mira walks with you all the way to your gate.")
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
                Label("Your upcoming PawGuide", systemImage: "pawprint.fill")
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                Spacer()
                StatusBadge(text: "Confirmed", systemImage: "checkmark.circle.fill")
            }

            Text("\(booking.robot.name) is waiting for you")
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(booking.airport.city) · \(booking.terminal)")
                Text(booking.date.formatted(date: .abbreviated, time: .shortened))
                Text(booking.meetingPoint)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack {
                Text("Booking code: \(booking.code)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Cancel", role: .destructive, action: onCancel)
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

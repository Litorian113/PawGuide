import SwiftUI

struct BookingConfirmationView: View {
    let draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    MiraAvatar(size: 110)

                    Text("Mira will be waiting for you.")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    if let booking = draft.confirmedBooking {
                        Text("Mira will meet you at \(booking.meetingPoint) on \(booking.date.formatted(date: .long, time: .shortened)).\n\nShe will guide you from \(booking.journey.stages.first ?? "the entrance") to \(booking.gate).")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 24)

                if let booking = draft.confirmedBooking {
                    VStack(spacing: 10) {
                        detailRow("Airport", "\(booking.airport.name)")
                        detailRow("Terminal", booking.terminal)
                        detailRow("Meeting point", booking.meetingPoint)
                        detailRow("Guidance", booking.journey.stageSummary)
                        detailRow("Language", booking.language)

                        Divider()

                        HStack {
                            Text("Booking code")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(booking.code)
                                .font(.title3.monospaced())
                                .fontWeight(.bold)
                        }
                    }
                    .font(.subheadline)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }

                Text("You don't need to find your way alone.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                PrimaryButton(title: "Done", systemImage: "checkmark") {
                    path = []
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Booking Confirmed")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    NavigationStack {
        BookingConfirmationView(draft: {
            let d = BookingDraft()
            d.airport = .hangzhou
            d.confirmedBooking = d.build()
            return d
        }(), path: .constant([]))
    }
}

import SwiftUI

struct BookingConfirmationView: View {
    let draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient.paw)
                            .frame(width: 84, height: 84)
                        Image(systemName: "checkmark")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 24)

                    Text("Mira will be waiting for you.")
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    if let booking = draft.confirmedBooking {
                        Text("She'll meet you at \(booking.meetingPoint) on \(booking.date.formatted(date: .long, time: .shortened)) and guide you to \(booking.gate).")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }

                if let booking = draft.confirmedBooking {
                    ticket(booking)
                }

                Text("You don't need to find your way alone.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Booking Confirmed")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Done", systemImage: "checkmark") {
                path = []
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private func ticket(_ booking: Booking) -> some View {
        VStack(spacing: 16) {
            QRCodeView(text: "pawguide://booking/\(booking.code)")
                .frame(width: 150, height: 150)
                .padding(10)
                .background(.white, in: RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 2) {
                Text("BOOKING CODE")
                    .font(.caption2.bold())
                    .foregroundStyle(.tertiary)
                Text(booking.code)
                    .font(.title.monospaced().bold())
            }

            DashedDivider()

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                cell("Airport", "\(booking.airport.flag) \(booking.airport.code) · \(booking.airport.city)")
                cell("Terminal", booking.terminal)
                cell("Meeting point", booking.meetingPoint)
                cell("Time", booking.date.formatted(date: .abbreviated, time: .shortened))
            }

            DashedDivider()

            VStack(alignment: .leading, spacing: 4) {
                Text("GUIDANCE")
                    .font(.caption2.bold())
                    .foregroundStyle(.tertiary)
                Text(booking.journey.stageSummary)
                    .font(.footnote)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Show this code at the meeting point — any Mira can scan it.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
    }

    private func cell(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.bold())
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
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

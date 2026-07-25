import SwiftUI

struct BookingReviewView: View {
    @Environment(AppState.self) private var appState
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        List {
            Section {
                HStack {
                    MiraAvatar(size: 56)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mira")
                            .font(.headline)
                        Text("Your PawGuide robot")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    StatusBadge(text: "Available", systemImage: "checkmark.circle.fill")
                }
                .padding(.vertical, 4)
            }

            Section("Your PawGuide") {
                reviewRow("Airport", draft.airport?.name ?? "—")
                reviewRow("Terminal", draft.resolvedTerminal)
                reviewRow("Date & time", draft.date.formatted(date: .long, time: .shortened))
                reviewRow("Arriving by", draft.arrivalMethod.rawValue)
                if !draft.flightNumber.isEmpty {
                    reviewRow("Flight", draft.flightNumber)
                }
                reviewRow("Meeting point", draft.meetingPoint)
                reviewRow("Guidance", draft.journey.stageSummary)
                reviewRow("Destination", draft.gate)
                reviewRow("Language", draft.language)
            }

            if !draft.preferences.isEmpty {
                Section("Assistance") {
                    ForEach(Array(draft.preferences).sorted { $0.rawValue < $1.rawValue }) { preference in
                        Label(preference.rawValue, systemImage: preference.systemImage)
                            .font(.subheadline)
                    }
                }
            }

            Section {
                PrimaryButton(title: "Book Mira", systemImage: "pawprint.fill") {
                    guard let booking = draft.build() else { return }
                    draft.confirmedBooking = booking
                    appState.confirm(booking)
                    path.append(.confirmation)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                SecondaryButton(title: "Edit Booking") {
                    path = [.airport]
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Review your PawGuide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func reviewRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationStack {
        BookingReviewView(draft: {
            let d = BookingDraft()
            d.airport = .hangzhou
            return d
        }(), path: .constant([]))
    }
    .environment(AppState())
}

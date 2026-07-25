import SwiftUI

struct BookingReviewView: View {
    @Environment(AppState.self) private var appState
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        BookingStepScaffold(
            step: 6,
            title: "Review your PawGuide",
            subtitle: "Check the details — Mira will be exactly where you need her."
        ) {
            ticketCard

            if !draft.preferences.isEmpty {
                SectionLabel("Assistance")
                VStack(spacing: 8) {
                    ForEach(Array(draft.preferences).sorted { $0.rawValue < $1.rawValue }) { preference in
                        HStack(spacing: 10) {
                            Image(systemName: preference.systemImage)
                                .frame(width: 24)
                                .foregroundStyle(Color.accentColor)
                            Text(preference.rawValue)
                                .font(.subheadline)
                            Spacer()
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundStyle(Color.accentColor)
                        }
                        .card(padding: 12)
                    }
                }
            }

            Button {
                path = [.airport]
            } label: {
                Label("Edit details", systemImage: "pencil")
                    .font(.subheadline)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
        .bookingCTA("Book Mira", systemImage: "pawprint.fill") {
            guard let booking = draft.build() else { return }
            draft.confirmedBooking = booking
            appState.confirm(booking)
            path.append(.confirmation)
        }
    }

    private var ticketCard: some View {
        VStack(spacing: 16) {
            HStack {
                MiraAvatar(size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("PawGuide · Mira")
                        .font(.headline)
                    Text("Robot guide reservation")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                StatusBadge(text: "Available", systemImage: "checkmark.circle.fill")
            }

            // Route: meeting point → destination
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FROM")
                        .font(.caption2.bold())
                        .foregroundStyle(.tertiary)
                    Text(draft.meetingPoint)
                        .font(.title3.bold())
                    Text(draft.resolvedTerminal)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "pawprint.fill")
                    .foregroundStyle(Color.accentColor)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("TO")
                        .font(.caption2.bold())
                        .foregroundStyle(.tertiary)
                    Text(draft.gate.isEmpty ? "Gate" : draft.gate)
                        .font(.title3.bold())
                    Text(draft.airport?.code ?? "")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            DashedDivider()

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                detailCell("Date", draft.date.formatted(date: .abbreviated, time: .omitted))
                detailCell("Time", draft.date.formatted(date: .omitted, time: .shortened))
                detailCell("Arriving by", draft.arrivalMethod.shortTitle)
                detailCell("Language", draft.language)
            }

            DashedDivider()

            VStack(alignment: .leading, spacing: 4) {
                Text("GUIDANCE")
                    .font(.caption2.bold())
                    .foregroundStyle(.tertiary)
                Text(draft.journey.stageSummary)
                    .font(.footnote)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
    }

    private func detailCell(_ title: String, _ value: String) -> some View {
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
        BookingReviewView(draft: {
            let d = BookingDraft()
            d.airport = .hangzhou
            d.preferences = [.stepFree, .spokenInstructions]
            return d
        }(), path: .constant([]))
    }
    .environment(AppState())
}

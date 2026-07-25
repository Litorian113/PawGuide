import SwiftUI

struct JourneySelectionView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        BookingStepScaffold(
            step: 4,
            title: "How far should Mira guide you?",
            subtitle: "Pick the part of the airport journey Mira walks with you."
        ) {
            featuredFullJourney

            SectionLabel("Or choose a shorter journey")
            VStack(spacing: 10) {
                ForEach(JourneyPreset.allCases.filter { $0 != .fullJourney }) { preset in
                    presetRow(preset)
                }
            }

            SectionLabel("Destination gate")
            HStack {
                Image(systemName: "airplane.departure")
                    .foregroundStyle(.secondary)
                TextField("e.g. Gate A12", text: $draft.gate)
                    .textInputAutocapitalization(.characters)
            }
            .card(padding: 13)
        }
        .bookingCTA("Continue") {
            path.append(.preferences)
        }
    }

    private var featuredFullJourney: some View {
        let isSelected = draft.journey == .fullJourney
        return Button {
            draft.journey = .fullJourney
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Recommended", systemImage: "star.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.white.opacity(0.22), in: Capsule())
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                }

                Text("Guide me through the entire airport")
                    .font(.headline)

                Text(JourneyPreset.fullJourney.stageSummary)
                    .font(.caption)
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LinearGradient.paw, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 3)
            )
        }
        .buttonStyle(.plain)
    }

    private func presetRow(_ preset: JourneyPreset) -> some View {
        let isSelected = draft.journey == preset
        return Button {
            draft.journey = preset
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(preset.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Text(preset.stageSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : Color(.systemGray4))
            }
            .card(padding: 14)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        JourneySelectionView(draft: BookingDraft(), path: .constant([]))
    }
}

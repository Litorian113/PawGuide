import SwiftUI

struct PreferencesView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        BookingStepScaffold(
            step: 5,
            title: "How can Mira support you?",
            subtitle: "Select as many as you like — Mira adapts to your pace and needs."
        ) {
            SectionLabel("Preferred language")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(BookingDraft.languages, id: \.self) { language in
                        SelectChip(
                            label: language,
                            systemImage: "globe",
                            isSelected: draft.language == language
                        ) {
                            draft.language = language
                        }
                    }
                }
            }

            SectionLabel("Assistance")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(AssistancePreference.allCases) { preference in
                    preferenceTile(preference)
                }
            }
        }
        .bookingCTA("Review Booking", systemImage: "checkmark.seal") {
            path.append(.review)
        }
    }

    private func preferenceTile(_ preference: AssistancePreference) -> some View {
        let isSelected = draft.preferences.contains(preference)
        return Button {
            if isSelected {
                draft.preferences.remove(preference)
            } else {
                draft.preferences.insert(preference)
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: preference.systemImage)
                        .font(.title3)
                        .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? Color.accentColor : Color(.systemGray4))
                }
                Text(preference.rawValue)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2, reservesSpace: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isSelected ? Color.accentColor.opacity(0.12) : Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        PreferencesView(draft: BookingDraft(), path: .constant([]))
    }
}

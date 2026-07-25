import SwiftUI

struct JourneySelectionView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        List {
            Section {
                ForEach(JourneyPreset.allCases) { preset in
                    Button {
                        draft.journey = preset
                    } label: {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(preset == .fullJourney
                                     ? "Guide me through the entire airport"
                                     : preset.rawValue)
                                    .font(preset == .fullJourney ? .headline : .body)
                                    .foregroundStyle(.primary)
                                Text(preset.stageSummary)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if draft.journey == preset {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            } header: {
                Text("How far should Mira guide you?")
                    .font(.headline)
                    .textCase(nil)
            }

            Section("Destination gate") {
                TextField("e.g. Gate A12", text: $draft.gate)
            }

            Section {
                PrimaryButton(title: "Continue") {
                    path.append(.preferences)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Support Journey")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        JourneySelectionView(draft: BookingDraft(), path: .constant([]))
    }
}

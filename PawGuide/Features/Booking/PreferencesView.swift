import SwiftUI

struct PreferencesView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        List {
            Section("Language") {
                Picker("Preferred language", selection: $draft.language) {
                    ForEach(BookingDraft.languages, id: \.self) { language in
                        Text(language).tag(language)
                    }
                }
            }

            Section {
                ForEach(AssistancePreference.allCases) { preference in
                    Button {
                        if draft.preferences.contains(preference) {
                            draft.preferences.remove(preference)
                        } else {
                            draft.preferences.insert(preference)
                        }
                    } label: {
                        HStack {
                            Label(preference.rawValue, systemImage: preference.systemImage)
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: draft.preferences.contains(preference)
                                  ? "checkmark.circle.fill"
                                  : "circle")
                                .foregroundStyle(draft.preferences.contains(preference)
                                                 ? Color.accentColor
                                                 : Color.secondary.opacity(0.4))
                        }
                    }
                }
            } header: {
                Text("How can Mira support you?")
                    .font(.headline)
                    .textCase(nil)
            } footer: {
                Text("Select as many as you like. Mira adapts to your pace and needs.")
            }

            Section {
                PrimaryButton(title: "Review Booking") {
                    path.append(.review)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Assistance")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PreferencesView(draft: BookingDraft(), path: .constant([]))
    }
}

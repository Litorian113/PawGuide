import SwiftUI

struct MeetingPointView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]
    @State private var customPoint = ""

    private static let options: [(name: String, icon: String)] = [
        ("Airport entrance", "door.left.hand.open"),
        ("Entrance 3", "3.circle"),
        ("Taxi drop-off", "car"),
        ("Metro exit", "lightrail"),
        ("Train connection", "tram"),
        ("Information desk", "info.circle"),
        ("Arrival hall", "figure.walk.arrival"),
    ]

    var body: some View {
        List {
            Section {
                ForEach(Self.options, id: \.name) { option in
                    Button {
                        draft.meetingPoint = option.name
                        path.append(.journey)
                    } label: {
                        HStack {
                            Label(option.name, systemImage: option.icon)
                                .foregroundStyle(.primary)
                            Spacer()
                            if draft.meetingPoint == option.name {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                }
            } header: {
                Text("Where should Mira meet you?")
                    .font(.headline)
                    .textCase(nil)
            } footer: {
                Text("Mira will be waiting at this spot in \(draft.resolvedTerminal).")
            }

            Section("Custom meeting point") {
                TextField("e.g. Starbucks near Gate B", text: $customPoint)
                Button("Use custom meeting point") {
                    guard !customPoint.isEmpty else { return }
                    draft.meetingPoint = customPoint
                    path.append(.journey)
                }
                .disabled(customPoint.isEmpty)
            }
        }
        .navigationTitle("Meeting Point")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MeetingPointView(draft: BookingDraft(), path: .constant([]))
    }
}

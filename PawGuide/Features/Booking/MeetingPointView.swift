import SwiftUI

struct MeetingPointView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]
    @State private var customPoint = ""

    private static let entrances = ["Entrance 1", "Entrance 2", "Entrance 3", "Entrance 4"]

    private static let otherOptions: [(name: String, icon: String)] = [
        ("Taxi drop-off", "car"),
        ("Metro exit", "lightrail"),
        ("Train connection", "tram"),
        ("Information desk", "info.circle"),
        ("Arrival hall", "figure.walk.arrival"),
    ]

    var body: some View {
        BookingStepScaffold(
            step: 3,
            title: "Where should Mira meet you?",
            subtitle: "Mira will be waiting at this spot in \(draft.resolvedTerminal)."
        ) {
            SectionLabel("Terminal entrances")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Self.entrances, id: \.self) { entrance in
                    entranceTile(entrance)
                }
            }

            SectionLabel("Other meeting points")
            VStack(spacing: 10) {
                ForEach(Self.otherOptions, id: \.name) { option in
                    optionRow(option.name, icon: option.icon)
                }
            }

            SectionLabel("Custom meeting point")
            HStack {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(.secondary)
                TextField("e.g. Starbucks near Gate B", text: $customPoint)
                    .onSubmit(applyCustomPoint)
                if !customPoint.isEmpty {
                    Button("Set") { applyCustomPoint() }
                        .font(.subheadline.bold())
                }
            }
            .card(padding: 13)

            selectedSummary
        }
        .bookingCTA("Continue") {
            path.append(.journey)
        }
    }

    private var selectedSummary: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.accentColor)
            Text("Meeting point: **\(draft.meetingPoint)**")
                .font(.subheadline)
        }
        .padding(.top, 4)
    }

    private func entranceTile(_ entrance: String) -> some View {
        let isSelected = draft.meetingPoint == entrance
        return Button {
            draft.meetingPoint = entrance
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "door.left.hand.open")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                Text(entrance)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(.primary)
                Spacer()
            }
            .padding(14)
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

    private func optionRow(_ name: String, icon: String) -> some View {
        let isSelected = draft.meetingPoint == name
        return Button {
            draft.meetingPoint = name
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .frame(width: 28)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                Text(name)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : Color(.systemGray4))
            }
            .card(padding: 14)
        }
        .buttonStyle(.plain)
    }

    private func applyCustomPoint() {
        let trimmed = customPoint.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        draft.meetingPoint = trimmed
    }
}

#Preview {
    NavigationStack {
        MeetingPointView(draft: BookingDraft(), path: .constant([]))
    }
}

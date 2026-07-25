import SwiftUI

struct ArrivalDetailsView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    private let gridColumns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        BookingStepScaffold(
            step: 2,
            title: "When will you arrive?",
            subtitle: "\(draft.airport?.flag ?? "") \(draft.airport?.name ?? "") — Mira will be ready and waiting."
        ) {
            SectionLabel("Arrival date")
            DatePicker(
                "Arrival date",
                selection: $draft.date,
                in: Date.now...,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .card(padding: 8)

            HStack {
                Label("Arrival time", systemImage: "clock")
                    .font(.subheadline)
                Spacer()
                DatePicker("", selection: $draft.date, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }
            .card()

            SectionLabel("Terminal")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(draft.airport?.terminals ?? [], id: \.self) { terminal in
                        SelectChip(
                            label: terminal,
                            systemImage: "building.2",
                            isSelected: draft.terminal == terminal
                        ) {
                            draft.terminal = terminal
                        }
                    }
                }
            }

            SectionLabel("Arriving by")
            LazyVGrid(columns: gridColumns, spacing: 10) {
                ForEach(ArrivalMethod.allCases) { method in
                    methodTile(method)
                }
            }

            SectionLabel("Flight (optional)")
            VStack(spacing: 12) {
                TextField("Flight number, e.g. LH 728", text: $draft.flightNumber)
                    .textInputAutocapitalization(.characters)
                Divider()
                TextField("Airline", text: $draft.airline)
            }
            .card()
        }
        .bookingCTA("Continue", disabled: draft.terminal.isEmpty) {
            path.append(.meetingPoint)
        }
        .onAppear {
            if draft.terminal.isEmpty {
                draft.terminal = draft.airport?.terminals.last ?? ""
            }
        }
    }

    private func methodTile(_ method: ArrivalMethod) -> some View {
        let isSelected = draft.arrivalMethod == method
        return Button {
            draft.arrivalMethod = method
        } label: {
            VStack(spacing: 8) {
                Image(systemName: method.systemImage)
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                Text(method.shortTitle)
                    .font(.caption2)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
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
        ArrivalDetailsView(draft: {
            let d = BookingDraft()
            d.airport = .hangzhou
            return d
        }(), path: .constant([]))
    }
}

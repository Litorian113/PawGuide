import SwiftUI

struct ArrivalDetailsView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        Form {
            Section("When will you arrive?") {
                DatePicker("Date & time", selection: $draft.date, in: Date.now...)

                Picker("Terminal", selection: $draft.terminal) {
                    ForEach(draft.airport?.terminals ?? [], id: \.self) { terminal in
                        Text(terminal).tag(terminal)
                    }
                }
            }

            Section("How are you arriving?") {
                Picker("Arrival method", selection: $draft.arrivalMethod) {
                    ForEach(ArrivalMethod.allCases) { method in
                        Label(method.rawValue, systemImage: method.systemImage)
                            .tag(method)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section("Flight (optional)") {
                TextField("Flight number, e.g. LH 728", text: $draft.flightNumber)
                    .textInputAutocapitalization(.characters)
                TextField("Airline", text: $draft.airline)
            }

            Section {
                PrimaryButton(title: "Continue") {
                    path.append(.meetingPoint)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Arrival Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if draft.terminal.isEmpty {
                draft.terminal = draft.airport?.terminals.last ?? ""
            }
        }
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

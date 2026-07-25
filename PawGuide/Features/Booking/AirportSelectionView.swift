import SwiftUI

struct AirportSelectionView: View {
    @Bindable var draft: BookingDraft
    @Binding var path: [BookingStep]
    @State private var searchText = ""

    private var filteredAirports: [Airport] {
        guard !searchText.isEmpty else { return Airport.all }
        return Airport.all.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.city.localizedCaseInsensitiveContains(searchText)
                || $0.code.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            Section {
                ForEach(filteredAirports) { airport in
                    Button {
                        draft.airport = airport
                        draft.terminal = ""
                        path.append(.arrivalDetails)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(airport.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text("\(airport.city) · \(airport.code)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if airport.isFullySupported {
                                StatusBadge(text: "Mira available", systemImage: "pawprint.fill")
                            } else {
                                StatusBadge(text: "Coming soon", color: .secondary)
                            }
                        }
                    }
                }
            } header: {
                Text("Where do you need Mira?")
                    .font(.headline)
                    .textCase(nil)
            }
        }
        .searchable(text: $searchText, prompt: "Search airport, city or code")
        .navigationTitle("Select Airport")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AirportSelectionView(draft: BookingDraft(), path: .constant([]))
    }
}

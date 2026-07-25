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
        BookingStepScaffold(
            step: 1,
            title: "Where do you need Mira?",
            subtitle: "Choose the airport where Mira should guide you."
        ) {
            searchField

            VStack(spacing: 10) {
                ForEach(filteredAirports) { airport in
                    AirportRow(airport: airport, isSelected: draft.airport == airport) {
                        draft.airport = airport
                        draft.terminal = ""
                        path.append(.arrivalDetails)
                    }
                }
            }

            if filteredAirports.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.title2)
                        .foregroundStyle(.tertiary)
                    Text("No airport found for “\(searchText)”")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search airport, city or code", text: $searchText)
                .autocorrectionDisabled()
        }
        .card(padding: 13)
    }
}

private struct AirportRow: View {
    let airport: Airport
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(airport.code)
                    .font(.headline.monospaced())
                    .foregroundStyle(airport.isFullySupported ? Color.accentColor : Color.secondary)
                    .frame(width: 58, height: 46)
                    .background(
                        (airport.isFullySupported ? Color.accentColor : Color.secondary).opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 12)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(airport.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 4) {
                        Text(airport.flag)
                        Text(airport.city)
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }

                Spacer(minLength: 8)

                if airport.isFullySupported {
                    StatusBadge(text: "Mira", systemImage: "pawprint.fill")
                } else {
                    Text("Soon")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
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
        AirportSelectionView(draft: BookingDraft(), path: .constant([]))
    }
}

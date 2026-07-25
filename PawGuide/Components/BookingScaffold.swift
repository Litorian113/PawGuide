import SwiftUI

/// Shared layout for every booking step: progress bar, big title,
/// scrollable content — the CTA is pinned via `.bookingCTA(...)`.
/// Studio-gray look: warm backdrop + dark-scheme components, so cards,
/// pickers and fields render in calm dark grays automatically.
struct BookingStepScaffold<Content: View>: View {
    let step: Int
    let title: String
    let subtitle: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                StepProgressBar(current: step, total: 6)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.title.bold())
                        .foregroundStyle(PawTheme.ink)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(PawTheme.inkSecondary)
                }

                content()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .background(PawTheme.backdrop.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .tint(Color("AccentColor"))
        .navigationTitle(tr("book.nav"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .scrollDismissesKeyboard(.interactively)
    }
}

struct StepProgressBar: View {
    let current: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                ForEach(1...total, id: \.self) { index in
                    Capsule()
                        .fill(index <= current ? Color.accentColor : Color.white.opacity(0.22))
                        .frame(height: 4)
                }
            }
            Text(UserStore.shared.language == .zh
                 ? "第 \(current) 步，共 \(total) 步"
                 : "Step \(current) of \(total)")
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(PawTheme.inkTertiary)
        }
    }
}

/// Small section heading above a group of cards.
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(PawTheme.inkTertiary)
            .textCase(.uppercase)
            .kerning(0.8)
            .padding(.top, 2)
    }
}

/// Selectable capsule chip (terminals, languages, entrances…).
struct SelectChip: View {
    let label: String
    var systemImage: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption)
                }
                Text(label)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.white.opacity(0.12)),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.white.opacity(0.15), lineWidth: 1)
            )
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}

/// Boarding-pass style dashed divider.
struct DashedDivider: View {
    var body: some View {
        Line()
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
            .foregroundStyle(Color.white.opacity(0.18))
            .frame(height: 1)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.width, y: rect.midY))
            return path
        }
    }
}

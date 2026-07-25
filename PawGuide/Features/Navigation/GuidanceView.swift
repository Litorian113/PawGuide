import SwiftUI

/// Full-screen fake navigation: an animated route with Mira's position,
/// remaining time/distance and instructions. Switches to the arrival
/// screen when the demo journey completes.
struct GuidanceView: View {
    @Environment(AppState.self) private var appState
    @Bindable var session: GuidanceSession

    var body: some View {
        NavigationStack {
            Group {
                if session.didArrive {
                    arrivalContent
                } else {
                    navigatingContent
                }
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    // MARK: - Navigating

    private var navigatingContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 6) {
                    Text(tr("guide.following"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(session.destination.name)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .padding(.top, 24)

                RouteMap(progress: session.progress)
                    .frame(height: 260)
                    .padding(.horizontal)

                HStack(spacing: 32) {
                    metric(value: "\(session.remainingMinutes) \(tr("guide.min"))", label: tr("guide.remaining"))
                    metric(value: "\(session.remainingMeters) m", label: tr("guide.distance"))
                }

                Text(session.currentInstruction)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)
                    .animation(.default, value: session.currentInstruction)
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    SecondaryButton(
                        title: session.isPaused ? tr("guide.resume") : tr("guide.pause"),
                        systemImage: session.isPaused ? "play.fill" : "pause.fill"
                    ) {
                        session.togglePause()
                    }

                    SecondaryButton(title: tr("guide.stop"), systemImage: "xmark") {
                        appState.endGuidance()
                    }
                }

                // Hidden-ish demo control for the exhibition.
                Button(tr("guide.skip")) {
                    session.skipToArrival()
                }
                .font(.caption)
                .foregroundStyle(.tertiary)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .background(.bar)
        }
    }

    private func metric(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3.monospacedDigit())
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Arrival

    private var arrivalContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.green)
                    .padding(.top, 60)

                VStack(spacing: 8) {
                    Text("\(tr("guide.arrived")) \(session.destination.name)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text(tr("guide.wait"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                ForEach(nextSuggestions) { destination in
                    SecondaryButton(
                        title: "\(tr("guide.continueTo")) \(destination.name)",
                        systemImage: destination.category.systemImage
                    ) {
                        appState.endGuidance()
                        appState.startGuidance(to: destination)
                    }
                }

                SecondaryButton(title: tr("guide.another"), systemImage: "bubble.left.and.bubble.right") {
                    appState.endGuidance()
                    appState.selectedTab = .chat
                }

                PrimaryButton(title: tr("guide.end"), systemImage: "checkmark") {
                    appState.endGuidance()
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .background(.bar)
        }
    }

    private var nextSuggestions: [Destination] {
        Destination.quickSuggestions
            .filter { $0.id != session.destination.id }
            .prefix(2)
            .map { $0 }
    }
}

/// Simplified airport "map": a stylized route with Mira's position
/// animating along it. Placeholder for real indoor positioning.
private struct RouteMap: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let points = routePoints(in: size)

            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemGroupedBackground))

                // Faint "corridors"
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.1, y: size.height * 0.35))
                    path.addLine(to: CGPoint(x: size.width * 0.9, y: size.height * 0.35))
                    path.move(to: CGPoint(x: size.width * 0.55, y: size.height * 0.1))
                    path.addLine(to: CGPoint(x: size.width * 0.55, y: size.height * 0.9))
                }
                .stroke(Color.secondary.opacity(0.15), lineWidth: 22)

                // Route
                Path { path in
                    path.move(to: points[0])
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
                .stroke(Color.accentColor.opacity(0.9),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round, dash: [1, 10]))

                // Destination marker
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.red)
                    .position(points[points.count - 1])

                // Mira's position
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.25))
                        .frame(width: 44, height: 44)
                    Image(systemName: "pawprint.fill")
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(Color.accentColor, in: Circle())
                }
                .position(position(along: points, t: progress))
                .animation(.linear(duration: 0.1), value: progress)
            }
        }
    }

    private func routePoints(in size: CGSize) -> [CGPoint] {
        [
            CGPoint(x: size.width * 0.12, y: size.height * 0.82),
            CGPoint(x: size.width * 0.12, y: size.height * 0.35),
            CGPoint(x: size.width * 0.55, y: size.height * 0.35),
            CGPoint(x: size.width * 0.55, y: size.height * 0.62),
            CGPoint(x: size.width * 0.86, y: size.height * 0.62),
        ]
    }

    /// Piecewise-linear interpolation along the route for t in 0...1.
    private func position(along points: [CGPoint], t: Double) -> CGPoint {
        guard points.count > 1 else { return points.first ?? .zero }

        let lengths = zip(points, points.dropFirst()).map { a, b in
            hypot(b.x - a.x, b.y - a.y)
        }
        let total = lengths.reduce(0, +)
        var remaining = max(0, min(1, t)) * total

        for (index, length) in lengths.enumerated() {
            if remaining <= length, length > 0 {
                let fraction = remaining / length
                let a = points[index]
                let b = points[index + 1]
                return CGPoint(x: a.x + (b.x - a.x) * fraction,
                               y: a.y + (b.y - a.y) * fraction)
            }
            remaining -= length
        }
        return points[points.count - 1]
    }
}

#Preview {
    GuidanceView(session: GuidanceSession(destination: Destination.samples[0], robot: .mira))
        .environment(AppState())
}

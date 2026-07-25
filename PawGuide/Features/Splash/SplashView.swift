import SwiftUI

/// Animated launch screen: the PawGuide icon bounces in, the wordmark
/// slides up, little paw prints walk across, then everything fades
/// into the app.
struct SplashView: View {
    let onFinished: () -> Void

    @State private var iconScale: CGFloat = 0.35
    @State private var iconOpacity = 0.0
    @State private var breathe = false
    @State private var titleOpacity = 0.0
    @State private var titleOffset: CGFloat = 22
    @State private var visiblePaws = 0

    private let pawCount = 4

    var body: some View {
        ZStack {
            // Opaque backdrop — the landing page stays hidden until the
            // animation finishes, then a hard cut reveals it (no fade).
            LinearGradient.paw
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image("PawGuideIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 164, height: 164)
                    .clipShape(RoundedRectangle(cornerRadius: 38))
                    .shadow(color: .black.opacity(0.25), radius: 22, y: 12)
                    .scaleEffect(iconScale * (breathe ? 1.04 : 1.0))
                    .opacity(iconOpacity)

                VStack(spacing: 8) {
                    Text("PawGuide")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Wherever you feel lost, Mira guides the way.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .opacity(titleOpacity)
                .offset(y: titleOffset)

                Spacer()

                // Little paw prints "walking" in
                HStack(spacing: 18) {
                    ForEach(0..<pawCount, id: \.self) { index in
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white.opacity(0.85))
                            .rotationEffect(.degrees(index.isMultiple(of: 2) ? -14 : 14))
                            .offset(y: index.isMultiple(of: 2) ? 4 : -4)
                            .opacity(index < visiblePaws ? 1 : 0)
                            .scaleEffect(index < visiblePaws ? 1 : 0.3)
                    }
                }
                .padding(.bottom, 56)
            }
        }
        .task {
            // Icon bounces in
            withAnimation(.spring(response: 0.55, dampingFraction: 0.55)) {
                iconScale = 1
                iconOpacity = 1
            }

            // Wordmark slides up
            try? await Task.sleep(for: .seconds(0.35))
            withAnimation(.easeOut(duration: 0.45)) {
                titleOpacity = 1
                titleOffset = 0
            }

            // Gentle breathing on the icon
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                breathe = true
            }

            // Paw prints appear one by one
            for step in 1...pawCount {
                try? await Task.sleep(for: .seconds(0.22))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    visiblePaws = step
                }
            }

            try? await Task.sleep(for: .seconds(0.8))
            onFinished()
        }
    }
}

#Preview {
    SplashView {}
}

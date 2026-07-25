import SwiftUI

/// Placeholder illustration of Mira until real artwork exists.
struct MiraAvatar: View {
    var size: CGFloat = 96

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.accentColor.opacity(0.9), .accentColor.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: "dog.fill")
                .font(.system(size: size * 0.45))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: .accentColor.opacity(0.3), radius: size * 0.12, y: size * 0.06)
        .accessibilityLabel("Mira, your robot guide")
    }
}

#Preview {
    MiraAvatar(size: 140)
        .padding()
}

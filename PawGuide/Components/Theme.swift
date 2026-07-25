import SwiftUI

extension View {
    /// Standard rounded card used across the app.
    func card(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    /// Pinned bottom call-to-action bar for booking steps.
    func bookingCTA(
        _ title: String,
        systemImage: String? = nil,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            PrimaryButton(title: title, systemImage: systemImage, action: action)
                .disabled(disabled)
                .opacity(disabled ? 0.4 : 1)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(.bar)
        }
    }
}

extension LinearGradient {
    static let paw = LinearGradient(
        colors: [Color.accentColor, Color.accentColor.opacity(0.65)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Studio-gray product-page look (reference: scooter app).
enum PawTheme {
    /// Warm gray backdrop, lighter at the top like a photo studio sweep.
    static let backdrop = LinearGradient(
        colors: [
            Color(red: 0.62, green: 0.605, blue: 0.585),
            Color(red: 0.45, green: 0.435, blue: 0.42),
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let ink = Color.white
    static let inkSecondary = Color.white.opacity(0.72)
    static let inkTertiary = Color.white.opacity(0.45)
}

extension View {
    /// Frosted glass tile on the studio backdrop.
    func glassCard(corner: CGFloat = 22, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(.white.opacity(0.13), in: RoundedRectangle(cornerRadius: corner))
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            )
    }
}

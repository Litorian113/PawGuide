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

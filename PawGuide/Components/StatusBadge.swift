import SwiftUI

struct StatusBadge: View {
    let text: String
    var color: Color = .green
    var systemImage: String?

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption2)
            }
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.15), in: Capsule())
        .foregroundStyle(color)
    }
}

#Preview {
    HStack {
        StatusBadge(text: "Available", systemImage: "checkmark.circle.fill")
        StatusBadge(text: "Battery 87%", color: .blue, systemImage: "battery.75percent")
    }
    .padding()
}

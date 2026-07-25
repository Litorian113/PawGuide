import AVKit
import SwiftUI

/// Apple's native audio-output picker: lets the traveler choose where
/// Mira's voice plays — the speaker box on the dog, headphones, or the
/// phone itself. Pairing new headphones happens in iOS Settings.
struct AudioRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.prioritizesVideoDevices = false
        picker.tintColor = UIColor(named: "AccentColor") ?? .systemOrange
        picker.activeTintColor = UIColor(named: "AccentColor") ?? .systemOrange
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

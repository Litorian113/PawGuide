import SwiftUI

/// Routes each step of the booking flow to its screen.
struct BookingStepView: View {
    let step: BookingStep
    let draft: BookingDraft
    @Binding var path: [BookingStep]

    var body: some View {
        switch step {
        case .airport:
            AirportSelectionView(draft: draft, path: $path)
        case .arrivalDetails:
            ArrivalDetailsView(draft: draft, path: $path)
        case .meetingPoint:
            MeetingPointView(draft: draft, path: $path)
        case .journey:
            JourneySelectionView(draft: draft, path: $path)
        case .preferences:
            PreferencesView(draft: draft, path: $path)
        case .review:
            BookingReviewView(draft: draft, path: $path)
        case .confirmation:
            BookingConfirmationView(draft: draft, path: $path)
        }
    }
}

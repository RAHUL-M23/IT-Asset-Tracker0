import SwiftUI

enum SwipeDirection {
    case left, right, up
}

/// Holds touch state and swipe detection for the splash screen.
final class SplashViewModel: ObservableObject {
    @Published var touchPoint: CGPoint?
    let field = ParticleField(count: 1100)

    private let swipeThreshold: CGFloat = 70

    /// Returns the swipe direction (left / right / up) for a finished drag, or nil.
    func swipeDirection(for translation: CGSize) -> SwipeDirection? {
        if abs(translation.width) > abs(translation.height) {
            if translation.width <= -swipeThreshold { return .left }
            if translation.width >= swipeThreshold { return .right }
        } else if translation.height <= -swipeThreshold {
            return .up
        }
        return nil
    }
}

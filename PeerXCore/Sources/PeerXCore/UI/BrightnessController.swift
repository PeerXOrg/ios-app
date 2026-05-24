import SwiftUI
import Observation

@MainActor
@Observable
public final class BrightnessController {
    private var original: CGFloat?

    public init() {}

    public func boost() {
        guard let screen = activeScreen() else { return }
        if original == nil { original = screen.brightness }
        screen.brightness = 1.0
    }

    public func restore() {
        guard let screen = activeScreen(), let value = original else { return }
        screen.brightness = value
        original = nil
    }

    private func activeScreen() -> UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .screen
    }
}

import SwiftUI
import Observation

@MainActor
@Observable
public final class BrightnessController {
    private var original: CGFloat?
    private var rampTask: Task<Void, Never>?

    /// `screen.brightness` overrides persist across launches when the app is terminated
    /// (force-quit, crash, system kill) before `restore()` runs. Persisting the captured
    /// original to UserDefaults so the next cold launch can roll it back.
    private static let persistedOriginalKey = "PeerX.BrightnessController.original"

    public init() {}

    public func boost(duration: TimeInterval = 0.45) {
        guard let screen = activeScreen() else { return }
        if original == nil {
            let current = screen.brightness
            original = current
            UserDefaults.standard.set(Double(current), forKey: Self.persistedOriginalKey)
        }
        ramp(to: 1.0, duration: duration)
    }

    public func restore(duration: TimeInterval = 0.45) {
        guard let value = original else { return }
        original = nil
        UserDefaults.standard.removeObject(forKey: Self.persistedOriginalKey)
        ramp(to: value, duration: duration)
    }

    /// Called on cold launch from `MainFlowView.task`. If a prior session was terminated
    /// while boosted, rolls the screen brightness back to the captured original.
    public func recoverIfNeeded() {
        guard original == nil,
              let saved = UserDefaults.standard.object(forKey: Self.persistedOriginalKey) as? Double
        else { return }
        original = CGFloat(saved)
        restore(duration: 0.5)
    }

    private func ramp(to target: CGFloat, duration: TimeInterval) {
        rampTask?.cancel()
        guard let screen = activeScreen() else { return }

        if duration <= 0 {
            screen.brightness = target
            return
        }

        let start = screen.brightness
        if abs(start - target) < 0.001 { return }

        let frameInterval: TimeInterval = 1.0 / 60.0
        let steps = max(1, Int((duration / frameInterval).rounded()))

        rampTask = Task { @MainActor in
            for step in 1...steps {
                if Task.isCancelled { return }
                let t = Double(step) / Double(steps)
                let eased = Self.smoothStep(t)
                screen.brightness = start + (target - start) * CGFloat(eased)
                try? await Task.sleep(for: .seconds(frameInterval))
            }
            if !Task.isCancelled {
                screen.brightness = target
            }
        }
    }

    /// Cubic ease-in-out; matches the feel of SwiftUI's `.smooth` curve.
    private static func smoothStep(_ t: Double) -> Double {
        let x = max(0, min(1, t))
        return x * x * (3 - 2 * x)
    }

    private func activeScreen() -> UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .screen
    }
}

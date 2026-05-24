import SwiftUI
import LocalAuthentication

struct BiometricGate<Content: View>: View {
    @ViewBuilder var content: () -> Content

    @State private var unlocked = false
    @State private var prompting = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if unlocked {
                content()
            } else {
                lockView
            }
        }
        .task { await attempt() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { unlocked = false }
        }
    }

    private var lockView: some View {
        VStack(spacing: Spacing.group) {
            Image(systemName: "faceid")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(.white.opacity(0.6))

            Text("Authenticate to view your QR", bundle: .module)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)

            Button {
                Task { await attempt() }
            } label: {
                Text("Unlock", bundle: .module)
                    .frame(maxWidth: .infinity)
                    .frame(height: ControlSize.height)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.black)
            }
            .background(.white, in: .rect(cornerRadius: Radius.button))
            .disabled(prompting)
            .padding(.top, Spacing.tight)
        }
        .frame(maxWidth: .infinity)
    }

    private func attempt() async {
        guard !unlocked, !prompting else { return }

        let context = LAContext()
        var canEvaluateError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &canEvaluateError) else {
            // Without a device passcode there is nothing to fall back to.
            unlocked = true
            return
        }

        prompting = true
        defer { prompting = false }

        let reason = String(localized: "Unlock PeerX to show your QR code.", bundle: .module)
        do {
            unlocked = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
        } catch {
            AppLog.flow.error("biometric failed: \(String(describing: error), privacy: .public)")
        }
    }
}

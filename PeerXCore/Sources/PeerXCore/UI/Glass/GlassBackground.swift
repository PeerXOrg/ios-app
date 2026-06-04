import SwiftUI

public enum LiquidGlassStyle {
    case regular
    case clear

    fileprivate var preset: LiquidGlass {
        switch self {
        case .regular: .regular
        case .clear:   .clear
        }
    }
}

public extension View {
    /// Applies a Liquid Glass material backed by the vendored Metal shaders on iOS 17–25.4
    /// and the native `.glassEffect` on iOS 26+.
    func liquidGlass(
        cornerRadius: CGFloat,
        style: LiquidGlassStyle = .regular,
        tint: Color? = nil
    ) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, style: style, tint: tint))
    }
}

private struct LiquidGlassModifier: ViewModifier {
    let cornerRadius: CGFloat
    let style: LiquidGlassStyle
    let tint: Color?

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(nativeGlass(), in: .rect(cornerRadius: cornerRadius))
        } else {
            content.background {
                GlassMetalRepresentable(
                    cornerRadius: cornerRadius,
                    preset: style.preset,
                    tint: tint.map(UIColor.init)
                )
            }
        }
    }

    @available(iOS 26.0, *)
    private func nativeGlass() -> Glass {
        let base: Glass = switch style {
        case .regular: .regular
        case .clear:   .clear
        }
        return tint.map { base.tint($0) } ?? base
    }
}

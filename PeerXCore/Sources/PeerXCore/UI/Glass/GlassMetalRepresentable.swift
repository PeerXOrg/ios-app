import SwiftUI

struct GlassMetalRepresentable: UIViewRepresentable {
    let cornerRadius: CGFloat
    let preset: LiquidGlass
    let tint: UIColor?

    func makeUIView(context: Context) -> LiquidGlassView {
        var config = preset
        if let tint { config.tintColor = tint }
        let view = LiquidGlassView(config)
        view.layer.cornerRadius = cornerRadius
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        return view
    }

    func updateUIView(_ view: LiquidGlassView, context: Context) {
        view.layer.cornerRadius = cornerRadius
    }
}

// Vendored from https://github.com/DnV1eX/LiquidGlassKit (MIT).
//
//  LiquidGlassView.swift
//  LiquidGlass
//
//  Created by Alexey Demin on 2025-12-05.
//

import UIKit
internal import simd

struct LiquidGlass {

    /// Maximum number of rectangles supported in the shader.
    static let maxRectangles = 16

    /// Mirror the Metal `ShaderUniforms` exactly for buffer binding.
    struct ShaderUniforms {
        var resolution: SIMD2<Float> = .zero
        var contentsScale: Float = .zero
        var touchPoint: SIMD2<Float> = .zero
        var shapeMergeSmoothness: Float = .zero
        var cornerRadius: Float = .zero
        var cornerRoundnessExponent: Float = 2
        var materialTint: SIMD4<Float> = .zero
        var glassThickness: Float
        var refractiveIndex: Float
        var dispersionStrength: Float
        var fresnelDistanceRange: Float
        var fresnelIntensity: Float
        var fresnelEdgeSharpness: Float
        var glareDistanceRange: Float
        var glareAngleConvergence: Float
        var glareOppositeSideBias: Float
        var glareIntensity: Float
        var glareEdgeSharpness: Float
        var glareDirectionOffset: Float
        var rectangleCount: Int32 = .zero
        var rectangles: (
            SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>,
            SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>,
            SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>,
            SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>
        ) = (.zero, .zero, .zero, .zero, .zero, .zero, .zero, .zero,
             .zero, .zero, .zero, .zero, .zero, .zero, .zero, .zero)
    }

    let shaderUniforms: ShaderUniforms
    let backgroundTextureSizeCoefficient: Double
    let backgroundTextureScaleCoefficient: Double
    let backgroundTextureBlurRadius: Double
    var tintColor: UIColor?
    var shadowOverlay: Bool = false

    /// Apple iOS 26 `.regular` glassEffect equivalent — moderate refraction, soft tint adapting to dark/light.
    static let regular = Self.init(
        shaderUniforms: .init(
            glassThickness: 10,
            refractiveIndex: 1.5,
            dispersionStrength: 5,
            fresnelDistanceRange: 70,
            fresnelIntensity: 0,
            fresnelEdgeSharpness: 0,
            glareDistanceRange: 30,
            glareAngleConvergence: 0.1,
            glareOppositeSideBias: 1,
            glareIntensity: 0.1,
            glareEdgeSharpness: -0.15,
            glareDirectionOffset: -.pi / 4
        ),
        backgroundTextureSizeCoefficient: 1,
        backgroundTextureScaleCoefficient: 0.2,
        backgroundTextureBlurRadius: 0.3,
        tintColor: UIColor { $0.userInterfaceStyle == .dark
            ? #colorLiteral(red: 0, green: 0.04958364581, blue: 0.09951775161, alpha: 0.7981493615)
            : #colorLiteral(red: 0.9023525731, green: 0.9509486998, blue: 1, alpha: 0.8002892298)
        }
    )

    /// Apple iOS 26 `.clear` glassEffect equivalent — subtle refraction, no tint, no blur.
    static let clear = Self.init(
        shaderUniforms: .init(
            glassThickness: 6,
            refractiveIndex: 1.2,
            dispersionStrength: 3,
            fresnelDistanceRange: 60,
            fresnelIntensity: 0,
            fresnelEdgeSharpness: 0,
            glareDistanceRange: 25,
            glareAngleConvergence: 0.1,
            glareOppositeSideBias: 1,
            glareIntensity: 0.06,
            glareEdgeSharpness: -0.15,
            glareDirectionOffset: -.pi / 4
        ),
        backgroundTextureSizeCoefficient: 1,
        backgroundTextureScaleCoefficient: 0.4,
        backgroundTextureBlurRadius: 0,
        tintColor: nil
    )
}

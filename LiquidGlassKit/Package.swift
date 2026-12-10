// swift-tools-version: 5.9
import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Configuration
public struct LiquidGlassStyle {
    public var cornerRadius: CGFloat
    public var tint: Color
    public var tintOpacity: Double
    public var refractionIntensity: Double
    public var specularBrightness: Double
    public var chromaticAberration: Bool
    public var interactiveShimmer: Bool

    public init(
        cornerRadius: CGFloat = 24,
        tint: Color = .white,
        tintOpacity: Double = 0.08,
        refractionIntensity: Double = 1.0,
        specularBrightness: Double = 0.85,
        chromaticAberration: Bool = true,
        interactiveShimmer: Bool = true
    ) {
        self.cornerRadius = cornerRadius
        self.tint = tint
        self.tintOpacity = tintOpacity
        self.refractionIntensity = refractionIntensity
        self.specularBrightness = specularBrightness
        self.chromaticAberration = chromaticAberration
        self.interactiveShimmer = interactiveShimmer
    }

    public static let regular = LiquidGlassStyle()
    public static let capsule = LiquidGlassStyle(cornerRadius: 999)
    public static let clear = LiquidGlassStyle(tintOpacity: 0.03, specularBrightness: 0.95)
}

// MARK: - View Modifier
public struct LiquidGlassModifier: ViewModifier {
    let style: LiquidGlassStyle
    @State private var touchLocation: CGPoint = CGPoint(x: 0.5, y: 0.5)
    @State private var isPressing: Bool = false

    public init(style: LiquidGlassStyle = .regular) {
        self.style = style
    }

    public func body(content: Content) -> some View {
        content
            .background(glassBody)
            .clipShape(RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous))
            .overlay(specularRim)
            .overlay(chromaticEdge)
            .shadow(color: Color.black.opacity(0.18), radius: 16, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
            .scaleEffect(isPressing && style.interactiveShimmer ? 0.985 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressing)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard style.interactiveShimmer else { return }
                        isPressing = true
                        touchLocation = value.location
                    }
                    .onEnded { _ in
                        isPressing = false
                    }
            )
    }

    // 1. Base Frosted Refraction + Internal Depth Gradient
    @ViewBuilder
    private var glassBody: some View {
        ZStack {
            // Core blur layer
            Rectangle()
                .fill(.ultraThinMaterial)

            // Secondary high-contrast luminance boost (simulates lens magnification)
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            style.tint.opacity(style.tintOpacity * 1.6),
                            style.tint.opacity(style.tintOpacity * 0.4),
                            Color.black.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.plusLighter)

            // Interactive specular highlight under finger/cursor
            if style.interactiveShimmer && isPressing {
                RadialGradient(
                    colors: [
                        Color.white.opacity(0.28),
                        Color.white.opacity(0.05),
                        Color.clear
                    ],
                    center: UnitPoint(
                        x: max(0, min(1, touchLocation.x / 200)),
                        y: max(0, min(1, touchLocation.y / 80))
                    ),
                    startRadius: 2,
                    endRadius: 110
                )
                .blendMode(.plusLighter)
            }

            // Inner meniscus curve shadow (gives the thick 3D liquid bevel look)
            RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.15), lineWidth: 3)
                .blur(radius: 3)
                .offset(x: 0, y: -1.5)
                .mask(
                    RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
                )
        }
    }

    // 2. Primary Specular Rim Lighting (Top-Left Sun Catch + Bottom-Right Bounce)
    private var specularRim: some View {
        RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: .white.opacity(0.85 * style.specularBrightness), location: 0.0),
                        .init(color: .white.opacity(0.25 * style.specularBrightness), location: 0.25),
                        .init(color: .white.opacity(0.04), location: 0.50),
                        .init(color: .white.opacity(0.18 * style.specularBrightness), location: 0.82),
                        .init(color: .white.opacity(0.55 * style.specularBrightness), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.25
            )
            .blendMode(.plusLighter)
    }

    // 3. Subtle Chromatic Dispersion Edge (Simulates light splitting at steep glass angles)
    @ViewBuilder
    private var chromaticEdge: some View {
        if style.chromaticAberration {
            RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
                .strokeBorder(
                    AngularGradient(
                        colors: [
                            Color.cyan.opacity(0.22),
                            Color.clear,
                            Color.purple.opacity(0.18),
                            Color.clear,
                            Color.cyan.opacity(0.22)
                        ],
                        center: .center
                    ),
                    lineWidth: 1.0
                )
                .padding(0.75)
                .blendMode(.screen)
        }
    }
}

// MARK: - View Extension API
public extension View {
    /// Applies a hard-coded Liquid Glass optical material to any view.
    func liquidGlass(_ style: LiquidGlassStyle = .regular) -> some View {
        self.modifier(LiquidGlassModifier(style: style))
    }

    /// Convenience overload for custom corner radius.
    func liquidGlass(
        cornerRadius: CGFloat,
        tint: Color = .white,
        chromaticAberration: Bool = true
    ) -> some View {
        self.modifier(
            LiquidGlassModifier(
                style: LiquidGlassStyle(
                    cornerRadius: cornerRadius,
                    tint: tint,
                    chromaticAberration: chromaticAberration
                )
            )
        )
    }
}

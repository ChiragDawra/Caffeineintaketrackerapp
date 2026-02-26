import SwiftUI

// MARK: - Whipped Cream Watermark Background

/// A decorative organic cream/foam blob used as a subtle background watermark.
/// Use at very low opacity (0.04–0.08) over dark backgrounds.
struct WatermarkBlob: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Main foam blob — like a latte art swirl/cloud
        path.move(to: CGPoint(x: w * 0.5, y: h * 0.08))

        path.addCurve(
            to: CGPoint(x: w * 0.82, y: h * 0.22),
            control1: CGPoint(x: w * 0.68, y: h * 0.04),
            control2: CGPoint(x: w * 0.82, y: h * 0.10)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.45),
            control1: CGPoint(x: w * 0.92, y: h * 0.30),
            control2: CGPoint(x: w * 0.97, y: h * 0.38)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.78, y: h * 0.68),
            control1: CGPoint(x: w * 0.87, y: h * 0.56),
            control2: CGPoint(x: w * 0.90, y: h * 0.64)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.55, y: h * 0.78),
            control1: CGPoint(x: w * 0.68, y: h * 0.74),
            control2: CGPoint(x: w * 0.62, y: h * 0.82)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.30, y: h * 0.72),
            control1: CGPoint(x: w * 0.45, y: h * 0.74),
            control2: CGPoint(x: w * 0.37, y: h * 0.80)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.52),
            control1: CGPoint(x: w * 0.18, y: h * 0.66),
            control2: CGPoint(x: w * 0.06, y: h * 0.62)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.28),
            control1: CGPoint(x: w * 0.14, y: h * 0.40),
            control2: CGPoint(x: w * 0.06, y: h * 0.34)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.34, y: h * 0.12),
            control1: CGPoint(x: w * 0.20, y: h * 0.18),
            control2: CGPoint(x: w * 0.26, y: h * 0.10)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.08),
            control1: CGPoint(x: w * 0.40, y: h * 0.14),
            control2: CGPoint(x: w * 0.44, y: h * 0.06)
        )

        path.closeSubpath()

        // Inner swirl accent — smaller blob offset
        let cx = w * 0.52, cy = h * 0.42
        let r = min(w, h) * 0.18
        path.move(to: CGPoint(x: cx + r, y: cy))
        path.addCurve(
            to: CGPoint(x: cx, y: cy + r),
            control1: CGPoint(x: cx + r, y: cy + r * 0.55),
            control2: CGPoint(x: cx + r * 0.55, y: cy + r)
        )
        path.addCurve(
            to: CGPoint(x: cx - r, y: cy),
            control1: CGPoint(x: cx - r * 0.55, y: cy + r),
            control2: CGPoint(x: cx - r, y: cy + r * 0.55)
        )
        path.addCurve(
            to: CGPoint(x: cx, y: cy - r),
            control1: CGPoint(x: cx - r, y: cy - r * 0.55),
            control2: CGPoint(x: cx - r * 0.55, y: cy - r)
        )
        path.addCurve(
            to: CGPoint(x: cx + r, y: cy),
            control1: CGPoint(x: cx + r * 0.55, y: cy - r),
            control2: CGPoint(x: cx + r, y: cy - r * 0.55)
        )

        return path
    }
}

// MARK: - Full-Screen Watermark Background Modifier

struct WatermarkBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            content

            // Watermark layer
            GeometryReader { geo in
                ZStack {
                    // Top-right cream swirl
                    WatermarkBlob()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "C8A96E").opacity(0.07),
                                    Color(hex: "C8A96E").opacity(0.02)
                                ],
                                center: .center,
                                startRadius: 10,
                                endRadius: 200
                            )
                        )
                        .frame(width: 360, height: 340)
                        .offset(x: geo.size.width * 0.25, y: -60)
                        .rotationEffect(.degrees(25))
                        .allowsHitTesting(false)

                    // Bottom-left smaller accent
                    WatermarkBlob()
                        .fill(Color(hex: "C8A96E").opacity(0.035))
                        .frame(width: 240, height: 230)
                        .offset(x: -geo.size.width * 0.30, y: geo.size.height * 0.55)
                        .rotationEffect(.degrees(-15))
                        .allowsHitTesting(false)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

extension View {
    func withWatermarkBackground() -> some View {
        self.modifier(WatermarkBackground())
    }
}

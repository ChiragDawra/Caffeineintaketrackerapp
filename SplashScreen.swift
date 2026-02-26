import SwiftUI

struct SplashScreen: View {
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var shimmerOffset: CGFloat = -200
    @State private var glowPulse: Bool = false

    var body: some View {
        ZStack {
            // Background
            AppTheme.bgPrimary.ignoresSafeArea()

            // Subtle cream watermark blob behind logo
            WatermarkBlob()
                .fill(Color(hex: "C8A96E"))   // brand cream — without .fill() a Shape renders in plain white
                .frame(width: 380, height: 360)
                .opacity(0.06)
                .offset(y: -40)
                .scaleEffect(1.4)

            VStack(spacing: 28) {
                // Logo mark
                ZStack {
                    // Outer glow ring
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [AppTheme.brand.opacity(glowPulse ? 0.25 : 0.1), .clear],
                                center: .center,
                                startRadius: 40,
                                endRadius: 100
                            )
                        )
                        .frame(width: 160, height: 160)
                        .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: glowPulse)

                    // Icon container
                    ZStack {
                        RoundedRectangle(cornerRadius: 30)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "2A2218"), Color(hex: "1A1A1A")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 96, height: 96)
                            .overlay(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(
                                        LinearGradient(
                                            colors: [AppTheme.brand.opacity(0.8), AppTheme.brandDark.opacity(0.4)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            .shadow(color: AppTheme.brand.opacity(0.3), radius: 20, y: 6)

                        // Coffee cup icon
                        VStack(spacing: 0) {
                            Text("☕")
                                .font(.system(size: 44))
                        }

                        // Shimmer overlay
                        RoundedRectangle(cornerRadius: 30)
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.12), .clear],
                                    startPoint: .init(x: 0, y: 0.5),
                                    endPoint: .init(x: 1, y: 0.5)
                                )
                            )
                            .frame(width: 96, height: 96)
                            .offset(x: shimmerOffset)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                // App name
                VStack(spacing: 8) {
                    Text("Caffeine")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    + Text(" Tracker")
                        .font(.system(size: 38, weight: .light, design: .rounded))
                        .foregroundColor(AppTheme.brand)

                    Text("Track · Optimize · Thrive")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textMuted)
                        .kerning(2.0)
                }
                .opacity(textOpacity)
            }

            // Bottom tagline
            VStack {
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(AppTheme.brand)
                        .frame(width: 5, height: 5)
                    Text("Powered by caffeine science")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textMuted)
                    Circle()
                        .fill(AppTheme.brand)
                        .frame(width: 5, height: 5)
                }
                .opacity(textOpacity)
                .padding(.bottom, 52)
            }
        }
        .onAppear {
            // Logo pop-in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.65).delay(0.1)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            // Text fade
            withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
                textOpacity = 1.0
            }
            // Shimmer sweep
            withAnimation(.easeInOut(duration: 0.9).delay(0.7)) {
                shimmerOffset = 200
            }
            // Glow pulse
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                glowPulse = true
            }
        }
    }
}

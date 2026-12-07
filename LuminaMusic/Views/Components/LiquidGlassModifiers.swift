import SwiftUI

struct LiquidGlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 24
    var tintOpacity: Double = 0.10

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(tintOpacity + 0.06),
                                    Color.white.opacity(tintOpacity * 0.35)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.45),
                                Color.white.opacity(0.10),
                                Color.white.opacity(0.24)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: Color.black.opacity(0.28), radius: 18, x: 0, y: 10)
    }
}

struct LiquidGlassCapsuleModifier: ViewModifier {
    var tintOpacity: Double = 0.12

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)

                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(tintOpacity + 0.06),
                                    Color.white.opacity(tintOpacity * 0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.48),
                                Color.white.opacity(0.08),
                                Color.white.opacity(0.26)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: Color.black.opacity(0.25), radius: 14, x: 0, y: 8)
    }
}

struct LiquidGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct AmbientBackdrop: View {
    var artworkURL: URL?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.07, blue: 0.12),
                    Color(red: 0.09, green: 0.05, blue: 0.14),
                    Color(red: 0.03, green: 0.04, blue: 0.07)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if let artworkURL {
                ArtworkImage(url: artworkURL, cornerRadius: 0)
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .blur(radius: 75)
                    .scaleEffect(1.3)
                    .opacity(0.45)
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.6), value: artworkURL)
            }

            // Subtle ambient orbs to give depth behind Liquid Glass
            Circle()
                .fill(Color.cyan.opacity(0.14))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: -110, y: -220)
                .allowsHitTesting(false)

            Circle()
                .fill(Color.indigo.opacity(0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: 130, y: 210)
                .allowsHitTesting(false)
        }
    }
}

extension View {
    func liquidGlassCard(cornerRadius: CGFloat = 24, tintOpacity: Double = 0.10) -> some View {
        modifier(LiquidGlassCardModifier(cornerRadius: cornerRadius, tintOpacity: tintOpacity))
    }

    func liquidGlassCapsule(tintOpacity: Double = 0.12) -> some View {
        modifier(LiquidGlassCapsuleModifier(tintOpacity: tintOpacity))
    }
}

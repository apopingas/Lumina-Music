import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var player: AudioPlayerService

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Ajustes")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 12)

                VStack(alignment: .leading, spacing: 14) {
                    Text("Apariencia Liquid Glass")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))

                    Toggle(isOn: $settings.dynamicAmbientBackground) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Fondo ambiental dinámico")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Adapta el color del cristal a la carátula actual")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }
                    .tint(.cyan)

                    Divider().background(Color.white.opacity(0.15))

                    Toggle(isOn: $settings.enableSyncedLyrics) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Letras sincronizadas (LRCLIB)")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Muestra letras en tiempo real al reproducir")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }
                    .tint(.cyan)
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24, tintOpacity: 0.08)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Servidor Personalizado (Opcional)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))

                    Text("Por defecto usa Audius (catálogo abierto sin anuncios) y archivos locales. Si tienes una instancia propia compatible con JSON de búsqueda, pégala aquí:")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.62))

                    TextField("https://tu-instancia-personal.ejemplo", text: $settings.customServerURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24, tintOpacity: 0.08)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Acerca de Lumina")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                    Text("Reproductor minimalista sin anuncios con interfaz Liquid Glass, letras sincronizadas vía LRCLIB, reproducción en segundo plano y soporte para importación local.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.68))
                }
                .padding(18)
                .liquidGlassCard(cornerRadius: 24, tintOpacity: 0.08)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, player.currentTrack != nil ? 150 : 95)
        }
    }
}

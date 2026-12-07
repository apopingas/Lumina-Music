# Lumina Music (iOS — Liquid Glass)

Reproductor de música minimalista para iOS con estética **Liquid Glass**, sin anuncios, letras sincronizadas en tiempo real, reproducción en segundo plano y compilación automática a `.ipa` mediante **GitHub Actions** (ideal para instalar por sideloading).

## Características incluidas
- **Interfaz Liquid Glass**: tarjetas, cápsulas y barra de navegación translúcidas con brillos especulares, desenfoque ambiental dinámico adaptado a la carátula y animaciones fluidas.
- **Sin anuncios**: reproducción continua usando el catálogo abierto de **Audius**, importación de archivos **locales** (`MP3`, `M4A`, `FLAC`, `WAV`) desde la app Archivos de iOS, y soporte opcional para un **servidor propio** en Ajustes.
- **Letras sincronizadas**: integración con **LRCLIB** (`lrclib.net`) con auto-scroll y toque en cualquier línea para saltar a ese segundo de la canción.
- **Audio nativo iOS (`AVPlayer`)**: reproducción en segundo plano, controles en pantalla de bloqueo y Centro de Control (`MPNowPlayingInfoCenter`), cola de reproducción, modo aleatorio, repetición y temporizador de apagado.
- **Biblioteca local**: favoritos, historial reciente y playlists personalizadas guardadas en el dispositivo.

## Cómo compilar el `.ipa` desde Windows con GitHub Actions

1. Crea un repositorio nuevo en GitHub (público o privado).
2. Sube todo el contenido de esta carpeta al repositorio (`main` o `master`):
   ```bash
   git init
   git add .
   git commit -m "Initial LuminaMusic iOS project"
   git branch -M main
   git remote add origin https://github.com/TU_USUARIO/TU_REPO.git
   git push -u origin main
   ```
3. Ve a la pestaña **Actions** en tu repositorio de GitHub.
4. Verás el workflow **Build Unsigned iOS IPA** ejecutándose en un runner de macOS.
5. Cuando termine (tarda ~2-3 minutos), entra a la ejecución y descarga el artifact **`LuminaMusic-IPA`** (descomprime el `.zip` para obtener `LuminaMusic.ipa`).

## Cómo instalar el `.ipa` en tu iPhone (Sideloading)
- **SideStore / AltStore**: abre `LuminaMusic.ipa` directamente desde la app en tu iPhone (con tu Apple ID gratuito; requiere refresco cada 7 días o automático con SideStore).
- **Sideloadly (Windows)**: conecta tu iPhone por USB, arrastra `LuminaMusic.ipa`, pon tu Apple ID y pulsa **Start**.
- **TrollStore** (si tu versión de iOS es compatible): instala el `.ipa` directamente de forma permanente sin firma.

import SwiftUI

struct NowPlayingView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var player: AudioPlayerService
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var settings: AppSettings

    @State private var showLyrics = false
    @State private var showQueue = false
    @State private var isDraggingSlider = false
    @State private var dragTime: TimeInterval = 0

    private var displayedTime: TimeInterval {
        isDraggingSlider ? dragTime : player.currentTime
    }

    private var totalDuration: TimeInterval {
        max(player.duration, player.currentTrack?.duration ?? 1, 1)
    }

    var body: some View {
        ZStack {
            AmbientBackdrop(artworkURL: player.currentTrack?.artworkURL)

            VStack(spacing: 18) {
                topBar

                if let track = player.currentTrack {
                    if showLyrics {
                        LyricsView(track: track)
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    } else {
                        artworkSection(track: track)
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    }

                    trackInfoRow(track: track)

                    progressSection

                    controlsRow

                    bottomUtilityBar(track: track)
                } else {
                    Spacer()
                    Text("No hay nada reproduciéndose")
                        .foregroundStyle(.white.opacity(0.6))
                    Spacer()
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showQueue) {
            queueSheet
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.height > 110 {
                        dismiss()
                    }
                }
        )
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .liquidGlassCapsule()
            }
            .buttonStyle(LiquidGlassButtonStyle())

            Spacer()

            Capsule()
                .fill(Color.white.opacity(0.35))
                .frame(width: 42, height: 5)

            Spacer()

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    showLyrics.toggle()
                }
            } label: {
                Image(systemName: showLyrics ? "quote.bubble.fill" : "quote.bubble")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(showLyrics ? .cyan : .white)
                    .frame(width: 38, height: 38)
                    .liquidGlassCapsule()
            }
            .buttonStyle(LiquidGlassButtonStyle())
        }
    }

    private func artworkSection(track: Track) -> some View {
        Spacer(minLength: 8)
            .overlay {
                ArtworkImage(url: track.artworkURL, cornerRadius: 28)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 320, maxHeight: 320)
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.45), radius: 28, x: 0, y: 18)
                    .scaleEffect(player.isPlaying ? 1.0 : 0.90)
                    .animation(.spring(response: 0.45, dampingFraction: 0.72), value: player.isPlaying)
            }
            .frame(maxHeight: 340)
    }

    private func trackInfoRow(track: Track) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(track.title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(track.artist)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.70))
                    .lineLimit(1)
            }

            Spacer()

            Button {
                library.toggleFavorite(track)
            } label: {
                let fav = library.isFavorite(track)
                Image(systemName: fav ? "heart.fill" : "heart")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(fav ? .pink : .white.opacity(0.8))
                    .frame(width: 44, height: 44)
                    .liquidGlassCapsule()
            }
            .buttonStyle(LiquidGlassButtonStyle())
        }
    }

    private var progressSection: some View {
        VStack(spacing: 6) {
            Slider(
                value: Binding(
                    get: { displayedTime },
                    set: { newValue in
                        isDraggingSlider = true
                        dragTime = newValue
                    }
                ),
                in: 0...totalDuration,
                onEditingChanged: { editing in
                    if !editing {
                        player.seek(to: dragTime)
                        isDraggingSlider = false
                    }
                }
            )
            .tint(.white)

            HStack {
                Text(formatTime(displayedTime))
                Spacer()
                Text(formatTime(totalDuration))
            }
            .font(.system(size: 12, weight: .medium, design: .monospaced))
            .foregroundStyle(.white.opacity(0.6))
        }
    }

    private var controlsRow: some View {
        HStack(spacing: 24) {
            Button {
                player.toggleShuffle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.isShuffled ? .cyan : .white.opacity(0.7))
            }
            .buttonStyle(LiquidGlassButtonStyle())

            Button {
                player.previousTrack()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .buttonStyle(LiquidGlassButtonStyle())

            Button {
                player.togglePlayPause()
            } label: {
                ZStack {
                    if player.isBuffering {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(.white)
                            .offset(x: player.isPlaying ? 0 : 2)
                    }
                }
                .frame(width: 76, height: 76)
                .liquidGlassCapsule(tintOpacity: 0.22)
            }
            .buttonStyle(LiquidGlassButtonStyle())

            Button {
                player.nextTrack()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .buttonStyle(LiquidGlassButtonStyle())

            Button {
                player.cycleRepeatMode()
            } label: {
                Image(systemName: player.repeatMode.iconName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(player.repeatMode == .off ? .white.opacity(0.7) : .cyan)
            }
            .buttonStyle(LiquidGlassButtonStyle())
        }
        .padding(.vertical, 6)
    }

    private func bottomUtilityBar(track: Track) -> some View {
        HStack(spacing: 16) {
            Menu {
                ForEach(library.playlists) { playlist in
                    Button(playlist.name) {
                        library.addTrack(track, to: playlist.id)
                    }
                }
                if library.playlists.isEmpty {
                    Text("Crea una playlist en Biblioteca")
                }
            } label: {
                Label("Playlist", systemImage: "text.badge.plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .liquidGlassCapsule()
            }

            Menu {
                Button("Desactivar") { player.setSleepTimer(minutes: nil) }
                Button("15 minutos") { player.setSleepTimer(minutes: 15) }
                Button("30 minutos") { player.setSleepTimer(minutes: 30) }
                Button("60 minutos") { player.setSleepTimer(minutes: 60) }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "moon.zzz")
                    if let mins = player.sleepTimerMinutes {
                        Text("\(mins)m")
                    }
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(player.sleepTimerMinutes != nil ? .cyan : .white.opacity(0.85))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .liquidGlassCapsule()
            }

            Spacer()

            Button {
                showQueue = true
            } label: {
                Label("Cola", systemImage: "list.bullet")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .liquidGlassCapsule()
            }
            .buttonStyle(LiquidGlassButtonStyle())
        }
    }

    private var queueSheet: some View {
        NavigationStack {
            ZStack {
                AmbientBackdrop(artworkURL: player.currentTrack?.artworkURL)

                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(player.queue) { track in
                            TrackRowView(
                                track: track,
                                isCurrent: player.currentTrack?.id == track.id,
                                isPlaying: player.isPlaying,
                                onTap: {
                                    player.play(track: track, in: player.queue)
                                }
                            )
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Cola de reproducción")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { showQueue = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func formatTime(_ time: TimeInterval) -> String {
        guard time.isFinite, time >= 0 else { return "0:00" }
        let total = Int(time)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

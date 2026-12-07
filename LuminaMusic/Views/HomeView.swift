import SwiftUI

struct HomeView: View {
    @EnvironmentObject var player: AudioPlayerService
    @EnvironmentObject var library: LibraryStore

    @State private var trendingTracks: [Track] = []
    @State private var selectedGenre = "Todo"
    @State private var isLoading = false
    @State private var errorMessage: String? = nil

    private let genres = ["Todo", "Electronic", "Hip-Hop/Rap", "Pop", "Lo-Fi", "Rock", "Ambient"]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection

                    genrePills

                    if !library.recentlyPlayed.isEmpty {
                        recentSection
                    }

                    trendingSection
                }
                .padding(.top, 12)
                .padding(.bottom, player.currentTrack != nil ? 150 : 95)
            }
            .refreshable {
                await loadTrending(force: true)
            }
            .task {
                if trendingTracks.isEmpty {
                    await loadTrending()
                }
            }
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Lumina")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Música abierta, fluida y sin anuncios")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    private var genrePills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(genres, id: \.self) { genre in
                    let active = selectedGenre == genre
                    Button {
                        selectedGenre = genre
                        Task { await loadTrending(force: true) }
                    } label: {
                        Text(genre)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(active ? .black : .white.opacity(0.85))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background {
                                if active {
                                    Capsule().fill(Color.white)
                                } else {
                                    Capsule().fill(Color.white.opacity(0.10))
                                        .overlay {
                                            Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8)
                                        }
                                }
                            }
                    }
                    .buttonStyle(LiquidGlassButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Escuchado recientemente")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(library.recentlyPlayed.prefix(10)) { track in
                        Button {
                            player.play(track: track, in: library.recentlyPlayed)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                ArtworkImage(url: track.artworkURL, cornerRadius: 16)
                                    .frame(width: 132, height: 132)

                                Text(track.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)

                                Text(track.artist)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.62))
                                    .lineLimit(1)
                            }
                            .frame(width: 132)
                            .padding(10)
                            .liquidGlassCard(cornerRadius: 20, tintOpacity: 0.08)
                        }
                        .buttonStyle(LiquidGlassButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tendencias")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
            }
            .padding(.horizontal, 20)

            if let errorMessage, trendingTracks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 28))
                        .foregroundStyle(.white.opacity(0.6))
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                    Button("Reintentar") {
                        Task { await loadTrending(force: true) }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .liquidGlassCapsule()
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .liquidGlassCard(cornerRadius: 24)
                .padding(.horizontal, 20)
            } else {
                LazyVStack(spacing: 6) {
                    ForEach(trendingTracks) { track in
                        TrackRowView(
                            track: track,
                            isCurrent: player.currentTrack?.id == track.id,
                            isPlaying: player.isPlaying,
                            onTap: {
                                player.play(track: track, in: trendingTracks)
                            },
                            onFavoriteToggle: {
                                library.toggleFavorite(track)
                            },
                            isFavorite: library.isFavorite(track),
                            onQueueNext: {
                                player.enqueueNext(track)
                            }
                        )
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .liquidGlassCard(cornerRadius: 24, tintOpacity: 0.07)
                .padding(.horizontal, 16)
            }
        }
    }

    private func loadTrending(force: Bool = false) async {
        if isLoading && !force { return }
        isLoading = true
        errorMessage = nil
        do {
            let tracks = try await AudiusService.shared.fetchTrending(genre: selectedGenre, limit: 25)
            trendingTracks = tracks
        } catch {
            errorMessage = "No se pudo cargar el catálogo abierto. Verifica tu conexión."
        }
        isLoading = false
    }
}

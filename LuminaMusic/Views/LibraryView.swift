import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject var player: AudioPlayerService
    @EnvironmentObject var library: LibraryStore

    @State private var selectedSegment = 0
    @State private var showFileImporter = false
    @State private var showNewPlaylistAlert = false
    @State private var newPlaylistName = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    Text("Biblioteca")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Spacer()

                    Button {
                        showFileImporter = true
                    } label: {
                        Label("Importar", systemImage: "plus")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .liquidGlassCapsule()
                    }
                    .buttonStyle(LiquidGlassButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                Picker("", selection: $selectedSegment) {
                    Text("Favoritos").tag(0)
                    Text("Locales").tag(1)
                    Text("Playlists").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                ScrollView(showsIndicators: false) {
                    Group {
                        if selectedSegment == 0 {
                            tracksList(
                                library.favorites,
                                emptyTitle: "Sin favoritos todavía",
                                emptySubtitle: "Toca el corazón en cualquier canción para guardarla aquí."
                            )
                        } else if selectedSegment == 1 {
                            tracksList(
                                library.localTracks,
                                emptyTitle: "Sin archivos locales",
                                emptySubtitle: "Importa archivos MP3, M4A, FLAC o WAV desde tu iPhone."
                            )
                        } else {
                            playlistsSection
                        }
                    }
                    .padding(.bottom, player.currentTrack != nil ? 150 : 95)
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.audio],
                allowsMultipleSelection: true
            ) { result in
                guard case .success(let urls) = result else { return }
                Task {
                    for url in urls {
                        if let track = try? await LocalLibraryService.importAudioFile(from: url) {
                            library.addLocalTrack(track)
                        }
                    }
                }
            }
            .alert("Nueva Playlist", isPresented: $showNewPlaylistAlert) {
                TextField("Nombre de la playlist", text: $newPlaylistName)
                Button("Crear") {
                    library.createPlaylist(name: newPlaylistName)
                    newPlaylistName = ""
                }
                Button("Cancelar", role: .cancel) {
                    newPlaylistName = ""
                }
            }
        }
    }

    @ViewBuilder
    private func tracksList(_ tracks: [Track], emptyTitle: String, emptySubtitle: String) -> some View {
        if tracks.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "music.note")
                    .font(.system(size: 34))
                    .foregroundStyle(.white.opacity(0.45))
                Text(emptyTitle)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text(emptySubtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .liquidGlassCard(cornerRadius: 24)
            .padding(.horizontal, 16)
        } else {
            LazyVStack(spacing: 6) {
                ForEach(tracks) { track in
                    TrackRowView(
                        track: track,
                        isCurrent: player.currentTrack?.id == track.id,
                        isPlaying: player.isPlaying,
                        onTap: {
                            player.play(track: track, in: tracks)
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

    private var playlistsSection: some View {
        VStack(spacing: 14) {
            Button {
                showNewPlaylistAlert = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                    Text("Crear nueva playlist")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                }
                .foregroundStyle(.white)
                .padding(16)
                .liquidGlassCard(cornerRadius: 20, tintOpacity: 0.12)
            }
            .buttonStyle(LiquidGlassButtonStyle())
            .padding(.horizontal, 16)

            ForEach(library.playlists) { playlist in
                let tracks = library.tracks(for: playlist)
                Button {
                    if let first = tracks.first {
                        player.play(track: first, in: tracks)
                    }
                } label: {
                    HStack(spacing: 14) {
                        ArtworkImage(url: tracks.first?.artworkURL, cornerRadius: 12)
                            .frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(playlist.name)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("\(tracks.count) canciones")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(14)
                    .liquidGlassCard(cornerRadius: 20, tintOpacity: 0.08)
                }
                .buttonStyle(LiquidGlassButtonStyle())
                .padding(.horizontal, 16)
            }
        }
    }
}

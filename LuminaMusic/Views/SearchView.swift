import SwiftUI

struct SearchView: View {
    @EnvironmentObject var player: AudioPlayerService
    @EnvironmentObject var library: LibraryStore
    @EnvironmentObject var settings: AppSettings

    @State private var query = ""
    @State private var results: [Track] = []
    @State private var isSearching = false
    @State private var hasSearched = false
    @State private var searchTask: Task<Void, Never>? = nil

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Buscar")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white.opacity(0.6))

                    TextField("Canciones, artistas o tu música local...", text: $query)
                        .foregroundStyle(.white)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .onSubmit {
                            triggerSearch(immediate: true)
                        }

                    if !query.isEmpty {
                        Button {
                            query = ""
                            results = []
                            hasSearched = false
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .liquidGlassCapsule(tintOpacity: 0.12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            if isSearching {
                Spacer()
                ProgressView("Buscando...")
                    .tint(.white)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
            } else if results.isEmpty && hasSearched {
                Spacer()
                VStack(spacing: 10) {
                    Image(systemName: "music.quarternote.3")
                        .font(.system(size: 38))
                        .foregroundStyle(.white.opacity(0.45))
                    Text("Sin resultados para \"\(query)\"")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
            } else if results.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "waveform.and.magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.4))
                    Text("Explora millones de pistas abiertas\ny tu biblioteca local")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 6) {
                        ForEach(results) { track in
                            TrackRowView(
                                track: track,
                                isCurrent: player.currentTrack?.id == track.id,
                                isPlaying: player.isPlaying,
                                onTap: {
                                    player.play(track: track, in: results)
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
                    .padding(.bottom, player.currentTrack != nil ? 150 : 95)
                }
            }
        }
        .onChange(of: query) { _, _ in
            triggerSearch(immediate: false)
        }
    }

    private func triggerSearch(immediate: Bool) {
        searchTask?.cancel()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            results = []
            hasSearched = false
            return
        }

        searchTask = Task {
            if !immediate {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            guard !Task.isCancelled else { return }

            isSearching = true
            let localMatches = library.localTracks.filter {
                $0.title.localizedCaseInsensitiveContains(trimmed) ||
                $0.artist.localizedCaseInsensitiveContains(trimmed)
            }

            var remoteTracks: [Track] = []
            if !settings.customServerURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                remoteTracks = (try? await AudiusService.shared.searchCustomServer(
                    baseURL: settings.customServerURL,
                    query: trimmed
                )) ?? []
            }

            if remoteTracks.isEmpty {
                remoteTracks = (try? await AudiusService.shared.searchTracks(query: trimmed)) ?? []
            }

            guard !Task.isCancelled else { return }
            results = localMatches + remoteTracks
            hasSearched = true
            isSearching = false
        }
    }
}

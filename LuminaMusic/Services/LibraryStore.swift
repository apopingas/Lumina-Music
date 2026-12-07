import Foundation

@MainActor
final class LibraryStore: ObservableObject {
    @Published var favorites: [Track] = []
    @Published var recentlyPlayed: [Track] = []
    @Published var localTracks: [Track] = []
    @Published var playlists: [UserPlaylist] = []

    private struct PersistedData: Codable {
        var favorites: [Track]
        var recentlyPlayed: [Track]
        var localTracks: [Track]
        var playlists: [UserPlaylist]
    }

    private var storeURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("lumina_library.json")
    }

    init() {
        load()
    }

    func isFavorite(_ track: Track) -> Bool {
        favorites.contains(where: { $0.id == track.id })
    }

    func toggleFavorite(_ track: Track) {
        if let idx = favorites.firstIndex(where: { $0.id == track.id }) {
            favorites.remove(at: idx)
        } else {
            favorites.insert(track, at: 0)
        }
        save()
    }

    func recordPlay(_ track: Track) {
        recentlyPlayed.removeAll(where: { $0.id == track.id })
        recentlyPlayed.insert(track, at: 0)
        if recentlyPlayed.count > 25 {
            recentlyPlayed = Array(recentlyPlayed.prefix(25))
        }
        save()
    }

    func addLocalTrack(_ track: Track) {
        localTracks.insert(track, at: 0)
        save()
    }

    func removeLocalTrack(_ track: Track) {
        localTracks.removeAll(where: { $0.id == track.id })
        if let fileName = track.localFileName {
            let fileURL = LocalLibraryService.importedAudioDirectory.appendingPathComponent(fileName)
            try? FileManager.default.removeItem(at: fileURL)
        }
        save()
    }

    func createPlaylist(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        playlists.append(UserPlaylist(name: trimmed))
        save()
    }

    func addTrack(_ track: Track, to playlistID: UUID) {
        guard let index = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        if !playlists[index].trackIDs.contains(track.id) {
            playlists[index].trackIDs.append(track.id)
        }
        if !favorites.contains(where: { $0.id == track.id }) && !localTracks.contains(where: { $0.id == track.id }) {
            // Keep track resolvable via recentlyPlayed/favorites cache if needed
            if !recentlyPlayed.contains(where: { $0.id == track.id }) {
                recentlyPlayed.append(track)
            }
        }
        save()
    }

    func tracks(for playlist: UserPlaylist) -> [Track] {
        let allKnown = favorites + localTracks + recentlyPlayed
        let map = Dictionary(allKnown.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return playlist.trackIDs.compactMap { map[$0] }
    }

    private func load() {
        guard let data = try? Data(contentsOf: storeURL),
              let decoded = try? JSONDecoder().decode(PersistedData.self, from: data) else {
            return
        }
        favorites = decoded.favorites
        recentlyPlayed = decoded.recentlyPlayed
        localTracks = decoded.localTracks
        playlists = decoded.playlists
    }

    private func save() {
        let payload = PersistedData(
            favorites: favorites,
            recentlyPlayed: recentlyPlayed,
            localTracks: localTracks,
            playlists: playlists
        )
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: storeURL, options: .atomic)
        }
    }
}

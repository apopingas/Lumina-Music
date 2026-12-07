import Foundation

enum TrackSource: String, Codable, Hashable {
    case audius
    case local
    case customServer
}

struct Track: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let artist: String
    let album: String?
    let duration: TimeInterval
    let artworkURL: URL?
    let streamURL: URL?
    let localFileName: String?
    let source: TrackSource
    let genre: String?

    var formattedDuration: String {
        guard duration.isFinite, duration > 0 else { return "0:00" }
        let totalSeconds = Int(duration)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// Resolves the playable URL dynamically (supports sandboxed local Documents directory).
    func resolvedPlayableURL() -> URL? {
        if source == .local, let localFileName {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            return docs?.appendingPathComponent("ImportedAudio").appendingPathComponent(localFileName)
        }
        return streamURL
    }
}

struct UserPlaylist: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var trackIDs: [String]
    var createdAt: Date

    init(id: UUID = UUID(), name: String, trackIDs: [String] = [], createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.trackIDs = trackIDs
        self.createdAt = createdAt
    }
}

struct LyricLine: Identifiable, Hashable {
    let id = UUID()
    let time: TimeInterval
    let text: String
}

struct LyricsResult: Hashable {
    let trackName: String
    let artistName: String
    let syncedLines: [LyricLine]
    let plainLyrics: String?
    let isSynced: Bool
}

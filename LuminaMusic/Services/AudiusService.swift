import Foundation

actor AudiusService {
    static let shared = AudiusService()

    private var cachedHost: String?
    private let fallbackHost = "https://discoveryprovider.audius.co"
    private let appName = "LuminaMusic"

    private struct DiscoveryResponse: Decodable {
        let data: [String]
    }

    private struct TracksEnvelope: Decodable {
        let data: [AudiusTrack]
    }

    private struct AudiusTrack: Decodable {
        let id: String
        let title: String
        let duration: Double?
        let genre: String?
        let user: AudiusUser
        let artwork: AudiusArtwork?
    }

    private struct AudiusUser: Decodable {
        let name: String
    }

    private struct AudiusArtwork: Decodable {
        let small: String?
        let medium: String?
        let large: String?

        enum CodingKeys: String, CodingKey {
            case small = "150x150"
            case medium = "480x480"
            case large = "1000x1000"
        }
    }

    private func resolveHost() async -> String {
        if let cachedHost {
            return cachedHost
        }

        guard let url = URL(string: "https://api.audius.co") else {
            return fallbackHost
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(DiscoveryResponse.self, from: data)
            if let first = decoded.data.first(where: { $0.hasPrefix("https://") }) {
                cachedHost = first
                return first
            }
        } catch {
            print("Audius host discovery fallback: \(error.localizedDescription)")
        }

        cachedHost = fallbackHost
        return fallbackHost
    }

    func fetchTrending(genre: String? = nil, limit: Int = 25) async throws -> [Track] {
        let host = await resolveHost()
        var components = URLComponents(string: "\(host)/v1/tracks/trending")
        var queryItems = [
            URLQueryItem(name: "app_name", value: appName),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        if let genre, !genre.isEmpty, genre != "Todo" {
            queryItems.append(URLQueryItem(name: "genre", value: genre))
        }
        components?.queryItems = queryItems

        guard let url = components?.url else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TracksEnvelope.self, from: data)
        return response.data.map { mapTrack($0, host: host) }
    }

    func searchTracks(query: String, limit: Int = 30) async throws -> [Track] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let host = await resolveHost()
        var components = URLComponents(string: "\(host)/v1/tracks/search")
        components?.queryItems = [
            URLQueryItem(name: "query", value: trimmed),
            URLQueryItem(name: "app_name", value: appName),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]

        guard let url = components?.url else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TracksEnvelope.self, from: data)
        return response.data.map { mapTrack($0, host: host) }
    }

    /// Optional custom JSON endpoint (e.g. self-hosted Piped/Open-API compatible server)
    /// Expects JSON array or {"items":[...]} with title, uploaderName/artist, url/streamUrl, thumbnail, duration.
    func searchCustomServer(baseURL: String, query: String) async throws -> [Track] {
        let cleanBase = baseURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !cleanBase.isEmpty else { return [] }

        var components = URLComponents(string: "\(cleanBase)/search")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "filter", value: "music_songs")
        ]
        guard let url = components?.url else { return [] }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["items"] as? [[String: Any]] else {
            return []
        }

        return items.compactMap { item in
            guard let title = item["title"] as? String else { return nil }
            let rawID = (item["url"] as? String) ?? UUID().uuidString
            let artist = (item["uploaderName"] as? String) ?? (item["artist"] as? String) ?? "Desconocido"
            let duration = (item["duration"] as? Double) ?? 0
            let thumbString = item["thumbnail"] as? String
            let streamString = item["streamUrl"] as? String
            return Track(
                id: "custom_\(rawID)",
                title: title,
                artist: artist,
                album: nil,
                duration: duration,
                artworkURL: thumbString.flatMap { URL(string: $0) },
                streamURL: streamString.flatMap { URL(string: $0) },
                localFileName: nil,
                source: .customServer,
                genre: nil
            )
        }
    }

    private func mapTrack(_ item: AudiusTrack, host: String) -> Track {
        let artString = item.artwork?.large ?? item.artwork?.medium ?? item.artwork?.small
        let streamString = "\(host)/v1/tracks/\(item.id)/stream?app_name=\(appName)"
        return Track(
            id: "audius_\(item.id)",
            title: item.title,
            artist: item.user.name,
            album: nil,
            duration: item.duration ?? 0,
            artworkURL: artString.flatMap { URL(string: $0) },
            streamURL: URL(string: streamString),
            localFileName: nil,
            source: .audius,
            genre: item.genre
        )
    }
}

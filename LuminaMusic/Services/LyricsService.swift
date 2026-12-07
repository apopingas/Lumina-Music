import Foundation

actor LyricsService {
    static let shared = LyricsService()

    private var cache: [String: LyricsResult] = [:]

    private struct LRCLibRecord: Decodable {
        let trackName: String?
        let artistName: String?
        let plainLyrics: String?
        let syncedLyrics: String?
    }

    func fetchLyrics(for track: Track) async -> LyricsResult? {
        if let cached = cache[track.id] {
            return cached
        }

        let cleanTitle = sanitizeTitle(track.title)
        let cleanArtist = track.artist.trimmingCharacters(in: .whitespacesAndNewlines)

        if let exact = await queryExact(title: cleanTitle, artist: cleanArtist, duration: track.duration) {
            cache[track.id] = exact
            return exact
        }

        if let searched = await querySearch(title: cleanTitle, artist: cleanArtist) {
            cache[track.id] = searched
            return searched
        }

        return nil
    }

    private func queryExact(title: String, artist: String, duration: TimeInterval) async -> LyricsResult? {
        var components = URLComponents(string: "https://lrclib.net/api/get")
        var items = [
            URLQueryItem(name: "track_name", value: title),
            URLQueryItem(name: "artist_name", value: artist)
        ]
        if duration > 0 {
            items.append(URLQueryItem(name: "duration", value: "\(Int(duration))"))
        }
        components?.queryItems = items

        guard let url = components?.url else { return nil }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let record = try JSONDecoder().decode(LRCLibRecord.self, from: data)
            return buildResult(from: record, fallbackTitle: title, fallbackArtist: artist)
        } catch {
            return nil
        }
    }

    private func querySearch(title: String, artist: String) async -> LyricsResult? {
        var components = URLComponents(string: "https://lrclib.net/api/search")
        components?.queryItems = [
            URLQueryItem(name: "q", value: "\(title) \(artist)")
        ]

        guard let url = components?.url else { return nil }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let records = try JSONDecoder().decode([LRCLibRecord].self, from: data)
            if let synced = records.first(where: { ($0.syncedLyrics ?? "").isEmpty == false }) {
                return buildResult(from: synced, fallbackTitle: title, fallbackArtist: artist)
            }
            if let plain = records.first(where: { ($0.plainLyrics ?? "").isEmpty == false }) {
                return buildResult(from: plain, fallbackTitle: title, fallbackArtist: artist)
            }
            return nil
        } catch {
            return nil
        }
    }

    private func buildResult(from record: LRCLibRecord, fallbackTitle: String, fallbackArtist: String) -> LyricsResult? {
        let synced = parseLRC(record.syncedLyrics ?? "")
        let plain = record.plainLyrics?.trimmingCharacters(in: .whitespacesAndNewlines)

        if synced.isEmpty && (plain?.isEmpty ?? true) {
            return nil
        }

        return LyricsResult(
            trackName: record.trackName ?? fallbackTitle,
            artistName: record.artistName ?? fallbackArtist,
            syncedLines: synced,
            plainLyrics: plain,
            isSynced: !synced.isEmpty
        )
    }

    private func parseLRC(_ lrc: String) -> [LyricLine] {
        guard !lrc.isEmpty else { return [] }
        let pattern = #"\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]\s*(.*)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }

        var lines: [LyricLine] = []
        for rawLine in lrc.components(separatedBy: .newlines) {
            let nsRange = NSRange(rawLine.startIndex..., in: rawLine)
            guard let match = regex.firstMatch(in: rawLine, range: nsRange) else { continue }

            guard let minRange = Range(match.range(at: 1), in: rawLine),
                  let secRange = Range(match.range(at: 2), in: rawLine),
                  let textRange = Range(match.range(at: 4), in: rawLine) else { continue }

            let minutes = Double(rawLine[minRange]) ?? 0
            let seconds = Double(rawLine[secRange]) ?? 0
            var fraction: Double = 0
            if let fracRange = Range(match.range(at: 3), in: rawLine) {
                let fracStr = String(rawLine[fracRange])
                let divisor = pow(10.0, Double(fracStr.count))
                fraction = (Double(fracStr) ?? 0) / divisor
            }

            let text = String(rawLine[textRange]).trimmingCharacters(in: .whitespaces)
            let timestamp = minutes * 60 + seconds + fraction
            if !text.isEmpty {
                lines.append(LyricLine(time: timestamp, text: text))
            }
        }
        return lines.sorted { $0.time < $1.time }
    }

    private func sanitizeTitle(_ title: String) -> String {
        let patterns = [
            #"\(feat\.[^)]*\)"#,
            #"\[feat\.[^\]]*\]"#,
            #"\(Official[^)]*\)"#,
            #"\[Official[^\]]*\]"#,
            #"\(Lyric[^)]*\)"#,
            #"\(Audio\)"#
        ]
        var cleaned = title
        for pattern in patterns {
            cleaned = cleaned.replacingOccurrences(of: pattern, with: "", options: [.regularExpression, .caseInsensitive])
        }
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

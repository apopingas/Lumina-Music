import AVFoundation
import Foundation

enum LocalLibraryService {
    static var importedAudioDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("ImportedAudio", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static var importedArtworkDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("ImportedArtwork", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func importAudioFile(from sourceURL: URL) async throws -> Track {
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let uniqueName = "\(UUID().uuidString)_\(sourceURL.lastPathComponent)"
        let destinationURL = importedAudioDirectory.appendingPathComponent(uniqueName)
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)

        let asset = AVURLAsset(url: destinationURL)
        let durationTime = try? await asset.load(.duration)
        let durationSeconds = durationTime?.seconds ?? 0
        let metadata = (try? await asset.load(.commonMetadata)) ?? []

        var title = sourceURL.deletingPathExtension().lastPathComponent
        var artist = "Archivo Local"
        var album: String? = nil
        var artworkURL: URL? = nil

        for item in metadata {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle:
                if let value = try? await item.load(.stringValue), !value.isEmpty {
                    title = value
                }
            case .commonKeyArtist:
                if let value = try? await item.load(.stringValue), !value.isEmpty {
                    artist = value
                }
            case .commonKeyAlbumName:
                if let value = try? await item.load(.stringValue), !value.isEmpty {
                    album = value
                }
            case .commonKeyArtwork:
                if let data = try? await item.load(.dataValue) {
                    let artFile = importedArtworkDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
                    try? data.write(to: artFile)
                    artworkURL = artFile
                }
            default:
                break
            }
        }

        return Track(
            id: "local_\(uniqueName)",
            title: title,
            artist: artist,
            album: album,
            duration: durationSeconds.isFinite ? durationSeconds : 0,
            artworkURL: artworkURL,
            streamURL: nil,
            localFileName: uniqueName,
            source: .local,
            genre: nil
        )
    }
}

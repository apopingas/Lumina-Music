import Foundation

@MainActor
final class AppSettings: ObservableObject {
    @Published var customServerURL: String {
        didSet { UserDefaults.standard.set(customServerURL, forKey: "customServerURL") }
    }

    @Published var preferredAudioQuality: AudioQuality {
        didSet { UserDefaults.standard.set(preferredAudioQuality.rawValue, forKey: "preferredAudioQuality") }
    }

    @Published var enableSyncedLyrics: Bool {
        didSet { UserDefaults.standard.set(enableSyncedLyrics, forKey: "enableSyncedLyrics") }
    }

    @Published var dynamicAmbientBackground: Bool {
        didSet { UserDefaults.standard.set(dynamicAmbientBackground, forKey: "dynamicAmbientBackground") }
    }

    enum AudioQuality: String, CaseIterable, Identifiable {
        case high = "Alta (320 kbps)"
        case balanced = "Balanceada"

        var id: String { rawValue }
    }

    init() {
        self.customServerURL = UserDefaults.standard.string(forKey: "customServerURL") ?? ""
        let qualityRaw = UserDefaults.standard.string(forKey: "preferredAudioQuality") ?? AudioQuality.high.rawValue
        self.preferredAudioQuality = AudioQuality(rawValue: qualityRaw) ?? .high
        self.enableSyncedLyrics = UserDefaults.standard.object(forKey: "enableSyncedLyrics") as? Bool ?? true
        self.dynamicAmbientBackground = UserDefaults.standard.object(forKey: "dynamicAmbientBackground") as? Bool ?? true
    }
}

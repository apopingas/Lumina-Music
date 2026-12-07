import SwiftUI

@main
struct LuminaMusicApp: App {
    @StateObject private var player = AudioPlayerService()
    @StateObject private var library = LibraryStore()
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .environmentObject(library)
                .environmentObject(settings)
                .preferredColorScheme(.dark)
                .onAppear {
                    player.onTrackStarted = { track in
                        library.recordPlay(track)
                    }
                }
        }
    }
}

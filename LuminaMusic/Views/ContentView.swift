import SwiftUI

enum AppTab: String, CaseIterable {
    case home = "Inicio"
    case search = "Buscar"
    case library = "Biblioteca"
    case settings = "Ajustes"

    var icon: String {
        switch self {
        case .home: return "sparkles"
        case .search: return "magnifyingglass"
        case .library: return "music.note.list"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var player: AudioPlayerService
    @EnvironmentObject var settings: AppSettings

    @State private var selectedTab: AppTab = .home
    @State private var showNowPlaying = false

    var body: some View {
        ZStack(alignment: .bottom) {
            AmbientBackdrop(
                artworkURL: settings.dynamicAmbientBackground ? player.currentTrack?.artworkURL : nil
            )

            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .search:
                    SearchView()
                case .library:
                    LibraryView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 10) {
                if let track = player.currentTrack {
                    miniPlayer(track: track)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                liquidTabBar
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .animation(.spring(response: 0.35, dampingFraction: 0.82), value: player.currentTrack?.id)
        }
        .fullScreenCover(isPresented: $showNowPlaying) {
            NowPlayingView()
        }
    }

    private func miniPlayer(track: Track) -> some View {
        Button {
            showNowPlaying = true
        } label: {
            HStack(spacing: 12) {
                ArtworkImage(url: track.artworkURL, cornerRadius: 12)
                    .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(track.artist)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.68))
                        .lineLimit(1)
                }

                Spacer()

                if player.isBuffering {
                    ProgressView()
                        .tint(.white)
                        .padding(.horizontal, 8)
                } else {
                    Button {
                        player.togglePlayPause()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.12), in: Circle())
                    }
                    .buttonStyle(LiquidGlassButtonStyle())
                }

                Button {
                    player.nextTrack()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(LiquidGlassButtonStyle())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .liquidGlassCapsule(tintOpacity: 0.14)
        }
        .buttonStyle(LiquidGlassButtonStyle())
    }

    private var liquidTabBar: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    }
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.55))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if isSelected {
                            Capsule(style: .continuous)
                                .fill(Color.white.opacity(0.16))
                                .overlay {
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.75)
                                }
                        }
                    }
                }
                .buttonStyle(LiquidGlassButtonStyle())
            }
        }
        .padding(6)
        .liquidGlassCapsule(tintOpacity: 0.12)
    }
}

import SwiftUI

struct LyricsView: View {
    let track: Track

    @EnvironmentObject var player: AudioPlayerService
    @State private var lyricsResult: LyricsResult? = nil
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.white)
                    Text("Buscando letras sincronizadas...")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.65))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let result = lyricsResult {
                if result.isSynced {
                    syncedLyricsScroll(lines: result.syncedLines)
                } else if let plain = result.plainLyrics {
                    ScrollView(showsIndicators: false) {
                        Text(plain)
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))
                            .lineSpacing(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(22)
                    }
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "text.quote")
                        .font(.system(size: 36))
                        .foregroundStyle(.white.opacity(0.4))
                    Text("Letra no disponible para esta pista")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxHeight: 360)
        .liquidGlassCard(cornerRadius: 28, tintOpacity: 0.08)
        .task(id: track.id) {
            isLoading = true
            lyricsResult = await LyricsService.shared.fetchLyrics(for: track)
            isLoading = false
        }
    }

    private func syncedLyricsScroll(lines: [LyricLine]) -> some View {
        let activeIndex = activeLineIndex(in: lines, currentTime: player.currentTime)

        return ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                        let isActive = index == activeIndex
                        Button {
                            player.seek(to: line.time)
                        } label: {
                            Text(line.text)
                                .font(.system(size: isActive ? 23 : 19, weight: isActive ? .bold : .semibold, design: .rounded))
                                .foregroundStyle(isActive ? Color.white : Color.white.opacity(0.36))
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .scaleEffect(isActive ? 1.02 : 1.0, anchor: .leading)
                                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: activeIndex)
                        }
                        .buttonStyle(.plain)
                        .id(line.id)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 36)
            }
            .onChange(of: activeIndex) { _, newIndex in
                guard let newIndex, lines.indices.contains(newIndex) else { return }
                withAnimation(.easeInOut(duration: 0.35)) {
                    proxy.scrollTo(lines[newIndex].id, anchor: .center)
                }
            }
        }
    }

    private func activeLineIndex(in lines: [LyricLine], currentTime: TimeInterval) -> Int? {
        var matched: Int? = nil
        for (index, line) in lines.enumerated() {
            if line.time <= currentTime + 0.25 {
                matched = index
            } else {
                break
            }
        }
        return matched
    }
}

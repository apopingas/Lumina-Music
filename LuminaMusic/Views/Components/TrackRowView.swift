import SwiftUI

struct TrackRowView: View {
    let track: Track
    let isCurrent: Bool
    let isPlaying: Bool
    var onTap: () -> Void
    var onFavoriteToggle: (() -> Void)? = nil
    var isFavorite: Bool = false
    var onQueueNext: (() -> Void)? = nil

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    ArtworkImage(url: track.artworkURL, cornerRadius: 12)
                        .frame(width: 54, height: 54)

                    if isCurrent {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.black.opacity(0.45))
                            .frame(width: 54, height: 54)
                        Image(systemName: isPlaying ? "waveform" : "pause.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .symbolEffect(.variableColor.iterative, isActive: isPlaying)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isCurrent ? Color.cyan : Color.white)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        Text(track.artist)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.68))
                            .lineLimit(1)

                        if track.source == .local {
                            Text("LOCAL")
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.white.opacity(0.14), in: Capsule())
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                }

                Spacer()

                Text(track.formattedDuration)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.48))

                Menu {
                    if let onQueueNext {
                        Button {
                            onQueueNext()
                        } label: {
                            Label("Reproducir a continuación", systemImage: "text.insert")
                        }
                    }
                    if let onFavoriteToggle {
                        Button {
                            onFavoriteToggle()
                        } label: {
                            Label(
                                isFavorite ? "Quitar de favoritos" : "Agregar a favoritos",
                                systemImage: isFavorite ? "heart.slash" : "heart"
                            )
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 30, height: 30)
                        .contentShape(Rectangle())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background {
                if isCurrent {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.09))
                }
            }
        }
        .buttonStyle(LiquidGlassButtonStyle())
    }
}

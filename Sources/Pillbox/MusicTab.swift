import AppKit
import Foundation
import SwiftUI

struct MusicTab: View {
    @ObservedObject var music = MusicService.shared
    @ObservedObject var mixer = AppVolumeService.shared
    /// The average colour of the cover, which tints the card behind the track. Nil until there is a cover.
    @State private var coverTint: Color?

    var body: some View {
        if mixer.showing {
            AppVolumeView()
        } else if !music.hasTrack {
            EmptyState(symbol: "music.note.list", title: "Nothing playing", message: "Start Spotify or Apple Music",
                       actionTitle: AppVolumeService.supported ? "App volume" : nil, action: AppVolumeService.supported ? { mixer.showing = true } : nil)
        } else {
            HStack(spacing: Design.Space.m) {
                Group {
                    if let a = music.artwork { Image(nsImage: a).resizable() }
                    else { Rectangle().fill(card).overlay(Image(systemName: "music.note")) }
                }
                .frame(width: Design.Size.column, height: Design.Size.column).clipShape(RoundedRectangle(cornerRadius: Design.artworkRadius, style: .continuous))
                .shadow(color: Scrim.dim, radius: 10, y: 4)
                .onTapGesture { music.openPlayer() }

                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    Text(music.title).font(Design.text(.titleLarge, weight: .bold)).lineLimit(1)
                    HStack(spacing: Design.Space.s) {
                        Text(music.artist).font(Design.body).foregroundStyle(.secondary).lineLimit(1)
                        if let source = music.source { SourcePill(name: source.name, bundleID: source.bundleID) }
                    }
                    if let lyric = music.currentLine {
                        LiveLyricLine(line: lyric).font(Design.bodyMedium).lineLimit(2)
                            .id(lyric.id).transition(.opacity).animation(Motion.standard, value: lyric.id)
                    }
                    Spacer(minLength: 0)
                    ProgressBar(value: music.position, total: music.duration) { music.seek(to: $0) }
                    HStack(spacing: Design.Space.xs) {
                        Image(systemName: music.volume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill").font(Design.micro).foregroundStyle(.secondary)
                        Slider(value: Binding(get: { Double(music.volume) }, set: { music.setVolume(Int($0.rounded())) }), in: 0...100)
                            .controlSize(.mini).accessibilityLabel(Text("Volume"))
                    }
                    HStack {
                        Text(TimerService.format(music.position)); Spacer(); Text(TimerService.format(music.duration))
                    }.font(Design.text(.micro, design: .monospaced)).foregroundStyle(.secondary)
                    HStack(spacing: Design.Space.xxl) {
                        Spacer()
                        Button { music.previous() } label: { Image(systemName: "backward.fill") }.accessibilityLabel("Previous track")
                        Button { music.playPause() } label: {
                            Image(systemName: music.isPlaying ? "pause.fill" : "play.fill").font(Design.icon(.medium, weight: .bold)).foregroundStyle(.black)
                                .frame(width: Design.Size.s40, height: Design.Size.s40).background(.white, in: Circle())
                        }.accessibilityLabel(LocalizedStringKey(music.isPlaying ? "Pause" : "Play"))
                        Button { music.next() } label: { Image(systemName: "forward.fill") }.accessibilityLabel("Next track")
                        Spacer()
                        Button { music.toggleShuffle() } label: { Image(systemName: "shuffle").foregroundStyle(music.shuffling ? Color.accentColor : Ink.mid) }.accessibilityLabel("Shuffle").accessibilityAddTraits(music.shuffling ? .isSelected : [])
                        Button { music.toggleRepeat() } label: { Image(systemName: "repeat").foregroundStyle(music.repeating ? Color.accentColor : Ink.mid) }.accessibilityLabel("Repeat").accessibilityAddTraits(music.repeating ? .isSelected : [])
                        if music.player == .music { Button { music.favorite() } label: { Image(systemName: music.favorited ? "heart.fill" : "heart").foregroundStyle(music.favorited ? Tab.music.tint : Ink.mid) }.accessibilityLabel("Favorite").accessibilityAddTraits(music.favorited ? .isSelected : []) }
                        if AppVolumeService.supported { Button { mixer.showing = true } label: { Image(systemName: "slider.horizontal.3").foregroundStyle(Ink.mid) }.accessibilityLabel("App volume").hoverTip(localized("App volume")) }
                    }.buttonStyle(.plain).font(Design.icon(.medium))
                }
            }
            .padding(Design.Space.s)
            .background((coverTint ?? .clear).opacity(Level.wash), in: RoundedRectangle(cornerRadius: Design.radius, style: .continuous))
            .animation(Motion.standard, value: music.title)
            .onAppear { coverTint = music.artwork.flatMap(ArtworkColor.average) }
            .onChange(of: music.title) { _, _ in coverTint = music.artwork.flatMap(ArtworkColor.average) }
        }
    }
}

/// The app a sound comes from, as a small pill: its icon and its name.
struct SourcePill: View {
    let name: String
    let bundleID: String

    var body: some View {
        HStack(spacing: Design.Space.xs) {
            if let icon = BlockedAppsStore.icon(bundleID) { Image(nsImage: icon).resizable().frame(width: Design.Size.s12, height: Design.Size.s12) }
            Text(verbatim: name).font(Design.captionMedium).lineLimit(1)
        }
        .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.hairline)
        .background(Fill.base, in: Capsule())
        .accessibilityElement(children: .ignore).accessibilityLabel(Text("Playing from")).accessibilityValue(Text(verbatim: name))
    }
}

/// Per-app volume: every app playing sound, with a mute button and a volume bar.
struct AppVolumeView: View {
    @ObservedObject var mixer = AppVolumeService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            HStack {
                Label("App volume", systemImage: "slider.horizontal.3").font(Design.bodyStrong)
                Spacer()
                Button { mixer.showing = false } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Ink.low) }
                    .buttonStyle(.plain).accessibilityLabel("Close").hoverTip(localized("Close"))
            }
            if mixer.apps.isEmpty {
                Text("No app is playing sound").font(Design.label).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let rows = VStack(spacing: Design.Space.xs) { ForEach(mixer.apps) { AppVolumeRow(app: $0) } }
                if mixer.apps.count > 4 { ScrollView { rows }.scrollIndicators(.never) } else { rows; Spacer(minLength: 0) }
            }
        }
        .onAppear { mixer.watch(true) }
        .onDisappear { mixer.watch(false) }
    }
}

struct AppVolumeRow: View {
    let app: AppAudio
    @ObservedObject var mixer = AppVolumeService.shared
    @State private var editing = false

    var body: some View {
        let muted = mixer.isMuted(app.id), g = mixer.gain(app.id)
        let shaped = mixer.equalizer(app.id).contains { $0 != 0 }
        VStack(spacing: Design.Space.xs) {
            HStack(spacing: Design.Space.s) {
                Group {
                    if let i = app.icon { Image(nsImage: i).resizable() } else { Image(systemName: "app.fill").resizable() }
                }.frame(width: Design.Size.s20, height: Design.Size.s20)
                Text(verbatim: app.name).font(Design.labelMedium).lineLimit(1).frame(width: Design.Size.s120, alignment: .leading)
                Button { mixer.toggleMute(app.id) } label: {
                    Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill").foregroundStyle(muted ? Status.alert : Ink.mid)
                        .frame(width: Design.Size.s20)
                }.buttonStyle(.plain).accessibilityLabel(LocalizedStringKey(muted ? "Unmute" : "Mute")).hoverTip(localized(muted ? "Unmute" : "Mute"))
                VolumeBar(value: Double(muted ? 0 : g) / Double(AppVolumeMath.maxGain)) { mixer.setGain(Float($0) * AppVolumeMath.maxGain, for: app.id) }
                    .opacity(muted ? Level.disabled : 1).accessibilityLabel(Text(verbatim: app.name))
                Text(verbatim: "\(Int((muted ? 0 : g) * 100)) %").font(Design.text(.caption, design: .monospaced)).foregroundStyle(.secondary)
                    .frame(width: Design.Size.s40, alignment: .trailing)
                Button { editing.toggle() } label: {
                    Image(systemName: "slider.horizontal.3").foregroundStyle(shaped || editing ? Color.accentColor : Ink.mid)
                }.buttonStyle(.plain).accessibilityLabel(LocalizedStringKey("Equalizer")).hoverTip(localized("Equalizer"))
            }
            .frame(height: Design.Size.s28)
            if editing {
                ForEach(0..<3, id: \.self) { i in
                    HStack(spacing: Design.Space.s) {
                        Text(LocalizedStringKey(["Bass", "Mid", "Treble"][i])).font(Design.captionMedium).frame(width: Design.Size.s120, alignment: .leading)
                        Slider(value: band(i), in: -12...12).controlSize(.small)
                        Text(verbatim: String(format: "%+.0f dB", mixer.equalizer(app.id)[i])).font(Design.text(.caption, design: .monospaced)).foregroundStyle(.secondary)
                            .frame(width: Design.Size.s48, alignment: .trailing)
                    }
                }
            }
        }
        .padding(.horizontal, Design.Space.s).padding(.vertical, editing ? 6 : 0)
        .background(card, in: RoundedRectangle(cornerRadius: Design.rowRadius))
    }

    /// One band of this app's equalizer; each move is stored and applied to its tap.
    private func band(_ i: Int) -> Binding<Double> {
        Binding(get: { mixer.equalizer(app.id)[i] }, set: { v in
            var bands = mixer.equalizer(app.id)
            bands[i] = v
            mixer.setEqualizer(bands, for: app.id)
        })
    }
}

/// A drag bar that reports while dragging (ProgressBar seeks on release).
struct VolumeBar: View {
    let value: Double
    let onChange: (Double) -> Void
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Fill.strong)
                Capsule().fill(Ink.full).frame(width: g.size.width * min(max(value, 0), 1))
            }
            .frame(height: Design.Size.s4).frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { onChange(min(max($0.location.x / g.size.width, 0), 1)) })
        }.frame(height: Design.Size.s20)
        .accessibilityValue(Text(verbatim: "\(Int(value * 100)) %"))
        .accessibilityAdjustableAction { dir in onChange(min(max(value + (dir == .increment ? 0.1 : -0.1), 0), 1)) }
    }
}

/// A bar that seeks on release. Without `onSeek` it only shows the value.
struct ProgressBar: View {
    let value: Double, total: Double
    var tint: Color = .white
    var onSeek: ((Double) -> Void)? = nil
    var body: some View {
        GeometryReader { g in
            let bar = ZStack(alignment: .leading) {
                Capsule().fill(Fill.strong)
                Capsule().fill(tint).frame(width: g.size.width * (total > 0 ? min(value / total, 1) : 0))
            }
            .contentShape(Rectangle())
            if let onSeek {
                bar.gesture(DragGesture(minimumDistance: 0).onEnded { onSeek(total * min(max($0.location.x / g.size.width, 0), 1)) })
                    .accessibilityAdjustableAction { dir in onSeek(min(max(value + (dir == .increment ? 10 : -10), 0), total)) }
            } else {
                bar
            }
        }.frame(height: Design.Size.s4)
        .accessibilityElement(children: .ignore).accessibilityLabel(Text("Position"))
        .accessibilityValue(Text(verbatim: TimerService.format(value) + " / " + TimerService.format(total)))
    }
}

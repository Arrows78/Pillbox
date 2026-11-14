import AppKit
import Foundation
import SwiftUI

struct HomeTab: View {
    @ObservedObject var battery = BatteryService.shared
    @ObservedObject var stats = StatsService.shared
    @ObservedObject var calendar = CalendarService.shared
    @ObservedObject var caffeine = CaffeineService.shared
    @ObservedObject var timer = TimerService.shared
    @ObservedObject var audio = AudioControl.shared
    @ObservedObject var weather = WeatherService.shared
    @ObservedObject var batteryLog = BatteryLog.shared
    @ObservedObject var recorder = ScreenRecorder.shared
    @ObservedObject var dictation = DictationService.shared
    @State private var batteryChart = false
    @AppStorage(HomeLayout.cardsKey) private var cardsRaw = ""
    @AppStorage(HomeLayout.tilesKey) private var tilesRaw = ""
    @AppStorage(HomeLayout.gaugesKey) private var gaugesRaw = ""

    var body: some View {
        HStack(alignment: .top, spacing: Design.Space.m) {
            VStack(alignment: .leading, spacing: Design.Space.xs) {
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    Text(ctx.date, format: .dateTime.hour().minute()).font(Design.display)
                }
                Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide)).font(Design.body).foregroundStyle(.secondary)
                if let temperature = weather.temperature {
                    Label("\(temperature)° \(weather.summary)\(weather.city.isEmpty ? "" : " · " + weather.city)", systemImage: weather.symbol)
                        .font(Design.label).symbolRenderingMode(.multicolor).foregroundStyle(.secondary).lineLimit(1)
                } else if weather.denied {
                    Label("Weather needs Location access", systemImage: "location.slash").font(Design.label).foregroundStyle(Status.caution).lineLimit(1)
                }
                HourlyStrip()
                Spacer(minLength: 4)
                NetworkLine(down: stats.down, up: stats.up, samples: stats.netHistory)
                ForEach(stats.bluetooth, id: \.self) { line in
                    Label { Text(verbatim: line) } icon: { Image(systemName: "airpodspro") }.font(Design.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                if !stats.devices.isEmpty {
                    Label(stats.devices.map { "\($0.name) \($0.percent)%" }.joined(separator: " · "), systemImage: "battery.75percent")
                        .font(Design.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }.frame(width: Design.Size.column, alignment: .leading)

            VStack(spacing: Design.Space.s) {
                ForEach(Array(HomeLayout.parse(cardsRaw, slots: HomeLayout.cardSlots, defaults: HomeLayout.defaultCards).enumerated()), id: \.offset) { _, card in
                    switch card {
                    case .nowPlaying: HomeNowPlaying()
                    case .upNext: HomeUpNext()
                    case .recentIslands: HomeRecentIslands()
                    }
                }
            }.frame(maxWidth: .infinity)

            VStack(spacing: Design.Space.s) {
                HStack(spacing: Design.Space.s) {
                    ForEach(Array(HomeLayout.gauges(gaugesRaw).enumerated()), id: \.offset) { _, item in
                        gaugeView(item)
                    }
                }
                .opacity(batteryChart ? 0 : 1)
                .overlay {   // same footprint as the gauges, so the column never grows
                    if batteryChart {
                        BatteryChartCard(samples: batteryLog.history, level: battery.level, remaining: batteryLog.remaining,
                                         health: batteryLog.health, hasBattery: batteryLog.hasBattery)
                            .contentShape(Rectangle()).onTapGesture { batteryChart = false }
                            .accessibilityAddTraits(.isButton).accessibilityAction { batteryChart = false }
                    }
                }
                let tiles = HomeLayout.parse(tilesRaw, slots: HomeLayout.tileSlots, defaults: HomeLayout.defaultTiles)
                VStack(spacing: Design.Space.s) {
                    ForEach([0, 3], id: \.self) { row in
                        HStack(spacing: Design.Space.s) {
                            ForEach(row..<row + 3, id: \.self) { i in tile(tiles[i]) }
                        }
                    }
                }
            }.frame(width: Design.Size.s280)
        }
        .onAppear { stats.start() }
        .onDisappear { stats.stop() }
    }

    /// One gauge of the row; the battery keeps its tap for the history chart.
    @ViewBuilder private func gaugeView(_ item: HomeLayout.Gauge) -> some View {
        switch item {
        case .cpu: gauge("CPU", stats.cpu, Load.tone(stats.cpu, base: Status.positive), loaded: true)
        case .memory: gauge("RAM", stats.memory, Load.tone(stats.memory, base: Status.info), loaded: true)
        case .disk: gauge("Disk", HomeLayout.diskUsed, Load.tone(HomeLayout.diskUsed, base: Status.cool), detail: HomeLayout.diskFree, loaded: true)
        case .battery:
            gauge("Batt", Double(battery.level) / 100, battery.level < 20 ? Status.alert : Status.notice, icon: battery.pluggedIn ? "bolt.fill" : nil, detail: batteryLog.remaining)
                .contentShape(Rectangle()).onTapGesture { batteryChart = true }.hoverTip(localized("Battery history"))
                .accessibilityAddTraits(.isButton).accessibilityAction { batteryChart = true }
        }
    }

    /// `loaded` is true when a high value is the bad one (CPU, memory, disk), so a screen reader hears when it is high.
    private func gauge(_ name: LocalizedStringKey, _ fraction: Double, _ tint: Color, icon: String? = nil, detail: String? = nil, loaded: Bool = false) -> some View {
        VStack(spacing: Design.Space.xs) {
            ZStack {
                Circle().stroke(tint.opacity(Level.soft), lineWidth: 5)
                Circle().trim(from: 0, to: fraction).stroke(tint, style: StrokeStyle(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90))
                if let icon { Image(systemName: icon).font(Design.caption).foregroundStyle(tint) }
                else { Text("\(Int(fraction * 100))").font(Design.text(.label, weight: .semibold, design: .rounded)) }
            }.frame(width: Design.Size.s48, height: Design.Size.s48)
            (Text(name) + Text(verbatim: detail.map { " · " + $0 } ?? "")).font(Design.caption).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }.frame(maxWidth: .infinity).padding(.vertical, Design.Space.s)
        .background(card, in: RoundedRectangle(cornerRadius: Design.radius, style: .continuous))
        .accessibilityElement(children: .ignore).accessibilityLabel(Text(name)).accessibilityValue(Text(verbatim: "\(Int(fraction * 100))%" + (loaded ? Load.spoken(fraction) : "")))
    }

    /// One quick tile, with its action and whether it is on.
    @ViewBuilder private func tile(_ tile: HomeLayout.Tile) -> some View {
        let title = LocalizedStringKey(tile.title)
        switch tile {
        case .awake:
            quick(tile.symbol, title, active: caffeine.active, tint: Status.notice) { caffeine.toggle() }
                .contextMenu {
                    Button("30 minutes") { caffeine.start(minutes: 30) }
                    Button("1 hour") { caffeine.start(minutes: 60) }
                    Button("2 hours") { caffeine.start(minutes: 120) }
                    Button("Until 6 pm") { caffeine.start(until: 18) }
                    Button("Until turned off") { caffeine.start() }
                    if caffeine.active { Divider(); Button("Turn off") { caffeine.stop() } }
                }
        case .color: quick(tile.symbol, title) { SystemActions.pickColor() }
        case .capture: quick(tile.symbol, title) { SystemActions.captureArea() }
        case .mute: quick(tile.symbol, title, active: audio.micMuted, tint: Status.alert) { audio.toggleMic() }
        case .mirror: quick(tile.symbol, title) { CameraMirror.shared.toggle() }
        case .focus: quick(tile.symbol, title, active: timer.running, tint: Tab.timer.tint) { timer.mode = .focus; timer.toggle() }
        case .record: quick(tile.symbol, title, active: recorder.recording, tint: Status.alert) { recorder.toggle() }
        case .dictate: quick(tile.symbol, title, active: dictation.active, tint: Status.info) { dictation.toggle() }
        case .palette: quick(tile.symbol, title) { PaletteController.shared.show() }
        case .eyes: quick(tile.symbol, title) { EyeBreaks.shared.begin() }
        case .lyrics: quick(tile.symbol, title) { LyricsScreen.shared.show() }
        case .settings: quick(tile.symbol, title) { SettingsWindow.show() }
        }
    }

    /// A quick tile. When it is on, it takes `tint`: one colour per function, so the tiles that are on do not all look alike.
    private func quick(_ symbol: String, _ title: LocalizedStringKey, active: Bool = false, tint: Color = Status.caution, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: Design.Space.hairline) {
                Image(systemName: symbol).font(Design.icon(.medium)).frame(height: Design.Size.s20)
                Text(title).font(Design.caption).lineLimit(1).minimumScaleFactor(0.75).padding(.horizontal, Design.Space.hairline)
            }
            .frame(maxWidth: .infinity, minHeight: Design.Size.s44, maxHeight: .infinity)
            .contentShape(RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
            .background(active ? tint.opacity(Level.mid) : card, in: RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous).strokeBorder(active ? tint.opacity(Level.strong) : Design.hairline, lineWidth: 0.5))
        }.buttonStyle(.plain).accessibilityAddTraits(active ? .isSelected : [])
    }
}

/// Home card: the current track with its controls, or a way to start the music.
struct HomeNowPlaying: View {
    @ObservedObject var music = MusicService.shared

    var body: some View {
        // The text takes the whole width beside the cover; the controls sit under it and the progress runs along the bottom of the card.
        // Side by side, the three buttons left the title about 90 points, and it read "Blue…".
        VStack(spacing: Design.Space.xs) {
            HStack(spacing: Design.Space.s) {
                Group {
                    if let a = music.artwork { Image(nsImage: a).resizable() }
                    else { Rectangle().fill(Fill.base).overlay(Image(systemName: "music.note").foregroundStyle(.secondary)) }
                }
                .frame(width: Design.Size.s56, height: Design.Size.s56).clipShape(RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    VStack(alignment: .leading, spacing: Design.Space.hairline) {
                        Text(verbatim: music.hasTrack ? music.title : localized(music.automationDenied == nil ? "Nothing playing" : "Music is open")).font(Design.titleStrong).lineLimit(1).minimumScaleFactor(music.hasTrack ? 1 : 0.8)
                        Text(verbatim: music.hasTrack ? music.artist : (music.automationDenied.map { localized("Allow Automation for %@ in Settings", $0.rawValue) } ?? localized("Start Spotify or Apple Music"))).font(Design.label).foregroundStyle(.secondary).lineLimit(music.hasTrack ? 1 : 2)
                    }
                    if music.hasTrack {
                        HStack(spacing: Design.Space.s) {
                            Button { music.previous() } label: { Image(systemName: "backward.fill").frame(width: Design.Size.s28, height: Design.Size.s20) }.accessibilityLabel("Previous track")
                            Button { music.playPause() } label: { Image(systemName: music.isPlaying ? "pause.fill" : "play.fill").font(Design.icon(.medium)).frame(width: Design.Size.s28, height: Design.Size.s20) }
                                .accessibilityLabel(LocalizedStringKey(music.isPlaying ? "Pause" : "Play"))
                            Button { music.next() } label: { Image(systemName: "forward.fill").frame(width: Design.Size.s28, height: Design.Size.s20) }.accessibilityLabel("Next track")
                        }.buttonStyle(.plain).font(Design.body)
                    }
                }
                Spacer(minLength: 0)
            }
            if music.hasTrack {
                ProgressBar(value: music.position, total: music.duration) { music.seek(to: $0) }.frame(height: Design.Size.s4)
            }
        }
        .padding(Design.Space.s).frame(maxWidth: .infinity, alignment: .leading)
        .background(card, in: RoundedRectangle(cornerRadius: Design.radius, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { NotchModel.shared.tab = .music }
    }
}

/// Home card: the next three timed events today and tomorrow, with Join for video calls.
struct HomeUpNext: View {
    @ObservedObject var agenda = AgendaModel.shared
    @ObservedObject var calendar = CalendarService.shared

    var body: some View {
        let upcoming = Array(agenda.events.filter { !$0.allDay && $0.end > Date() }.prefix(3))
        VStack(alignment: .leading, spacing: Design.Space.s) {
            SectionHeader("Up next")
            if upcoming.isEmpty {
                Text(agenda.denied ? "Calendar access is off" : "No upcoming events").font(Design.bodyMedium).foregroundStyle(.secondary).lineLimit(1)
            }
            ForEach(upcoming) { e in
                HStack(spacing: Design.Space.s) {
                    RoundedRectangle(cornerRadius: Design.barRadius).fill(e.color).frame(width: Design.Size.s2, height: Design.Size.s28)
                    VStack(alignment: .leading, spacing: Design.Space.hairline) {
                        Text(verbatim: e.title).font(Design.bodyStrong).lineLimit(1)
                        Group {
                            if e.start > Date() { Text(e.start, style: .relative) } else { Text("Now") }
                        }.font(Design.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer(minLength: 4)
                    if let url = e.join {
                        Button { NSWorkspace.shared.open(url) } label: { Label("Join", systemImage: "video.fill") }.buttonStyle(PillButtonStyle(tint: Status.positive))
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Design.Space.s).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(card, in: RoundedRectangle(cornerRadius: Design.radius, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { NotchModel.shared.tab = .calendar }
        .onAppear { agenda.refresh() }
        .onChange(of: calendar.next?.start) { _, _ in agenda.refresh() }
    }
}

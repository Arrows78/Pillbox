import SwiftUI

/// Design tokens ("Design" is short for design system): the surfaces, hairlines, radii, gaps and text colours that every
/// tab uses, so the island reads as a single piece.
enum Design {
    static let card = Color.white.opacity(0.07)
    static let hairline = Color.white.opacity(0.08)
    static let radius: CGFloat = 12
    static let cardHover = Color.white.opacity(0.12)
    static let rowRadius: CGFloat = 8
    // Radius scale: chip < row < tile < card < artwork. A tab picks a role, never a number.
    /// Swatches, small chips inside a row.
    static let chipRadius: CGFloat = 6
    /// Tiles in a grid: apps, shortcuts, quick actions.
    static let tileRadius: CGFloat = 10
    /// Album art and other pictures.
    static let artworkRadius: CGFloat = 14
    /// Event bars and other slivers of a card.
    static let barRadius: CGFloat = 2
    /// Floating panels: the command palette, the floating player, the camera mirror.
    static let panelRadius: CGFloat = 16
    /// Full-width shells that hang from the notch: the HUD, the widgets, the teleprompter, the snap zones.
    static let shellRadius: CGFloat = 22
    /// The island's own bottom corners, the largest radius of the scale.
    static let islandRadius: CGFloat = 28
    static let gap: CGFloat = 8
    static let secondary = Color.white.opacity(0.62)
    static let tertiary = Color.white.opacity(0.5)

    // Type scale: the sizes the island already used, named so a tab asks for a role, not a number.
    /// Fine print: units, timestamps, badges.
    static let caption = Font.system(size: 10)
    /// Secondary lines and controls.
    static let label = Font.system(size: 11)
    /// Running text and list rows.
    static let body = Font.system(size: 12)
    /// Row and card titles.
    static let title = Font.system(size: 13)
    static let captionStrong = Font.system(size: 10, weight: .semibold)
    static let labelStrong = Font.system(size: 11, weight: .semibold)
    static let bodyMedium = Font.system(size: 12, weight: .medium)
    static let titleStrong = Font.system(size: 13, weight: .semibold)
    static let captionMedium = Font.system(size: 10, weight: .medium)
    static let labelMedium = Font.system(size: 11, weight: .medium)
    static let bodyStrong = Font.system(size: 12, weight: .semibold)
    static let titleMedium = Font.system(size: 13, weight: .medium)
    /// Smallest text: the minute marks of a clock, the counters on a badge.
    static let micro = Font.system(size: 8)
    /// Figures of a card: the value of a stat, a gauge's reading.
    static let value = Font.system(size: 16, weight: .semibold, design: .rounded)
    /// The big clock figure of the home tab.
    static let display = Font.system(size: 32, weight: .semibold, design: .rounded)
}

extension Design {
    /// Spacing on a 4 pt grid, with a 2 pt step for hairlines. A value between two steps takes the lower one: the island is dense.
    enum Space {
        static let none: CGFloat = 0
        static let hairline: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let xxxl: CGFloat = 32
        static let huge: CGFloat = 40
        /// The margin of a full-screen view: the lyrics.
        static let margin: CGFloat = 60
        /// Clearance under the traffic lights of a window with no title bar: the top of the Settings sidebar, and of its pane.
        static let titleBar: CGFloat = 38
        static let paneTop: CGFloat = 34
    }
}

/// Text on the island's black: four levels, from the main text down to a hint.
enum Ink {
    /// Full white: the main text, a bar being filled.
    static let full = Color.white
    static let high = Color.white.opacity(0.8)
    static let mid = Color.white.opacity(0.62)
    static let low = Color.white.opacity(0.5)
    static let faint = Color.white.opacity(0.4)
}

/// Fills behind rows, chips and hovered controls: the lightest is a wash, the strongest a selection.
enum Fill {
    static let faint = Color.white.opacity(0.06)
    static let base = Color.white.opacity(0.08)
    static let hover = Color.white.opacity(0.12)
    static let strong = Color.white.opacity(0.2)
}

/// Black over the desktop or behind a panel.
enum Scrim {
    /// The island's own black.
    static let solid = Color.black
    static let backdrop = Color.black.opacity(0.88)
    static let dim = Color.black.opacity(0.6)
    static let soft = Color.black.opacity(0.4)
}

/// Text and fills that follow the system appearance (light or dark), used in the Settings window.
enum Adaptive {
    static let strong = Color.primary.opacity(0.9)
    static let muted = Color.primary.opacity(0.6)
    static let faint = Color.primary.opacity(0.45)
    static let fill = Color.primary.opacity(0.08)
    static let fillFaint = Color.primary.opacity(0.05)
    /// The selected row of a list in the Settings window.
    static let selected = Color.primary.opacity(0.12)
}

extension Design {
    /// Frame sizes: the grid of steps (a multiple of 4, rounded to the nearest, ties up), the four column widths of the island, and the hairline.
    enum Size {
        static let hairline: CGFloat = 0.5
        static let narrow: CGFloat = 150
        static let medium: CGFloat = 170
        static let slider: CGFloat = 180
        static let column: CGFloat = 190
        /// The bar of a live island's progress.
        static let progressBar: CGFloat = 90
        static let s2: CGFloat = 2
        static let s4: CGFloat = 4
        static let s8: CGFloat = 8
        static let s12: CGFloat = 12
        static let s16: CGFloat = 16
        static let s20: CGFloat = 20
        static let s24: CGFloat = 24
        static let s28: CGFloat = 28
        static let s32: CGFloat = 32
        static let s36: CGFloat = 36
        static let s40: CGFloat = 40
        static let s44: CGFloat = 44
        static let s48: CGFloat = 48
        static let s52: CGFloat = 52
        static let s56: CGFloat = 56
        static let s64: CGFloat = 64
        static let s80: CGFloat = 80
        static let s88: CGFloat = 88
        static let s92: CGFloat = 92
        static let s96: CGFloat = 96
        static let s112: CGFloat = 112
        static let s120: CGFloat = 120
        static let s132: CGFloat = 132
        static let s140: CGFloat = 140
        static let s156: CGFloat = 156
        static let s200: CGFloat = 200
        static let s220: CGFloat = 220
        static let s260: CGFloat = 260
        static let s280: CGFloat = 280
        static let s300: CGFloat = 300
        static let s320: CGFloat = 320
        static let s332: CGFloat = 332
        static let s360: CGFloat = 360
        static let s400: CGFloat = 400
        static let s480: CGFloat = 480
        static let s520: CGFloat = 520
        static let s560: CGFloat = 560
        static let s580: CGFloat = 580
        static let s600: CGFloat = 600
        static let s780: CGFloat = 780
        static let s800: CGFloat = 800
        static let s1200: CGFloat = 1200
    }
}

/// Levels that are neither colour nor size: the opacity of an empty day, the base and span of a level meter.
enum Level {
    static let empty = 0.15
    /// A secondary label or a key hint, dimmer than the text beside it.
    static let dimmed = 0.7
    /// A control that is off or unavailable, or a line that is not the current one.
    static let disabled = 0.4
    /// Something still usable but set back: a row while the timer runs.
    static let reduced = 0.6
    /// Tints of a colour, from a faint wash to an almost opaque mark. A tab's colour, a status or the accent takes one of these.
    static let wash = 0.16, soft = 0.22, mid = 0.3, bold = 0.45, strong = 0.6, solid = 0.7, opaque = 0.85
}

/// The colour a picture is on average, to tint what sits around it (the cover of the track that plays).
enum ArtworkColor {
    /// The picture drawn into one sRGB pixel, which averages it (and keeps the colour as the Color is read: in sRGB). Nil for a picture that cannot be drawn.
    static func average(_ image: NSImage) -> Color? {
        guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        let drawn = pixel.withUnsafeMutableBytes { raw -> Bool in
            guard let ctx = CGContext(data: raw.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return true
        }
        guard drawn else { return nil }
        return Color(red: Double(pixel[0]) / 255, green: Double(pixel[1]) / 255, blue: Double(pixel[2]) / 255)
    }
}

/// Semantic colours: a state says what it means, the value comes from here.
enum Status {
    static let alert = Color.red
    static let caution = Color.orange
    static let positive = Color.green
    static let info = Color.blue
    /// A mark that draws the eye without alarming: a set alert, a highlight.
    static let notice = Color.yellow
    /// A neutral, cool accent: a counter, a distance, a desktop.
    static let cool = Color.cyan
}

/// Identity colours: each Settings pane and the teleprompter keep one, written once here.
enum Identity {
    static let blue = Color(red: 0.357, green: 0.549, blue: 1)
    static let grey = Color(red: 0.557, green: 0.557, blue: 0.576)
    static let violet = Color(red: 0.608, green: 0.42, blue: 1)
    static let red = Color(red: 1, green: 0.353, blue: 0.322)
    static let rose = Color(red: 0.941, green: 0.373, blue: 0.459)
    static let amber = Color(red: 1, green: 0.624, blue: 0.04)
    static let purple = Color(red: 0.745, green: 0.353, blue: 0.949)
    static let teal = Color(red: 0.173, green: 0.694, blue: 0.737)
    static let crimson = Color(red: 0.898, green: 0.282, blue: 0.302)
    static let lilac = Color(red: 0.78, green: 0.45, blue: 1)
    static let mint = Color.mint
}

/// Motion of the island: one curve per kind of change, so a hover, a panel and a spring move alike everywhere.
enum Motion {
    /// Hover and selection: a short ease-out.
    static let quick = Animation.easeOut(duration: 0.12)
    /// Panels and rows that slide or fade in: a standard ease-in-out.
    static let standard = Animation.easeInOut(duration: 0.25)
    /// Slow pulses and progress that should not catch the eye.
    static let slow = Animation.easeInOut(duration: 0.8)
    /// Springs for the island's own shape changes.
    static let spring = Animation.spring(response: 0.34, dampingFraction: 0.8)
}

/// Every text size of the island, by role. A view asks for a role and gives the weight and the design it needs.
enum TextRole: CGFloat {
    case micro = 8, caption = 10, label = 11, body = 12, title = 13, subtitle = 14, heading = 16, titleLarge = 20, display = 32, hero = 40, jumbo = 56
}

/// Every symbol size of the island, by role: an SF Symbol in a row, a header, an empty state or a player.
enum IconRole: CGFloat {
    case xs = 8, small = 12, medium = 16, large = 24, xlarge = 32, hero = 40
}

extension Design {
    /// A text font of the scale: the role sets the size, the weight and the design are the view's to choose.
    static func text(_ role: TextRole, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        .system(size: role.rawValue, weight: weight, design: design)
    }

    /// A symbol font of the scale.
    static func icon(_ role: IconRole, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        .system(size: role.rawValue, weight: weight, design: design)
    }
}

/// What a tab shows when it has nothing yet: an icon, one line, an optional hint and the next action.
struct EmptyState: View {
    let symbol: String
    let title: LocalizedStringKey
    var message: LocalizedStringKey?
    var actionTitle: LocalizedStringKey?
    var tint: Color = .white
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 24, weight: .medium)).foregroundStyle(Design.secondary).frame(height: 28)
            Text(title).font(Design.titleMedium).foregroundStyle(.white.opacity(0.8))
            if let message { Text(message).font(Design.label).foregroundStyle(Design.secondary) }
            if let actionTitle, let action {
                Button(actionTitle, action: action).buttonStyle(PillButtonStyle(tint: tint == .white ? nil : tint.opacity(0.85))).padding(.top, 4)
            }
        }
        .multilineTextAlignment(.center).lineLimit(2).fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Small caption above a group of rows ("Today", "Tokens per day"). `Text` form for captions that change with the data.
struct SectionHeader: View {
    private let text: Text
    init(_ title: LocalizedStringKey) { text = Text(title) }
    init(_ text: Text) { self.text = text }

    var body: some View {
        text.font(Design.captionStrong).foregroundStyle(Design.secondary).textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading).accessibilityAddTraits(.isHeader)
    }
}

/// One figure on a card: its name on the left, the value on the right, an optional detail line under the name.
struct StatTile: View {
    let label: LocalizedStringKey
    let value: String
    var detail: LocalizedStringKey?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(Design.label).foregroundStyle(.secondary)
                if let detail { Text(detail).font(Design.caption).foregroundStyle(Design.tertiary) }
            }
            Spacer(minLength: 8)
            Text(verbatim: value).font(Design.value).monospacedDigit()
        }
        .padding(.horizontal, 8).padding(.vertical, 3)
        .background(Design.card, in: RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// A selectable row of a list: a leading icon, a title, and something on the right (a count, a badge). Selection uses the tab's accent.
struct ListRow<Leading: View, Trailing: View>: View {
    let title: String
    var selected = false
    var dimmed = false
    var accent: Color = .accentColor
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 6) {
            leading.frame(width: 14)
            Text(verbatim: title).font(.system(size: 11, weight: selected ? .semibold : .regular)).lineLimit(1).truncationMode(.tail)
            Spacer(minLength: 0)
            trailing
        }
        .foregroundStyle(.white.opacity(dimmed ? 0.45 : 1))
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(selected ? accent.opacity(0.35) : Design.card, in: RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// A change as a pill: an arrow gives the direction, so it reads without the colour, then the value. Green up, red down, neutral when flat.
struct DeltaPill: View {
    /// A fraction: 0.0192 is +1.92 %.
    let change: Double

    private var tone: Color { change > 0 ? Status.positive : change < 0 ? Status.alert : Ink.mid }
    private var arrow: String { change > 0 ? "arrowtriangle.up.fill" : change < 0 ? "arrowtriangle.down.fill" : "minus" }
    private var text: String { String(format: "%@%.2f%%", change > 0 ? "+" : "", change * 100) }

    var body: some View {
        HStack(spacing: Design.Space.hairline) {
            Image(systemName: arrow).font(Design.icon(.xs, weight: .bold))
            Text(verbatim: text).font(Design.text(.caption, weight: .semibold, design: .monospaced))
        }
        .foregroundStyle(tone)
        .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.hairline)
        .background(tone.opacity(Level.wash), in: Capsule())
        .accessibilityElement(children: .ignore).accessibilityLabel(Text(verbatim: text))
    }
}

/// How full something is, as a colour: its own colour until 80 %, orange from 80 %, red from 90 %.
enum Load {
    static let warning = 0.8, critical = 0.9

    static func tone(_ fraction: Double, base: Color) -> Color {
        fraction >= critical ? Status.alert : fraction >= warning ? Status.caution : base
    }

    /// What a screen reader adds to the figure, as the colour is not the only sign. Nothing under the warning threshold.
    static func spoken(_ fraction: Double) -> String {
        fraction >= critical ? ", " + localized("Critical") : fraction >= warning ? ", " + localized("High") : ""
    }
}

/// One figure as a small card: its name above, the value below. Three of them side by side take the height of one StatTile.
struct StatCard: View {
    let label: LocalizedStringKey
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.hairline) {
            Text(label).font(Design.label).foregroundStyle(Design.secondary).lineLimit(1)
            Text(verbatim: value).font(Design.value).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Design.Space.s)
        .background(Design.card, in: RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// The icon of something that has none: a coloured square with the first letter of its name. The colour depends only on the name, so the same
/// name keeps its colour, and it is one of those on which white reaches 3:1, the least for large text.
struct MonogramIcon: View {
    let name: String
    var running = false

    static let palette: [Color] = [Identity.blue, Identity.violet, Identity.rose, Identity.purple, Identity.crimson]

    static func letter(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).first.map { String($0).uppercased() } ?? "?"
    }

    /// The same name always gives the same index (a sum over its characters: unlike hashValue, it does not change between launches).
    static func index(_ name: String) -> Int {
        Int(name.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) &+ UInt64($1.value) } % UInt64(palette.count))
    }

    var body: some View {
        RoundedRectangle(cornerRadius: Design.artworkRadius, style: .continuous).fill(Self.palette[Self.index(name)].gradient)
            .frame(width: Design.Size.s48, height: Design.Size.s48)
            .overlay {
                if running { Image(systemName: "hourglass").font(Design.icon(.large)).foregroundStyle(.white) }
                else { Text(verbatim: Self.letter(name)).font(Design.text(.titleLarge, weight: .bold, design: .rounded)).foregroundStyle(.white) }
            }
            .accessibilityHidden(true)
    }
}

/// Card behind a list row or tile: soft fill, hairline edge, brighter under the pointer.
struct RowCard: ViewModifier {
    var radius: CGFloat = Design.rowRadius
    var selected: Color?
    @State private var hovering = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(selected ?? (hovering ? Design.cardHover : Design.card), in: shape)
            .overlay(shape.strokeBorder(Design.hairline, lineWidth: 0.5))
            .contentShape(shape)
            .onHover { hovering = $0 }
            .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

/// Small round icon button that lights up under the pointer; `label` is already localized (`localized`).
struct IconButton: View {
    let symbol: String
    let label: String
    var tint: Color = .white
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(Design.labelStrong)
                .foregroundStyle(hovering ? tint : tint.opacity(0.6))
                .frame(width: 24, height: 24)
                .background(.white.opacity(hovering ? 0.12 : 0), in: Circle())
        }
        .buttonStyle(.plain).onHover { hovering = $0 }
        .hoverTip(label).accessibilityLabel(Text(verbatim: label))
    }
}

/// Look of a header control: the symbol in a 26pt hit area, brighter with a soft disc under the pointer.
/// `HeaderButton` wraps it in a `Button`; a header `Menu` uses it as its label.
struct HeaderGlyph: View {
    let symbol: String
    var tint: Color = .white
    @State private var hovering = false

    var body: some View {
        Image(systemName: symbol).font(Design.bodyStrong)
            .foregroundStyle(hovering ? tint : tint.opacity(0.5))
            .frame(width: 26, height: 26)
            .background(.white.opacity(hovering ? 0.1 : 0), in: Circle())
            .contentShape(Circle())
            .onHover { hovering = $0 }
            .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

/// Button of the island's header row; `label` is already localized (`localized`), shown as the hover tip and read by VoiceOver.
struct HeaderButton: View {
    let symbol: String
    let label: String
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) { HeaderGlyph(symbol: symbol, tint: tint) }
            .buttonStyle(.plain).hoverTip(label).accessibilityLabel(Text(verbatim: label))
    }
}

/// Capsule filter: icon only, tinted when selected.
struct FilterChip: View {
    let symbol: String
    let label: String
    let selected: Bool
    var tint: Color = .accentColor
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(Design.labelStrong)
                .foregroundStyle(selected ? tint : .white.opacity(hovering ? 0.9 : 0.55))
                .frame(width: 28, height: 22)
                .background(selected ? tint.opacity(0.22) : .white.opacity(hovering ? 0.08 : 0), in: Capsule())
        }
        .buttonStyle(.plain).onHover { hovering = $0 }
        .hoverTip(label).accessibilityLabel(Text(verbatim: label)).accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension Tab {
    /// Accent of the tab: tints its selected icon in the bar and its selection in the tab.
    /// One colour per tab, chosen for what the tab means: red for what alerts or records (Notifications, Calendar),
    /// orange for time (Timer), green for prices and terminals, blue for tasks, purple for AI, pink for music.
    /// A new tab takes a colour that no tab in its family uses.
    var tint: Color {
        switch self {
        case .home: .white
        case .music: .pink
        case .timer: .orange
        case .stocks: .green
        case .ai: .purple
        case .pulls: .teal
        case .reminders: .blue
        case .notifications: .red
        case .notes: .yellow
        case .clipboard: .mint
        case .shelf: .cyan
        case .launcher: .indigo
        case .terminal: .green
        case .prompter: Identity.lilac
        case .calendar: .red
        }
    }
}

/// Group of related tabs; the bar draws a hairline between two neighbours of different families.
enum TabFamily {
    /// Time, plans and quick notes.
    case daily
    /// Listening and watching: music and the teleprompter.
    case media
    /// Tools for building: pull requests, AI usage, a terminal, the launcher.
    case dev
    /// Personal reference: prices, the clipboard, the shelf.
    case personal
}

extension Tab {
    var family: TabFamily {
        switch self {
        case .home, .timer, .calendar, .reminders, .notifications, .notes: .daily
        case .music, .prompter: .media
        case .pulls, .ai, .terminal, .launcher: .dev
        case .stocks, .clipboard, .shelf: .personal
        }
    }
}

/// Widths of the tab bar, shared by the buttons and the layout that decides which tabs fit.
enum TabBarMetrics {
    static let icon: CGFloat = 34, spacing: CGFloat = 4, more: CGFloat = 30
    /// Hairline between two families: a 1pt line with 3pt of air on each side (the HStack spacing comes on top).
    static let separator: CGFloat = 7
    static var labelFont: NSFont { NSFont.systemFont(ofSize: 12, weight: .semibold) }

    /// Icon only, or 12 + 18 (icon) + 5 + label + 12 for the selected tab.
    static func width(_ tab: Tab, selected: Bool) -> CGFloat {
        guard selected else { return icon }
        return 47 + ceil((tab.title as NSString).size(withAttributes: [.font: labelFont]).width)
    }

    /// Whether the bar draws a hairline between two neighbouring tabs.
    static func separated(_ a: Tab, _ b: Tab) -> Bool { a.family != b.family }

    /// Hairlines drawn in a row of tabs.
    static func separators(in tabs: [Tab]) -> Int { zip(tabs, tabs.dropFirst()).filter { separated($0, $1) }.count }

    /// Width of a row of tabs with its hairlines, without the "…" menu.
    static func rowWidth(_ tabs: [Tab], selected: Tab) -> CGFloat {
        let tabsWidth = tabs.reduce(-spacing) { $0 + spacing + width($1, selected: $1 == selected) }
        return tabsWidth + CGFloat(separators(in: tabs)) * (spacing + separator)
    }

    /// The tabs that fit in `available` points, in their usual order, and the rest for the "…" menu.
    /// The selected tab is always shown; the others are kept from the start of the list.
    static func split(_ tabs: [Tab], selected: Tab, available: CGFloat) -> (shown: [Tab], more: [Tab]) {
        if rowWidth(tabs, selected: selected) <= available { return (tabs, []) }
        var keep: Set<Tab> = tabs.contains(selected) ? [selected] : []
        for t in tabs where t != selected {
            let next = tabs.filter { keep.contains($0) || $0 == t }
            guard rowWidth(next, selected: selected) + spacing + more <= available else { break }
            keep.insert(t)
        }
        return (tabs.filter(keep.contains), tabs.filter { !keep.contains($0) })
    }
}

/// The row of tabs: as many as fit, the rest behind a "…" menu, so it never runs past the panel.
struct TabStrip: View {
    @ObservedObject var model = NotchModel.shared
    // Read through Tab.visible; observed here so the bar follows a change in Settings at once.
    @AppStorage(Tab.hiddenKey) private var hidden = ""
    @AppStorage(Tab.orderKey) private var order = ""

    var body: some View {
        GeometryReader { g in
            let split = TabBarMetrics.split(Tab.visible, selected: model.tab, available: g.size.width)
            HStack(spacing: TabBarMetrics.spacing) {
                ForEach(Array(split.shown.enumerated()), id: \.element) { i, tab in
                    if i > 0, TabBarMetrics.separated(split.shown[i - 1], tab) {
                        Rectangle().fill(Design.hairline).frame(width: 1, height: 12)
                            .frame(width: TabBarMetrics.separator).accessibilityHidden(true)
                    }
                    TabBarButton(tab: tab, selected: model.tab == tab) { select(tab) }
                }
                if !split.more.isEmpty {
                    Menu {
                        ForEach(split.more) { tab in
                            Button { select(tab) } label: { Label(tab.title, systemImage: tab.symbol) }
                        }
                    } label: { Image(systemName: "ellipsis").font(Design.titleStrong).foregroundStyle(.white.opacity(0.5)) }
                        .menuStyle(.borderlessButton).menuIndicator(.hidden)
                        .frame(width: TabBarMetrics.more, height: 26)
                        .hoverTip(localized("More tabs")).accessibilityLabel("More tabs")
                }
            }
            .frame(width: g.size.width, height: g.size.height, alignment: .leading)
        }
        .frame(height: 26)
    }

    private func select(_ tab: Tab) { withAnimation(.easeOut(duration: 0.15)) { model.tab = tab } }
}

/// Icon of the tab bar: tinted capsule with the tab's name when selected, soft highlight under the pointer.
struct TabBarButton: View {
    let tab: Tab
    let selected: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: tab.symbol)
                    .font(Design.titleStrong)
                    .frame(width: 18)
                if selected {
                    Text(tab.title).font(Font(TabBarMetrics.labelFont)).lineLimit(1).fixedSize()
                }
            }
            .padding(.horizontal, selected ? 12 : 0)
            .frame(width: TabBarMetrics.width(tab, selected: selected), height: 26)
            .foregroundStyle(selected ? tab.tint : .white.opacity(hovering ? 0.9 : 0.5))
            .background(selected ? tab.tint.opacity(0.22) : .white.opacity(hovering ? 0.08 : 0), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
        .hoverTip(selected ? nil : tab.title)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Filled capsule button: `tint` for the main action, neutral otherwise.
struct PillButtonStyle: ButtonStyle {
    var tint: Color?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Design.labelStrong)
            .padding(.horizontal, 12).padding(.vertical, 5)
            .foregroundStyle(.white)
            .background(tint ?? Color.white.opacity(0.12), in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Segmented control in the island's style: the selection slides from one option to the next.
struct PillSegmented<T: Hashable>: View {
    let options: [T]
    @Binding var selection: T
    var tint: Color = .orange
    let label: (T) -> LocalizedStringKey
    @Namespace private var slide

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selection = option }
                } label: {
                    Text(label(option))
                        .font(Design.labelMedium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .foregroundStyle(selection == option ? .white : .white.opacity(0.6))
                        .background {
                            if selection == option { Capsule().fill(tint).matchedGeometryEffect(id: "selection", in: slide) }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Design.card, in: Capsule())
    }
}

extension View {
    func rowCard(radius: CGFloat = Design.rowRadius, selected: Color? = nil) -> some View { modifier(RowCard(radius: radius, selected: selected)) }

    /// Plain text field on a soft rounded fill, the island's input look.
    func pillField() -> some View {
        self.textFieldStyle(.plain).font(Design.body)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Design.card, in: RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous).strokeBorder(Design.hairline, lineWidth: 0.5))
    }

    /// Fades the trailing edge of a horizontal scroller, so a cut card reads as "more to the right".
    func trailingFade(_ width: CGFloat = 24) -> some View {
        mask(HStack(spacing: 0) { Rectangle(); LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: width) })
    }

    /// Rounded surface with a hairline edge, the island's "card".
    func surface(padding: CGFloat = 10, radius: CGFloat = Design.radius) -> some View {
        self.padding(padding)
            .background(Design.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Design.hairline, lineWidth: 0.5))
    }
}

/// A label under the control after a short hover. The panel never becomes key, so AppKit tooltips (`.help`) do not show.
struct HoverTip: ViewModifier {
    let text: String?
    @State private var shown = false
    @State private var pending: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .onHover { inside in
                pending?.cancel()
                guard inside, text != nil else { shown = false; return }
                pending = Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(450))
                    if !Task.isCancelled { withAnimation(.easeOut(duration: 0.12)) { shown = true } }
                }
            }
            .onDisappear { pending?.cancel(); shown = false }
            .overlay(alignment: .bottom) {
                if shown, let text {
                    Text(verbatim: text).font(Design.labelMedium).foregroundStyle(.white).lineLimit(1).fixedSize()
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color(white: 0.16), in: Capsule())
                        .overlay(Capsule().strokeBorder(Design.hairline, lineWidth: 0.5))
                        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                        .offset(y: 28).allowsHitTesting(false).transition(.opacity)
                }
            }
            .zIndex(shown ? 1 : 0)
    }
}

extension View {
    func hoverTip(_ text: String?) -> some View { modifier(HoverTip(text: text)) }
}

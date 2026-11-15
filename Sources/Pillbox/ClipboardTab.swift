import AppKit
import Foundation
import SwiftUI

/// The clipboard tab's two pages: the history of copies, and the saved snippets.
enum ClipboardPage: Hashable { case history, snippets }

struct ClipboardHistory: View {
    @Binding var mode: ClipboardPage
    @ObservedObject var clip = ClipboardService.shared
    @ObservedObject var model = NotchModel.shared
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Design.gap) {
            HStack(spacing: Design.gap) {
                HStack(spacing: Design.Space.xs) {
                    Image(systemName: "magnifyingglass").font(Design.label).foregroundStyle(Design.secondary)
                    TextField("Search text and screenshots", text: $clip.query).textFieldStyle(.plain).font(Design.body).focused($focused)
                    if !clip.query.isEmpty {
                        Button { clip.query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Design.secondary) }.buttonStyle(.plain).accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, Design.Space.s).frame(height: Design.Size.s28)
                .background(Design.card, in: Capsule()).overlay(Capsule().strokeBorder(Design.hairline, lineWidth: 0.5))
                HStack(spacing: Design.Space.hairline) {
                    ForEach(ClipFilter.allCases) { f in
                        FilterChip(symbol: f.symbol, label: localized(f.label), selected: clip.filter == f, tint: Tab.clipboard.tint) { clip.filter = f }
                    }
                }
                IconButton(symbol: "trash", label: localized("Clear history (pinned items stay)")) { clip.clearUnpinned() }
                ClipboardModePicker(mode: $mode)
            }
            .keepsIslandOpen(while: focused, in: model)
            let items = clip.filtered
            if items.isEmpty {
                if clip.items.isEmpty { EmptyState(symbol: "doc.on.clipboard", title: "Clipboard history is empty", message: "Copy text or an image and it shows up here") }
                else { EmptyState(symbol: "magnifyingglass", title: "No matches", actionTitle: "Show all") { clip.query = ""; clip.filter = .all } }
            } else {
                // Two rows: a card is a few lines, so one tall row showed four entries and left them mostly empty.
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHGrid(rows: [GridItem(.flexible(), spacing: Design.gap), GridItem(.flexible())], spacing: Design.gap) {
                        ForEach(items) { item in ClipCard(item: item) }
                    }.padding(.trailing, Design.Space.xxl)
                }.trailingFade()
            }
        }
    }
}

struct ClipboardTab: View {
    @State private var mode = ClipboardPage.history
    var body: some View {
        if mode == .history { ClipboardHistory(mode: $mode) } else { SnippetsView(mode: $mode) }
    }
}

struct ClipboardModePicker: View {
    @Binding var mode: ClipboardPage
    var body: some View {
        PillSegmented(options: [ClipboardPage.history, .snippets], selection: $mode, tint: Tab.clipboard.tint.opacity(Level.bold)) { $0 == .history ? "History" : "Snippets" }.frame(width: Design.Size.column)
    }
}

struct SnippetsView: View {
    @Binding var mode: ClipboardPage
    @ObservedObject var store = SnippetsStore.shared
    @ObservedObject var model = NotchModel.shared
    @FocusState private var focused: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Design.Space.m) {
            VStack(spacing: Design.gap) {
                ClipboardModePicker(mode: $mode)
                TextField("Name", text: $store.draftName).pillField().focused($focused)
                TextField("Text to paste", text: $store.draftText, axis: .vertical).lineLimit(2, reservesSpace: true).pillField().focused($focused)
                Button("Save snippet") { store.add() }.buttonStyle(PillButtonStyle(tint: Tab.clipboard.tint.opacity(Level.bold)))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(width: Design.Size.s220)
            .keepsIslandOpen(while: focused, in: model)
            if store.snippets.isEmpty {
                EmptyState(symbol: "text.quote", title: "No snippets yet", message: "Save text you paste often, then paste it from the palette")
            } else {
                ScrollView {
                    VStack(spacing: Design.Space.xs) {
                        ForEach(store.snippets) { sn in
                            HStack {
                                VStack(alignment: .leading, spacing: Design.Space.hairline) {
                                    Text(sn.name).font(Design.bodyMedium).lineLimit(1)
                                    Text(sn.text).font(Design.caption).foregroundStyle(Design.secondary).lineLimit(1)
                                }
                                Spacer()
                                IconButton(symbol: "trash", label: localized("Delete")) { store.remove(sn) }
                            }
                            .padding(.leading, Design.Space.s).padding(.trailing, Design.Space.xs).padding(.vertical, Design.Space.xs).rowCard()
                            .onTapGesture { store.paste(sn) }
                            .contextMenu {
                                Button("Paste") { store.paste(sn) }
                                Button("Delete") { store.remove(sn) }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct ClipCard: View {
    let item: ClipItem
    @ObservedObject var clip = ClipboardService.shared
    @State private var hovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            content.frame(width: Design.Size.s156, alignment: .topLeading).frame(maxHeight: .infinity, alignment: .topLeading).clipped()
            HStack(spacing: Design.Space.xs) {
                Image(systemName: item.secret == true ? "lock.fill" : kindSymbol).foregroundStyle(item.secret == true ? Status.caution : Design.secondary)
                    .hoverTip(item.secret == true ? localized("Secret item") : nil)
                if item.pinned { Image(systemName: "pin.fill").foregroundStyle(Status.caution) }
                if let app = sourceApp {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: app.url.path)).resizable().frame(width: Design.Size.s12, height: Design.Size.s12)
                        .hoverTip(app.name).accessibilityLabel(Text(verbatim: app.name))
                }
                if let left = ClipboardSecrets.remaining(item, minutes: Preferences.clipboardSecretMinutes.value, now: Date()) {
                    HStack(spacing: Design.Space.hairline) {
                        Image(systemName: "timer")
                        Text(Date().addingTimeInterval(left), style: .timer).monospacedDigit()
                    }.foregroundStyle(Status.caution).lineLimit(1)
                        .hoverTip(localized("Removed when the timer ends")).accessibilityLabel(Text("Removed when the timer ends"))
                } else {
                    Text(item.date, style: .relative).foregroundStyle(Design.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
                if hovering {
                    if let u = link { cardButton("safari", localized("Open link")) { NSWorkspace.shared.open(u) } }
                    cardButton(item.pinned ? "pin.slash" : "pin", localized(item.pinned ? "Unpin" : "Pin")) { clip.togglePin(item) }
                    cardButton("trash", localized("Delete")) { clip.remove(item) }
                }
            }.font(Design.micro).frame(height: Design.Size.s16)
        }
        .padding(Design.Space.s).rowCard(radius: Design.tileRadius)
        .overlay(RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous).strokeBorder(item.secret == true ? Status.caution.opacity(Level.mid) : .clear, lineWidth: 1))
        .onHover { hovering = $0 }
        .onTapGesture(count: 2) { clip.paste(item) }
        .onTapGesture { clip.copy(item); NotchModel.shared.show(Activity(symbol: "doc.on.doc.fill", title: localized("Copied"), duration: 1.2)) }
        .contextMenu {
            Button("Copy") { clip.copy(item) }
            Button("Paste") { clip.paste(item) }
            if item.text != nil { Button("Paste as plain text") { clip.pastePlainText(item) } }
            if let u = link { Button("Open link") { NSWorkspace.shared.open(u) } }
            if let t = item.text, case .email(let e) = ClipboardService.kind(of: t), let u = URL(string: "mailto:\(e)") {
                Button("Send email") { NSWorkspace.shared.open(u) }
            }
            Divider()
            Button(LocalizedStringKey(item.pinned ? "Unpin" : "Pin")) { clip.togglePin(item) }
            Button("Delete", role: .destructive) { clip.remove(item) }
        }
    }

    private var link: URL? {
        if let t = item.text, case .url(let u) = ClipboardService.kind(of: t) { return u }
        return nil
    }

    /// Name and location of the app the item was copied from, when it is still installed.
    private var sourceApp: (name: String, url: URL)? {
        guard let id = item.source, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return nil }
        return (FileManager.default.displayName(atPath: url.path), url)
    }

    private var kindSymbol: String {
        guard let t = item.text else { return ClipFilter.images.symbol }
        switch ClipboardService.kind(of: t) {
        case .url: return ClipFilter.links.symbol
        case .color: return ClipFilter.colors.symbol
        case .email: return "envelope"
        case .plain: return ClipFilter.text.symbol
        }
    }

    private func cardButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol).frame(width: Design.Size.s16, height: Design.Size.s16) }.buttonStyle(.plain).foregroundStyle(Ink.high)
            .accessibilityLabel(Text(verbatim: label))
    }

    @ViewBuilder private var content: some View {
        if let img = clip.image(for: item) {
            Image(nsImage: img).resizable().scaledToFill().frame(width: Design.Size.s156).frame(maxHeight: .infinity).clipShape(RoundedRectangle(cornerRadius: Design.chipRadius))
        } else if let t = item.text {
            switch ClipboardService.kind(of: t) {
            case .color(let swatch, let hex):
                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    RoundedRectangle(cornerRadius: Design.chipRadius).fill(Color(nsColor: swatch)).overlay(RoundedRectangle(cornerRadius: Design.chipRadius).strokeBorder(Design.hairline, lineWidth: 0.5))
                        .frame(maxHeight: Design.Size.s96)
                    Text(hex.uppercased()).font(Design.label.weight(.medium).monospaced())
                    let rgb = swatch.usingColorSpace(.sRGB) ?? swatch
                    Text(verbatim: "rgb(\(Int(rgb.redComponent * 255)), \(Int(rgb.greenComponent * 255)), \(Int(rgb.blueComponent * 255)))")
                        .font(Design.caption.monospaced()).foregroundStyle(Design.secondary)
                }
            default:
                VStack(alignment: .leading, spacing: Design.Space.hairline) {
                    if item.secret == true && !hovering {
                        // Hidden until the pointer is over the card; a screen reader says what it is, not the secret.
                        Text(verbatim: ClipboardSecrets.masked(t)).font(Design.label.monospaced()).foregroundStyle(Design.secondary)
                            .accessibilityLabel(Text("Secret item")).accessibilityHint(Text("Point at it to show it"))
                    } else {
                        Text(t.trimmingCharacters(in: .whitespacesAndNewlines)).font(Design.label).lineLimit(t.count > 140 ? 3 : 4)
                    }
                    if t.count > 140 { Text("\(t.count) chars · \(t.split(whereSeparator: \.isWhitespace).count) words").font(Design.micro).foregroundStyle(Design.secondary) }
                }
            }
        }
    }
}

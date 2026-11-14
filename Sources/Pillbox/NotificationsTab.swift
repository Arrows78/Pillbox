import AppKit
import Foundation
import SwiftUI

struct NotificationsTab: View {
    @ObservedObject var mirror = NotificationMirror.shared
    /// The apps whose notifications are folded to their header.
    @State private var folded: Set<String> = []
    @State private var query = ""

    /// A notification matches a search on its title, its text or its app's name. An empty search matches all.
    static func matches(_ query: String, _ n: NotificationItem, app: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        return [n.title, n.body, app].contains { $0.localizedCaseInsensitiveContains(q) }
    }

    /// Bundle identifiers present, most recent first, for the filter chips.
    nonisolated static func apps(in items: [NotificationItem]) -> [String] {
        var seen = Set<String>(); return items.map(\.app).filter { !$0.isEmpty && seen.insert($0).inserted }
    }
    static func name(_ bundleID: String) -> String { BlockedAppsStore.name(bundleID) }

    /// The notifications split by app, most recent app first, each keeping its own order.
    nonisolated static func groups(_ items: [NotificationItem]) -> [(app: String, items: [NotificationItem])] {
        var order: [String] = [], by: [String: [NotificationItem]] = [:]
        for n in items {
            if by[n.app] == nil { order.append(n.app) }
            by[n.app, default: []].append(n)
        }
        return order.map { ($0, by[$0] ?? []) }
    }

    var body: some View {
        Group {
            if let items = mirror.items, items.isEmpty {
                EmptyState(symbol: "bell.slash", title: "No notifications")
            } else if let items = mirror.items {
                let shown = items.filter { !mirror.dismissed.contains($0.id) && Self.matches(query, $0, app: Self.name($0.app)) }
                VStack(spacing: Design.gap) {
                    HStack(spacing: Design.Space.s) {
                        TextField(localized("Search notifications"), text: $query)
                            .textFieldStyle(.roundedBorder).controlSize(.small)
                        if !shown.isEmpty {
                            Button("Hide all") { withAnimation(Motion.standard) { mirror.dismiss(shown.map(\.id)) } }
                                .buttonStyle(PillButtonStyle(tint: Tab.notifications.tint.opacity(Level.bold))).fixedSize()
                                .hoverTip(localized("Hides them here only: Notification Center keeps them"))
                        }
                    }
                    ScrollView {
                        VStack(spacing: Design.Space.xs) {
                            ForEach(Self.groups(shown), id: \.app) { group in
                              let isFolded = folded.contains(group.app)
                              HStack(spacing: Design.Space.xs) {
                                Button { withAnimation(Motion.standard) { if isFolded { folded.remove(group.app) } else { folded.insert(group.app) } } } label: {
                                    HStack(spacing: Design.Space.xs) {
                                        Image(systemName: "chevron.right").font(Design.icon(.xs, weight: .semibold)).rotationEffect(.degrees(isFolded ? 0 : 90))
                                        if let i = BlockedAppsStore.icon(group.app) { Image(nsImage: i).resizable().frame(width: Design.Size.s16, height: Design.Size.s16) }
                                        SectionHeader(Text(verbatim: Self.name(group.app))).lineLimit(1).fixedSize()
                                        Text(verbatim: "\(group.items.count)").font(Design.micro).foregroundStyle(Design.tertiary)
                                    }.foregroundStyle(Design.secondary).contentShape(Rectangle())
                                }.buttonStyle(.plain).accessibilityValue(Text(isFolded ? "Collapsed" : "Expanded"))
                                Spacer(minLength: 0)
                                Button("Hide") { withAnimation(Motion.standard) { mirror.dismiss(group.items.map(\.id)) } }
                                    .buttonStyle(.plain).font(Design.captionMedium).foregroundStyle(Design.secondary)
                              }.padding(.top, Design.Space.xs)
                              if !isFolded { ForEach(group.items) { n in
                                HStack(spacing: Design.Space.s) {
                                    VStack(alignment: .leading, spacing: Design.Space.hairline) {
                                        HStack {
                                            Text(verbatim: n.title.isEmpty ? Self.name(n.app) : n.title).font(Design.bodyStrong).lineLimit(1)
                                            Spacer()
                                            Text(n.date, style: .relative).font(Design.micro).foregroundStyle(.secondary)
                                        }
                                        if !n.body.isEmpty { Text(verbatim: n.body).font(Design.label).foregroundStyle(.secondary).lineLimit(2) }
                                        if n.app == MessageReply.app { SMSReplyField(sender: n.sender) }
                                    }
                                }
                                .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).frame(maxWidth: .infinity, alignment: .leading)
                                .rowCard()
                                .onTapGesture { if n.app != MessageReply.app { open(n.app) } }
                                .contextMenu {
                                    let muted = NotificationMute.isMuted(n.app)
                                    Button(localized(muted ? "Show islands from %@" : "Stop islands from %@", Self.name(n.app))) {
                                        NotificationMute.setMuted(n.app, !muted)
                                    }
                                }
                                .contextMenu {
                                    Button("Open the app") { open(n.app) }
                                    if let code = NotificationFeed.verificationCode(in: n.body) { Button(LocalizedStringKey(localized("Copy code %@", code))) { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(code, forType: .string) } }
                                    Button("Copy text") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString([n.title, n.body].filter { !$0.isEmpty }.joined(separator: "\n"), forType: .string) }
                                }
                              } }
                            }
                        }
                    }
                }
            } else if mirror.queryFailed {
                EmptyState(symbol: "exclamationmark.triangle", title: "Could not read notifications")
            } else {
                EmptyState(symbol: "bell.badge", title: "Reading notifications needs Full Disk Access", actionTitle: "Open Settings", tint: Tab.notifications.tint) { PermissionsCenter.shared.openSettings(.fullDisk) }
            }
        }
        .onAppear { mirror.refresh() }
    }

    private func open(_ bundleID: String) {
        AppLauncher.open(NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID), named: Self.name(bundleID))
    }
}

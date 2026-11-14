import AppKit
import Foundation
import SwiftUI

struct NotificationsTab: View {
    @ObservedObject var mirror = NotificationMirror.shared
    @State private var app: String?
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

    var body: some View {
        Group {
            if let items = mirror.items, items.isEmpty {
                EmptyState(symbol: "bell.slash", title: "No notifications")
            } else if let items = mirror.items {
                let apps = Self.apps(in: items)
                let shown = items.filter { (app == nil || $0.app == app) && Self.matches(query, $0, app: Self.name($0.app)) }
                VStack(spacing: Design.gap) {
                    TextField(localized("Search notifications"), text: $query)
                        .textFieldStyle(.roundedBorder).controlSize(.small)
                    if apps.count > 1 {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Design.Space.xs) {
                                FilterChip(symbol: "tray.full", label: localized("All"), selected: app == nil, tint: Tab.notifications.tint) { app = nil }
                                ForEach(apps, id: \.self) { id in
                                    Button { app = app == id ? nil : id } label: {
                                        HStack(spacing: Design.Space.xs) {
                                            if let i = BlockedAppsStore.icon(id) { Image(nsImage: i).resizable().frame(width: Design.Size.s16, height: Design.Size.s16) }
                                            Text(verbatim: Self.name(id)).font(Design.captionMedium).lineLimit(1)
                                            Text(verbatim: "\(items.filter { $0.app == id }.count)").font(Design.micro).foregroundStyle(Design.secondary)
                                        }
                                        .padding(.horizontal, Design.Space.s).frame(height: Design.Size.s24)
                                        .foregroundStyle(app == id ? Tab.notifications.tint : Ink.high)
                                        .background(app == id ? Tab.notifications.tint.opacity(Level.soft) : Fill.faint, in: Capsule())
                                    }.buttonStyle(.plain).accessibilityAddTraits(app == id ? .isSelected : [])
                                }
                            }
                        }.frame(height: Design.Size.s24)
                    }
                    ScrollView {
                        VStack(spacing: Design.Space.xs) {
                            ForEach(shown) { n in
                                HStack(spacing: Design.Space.s) {
                                    if let i = BlockedAppsStore.icon(n.app) { Image(nsImage: i).resizable().frame(width: Design.Size.s24, height: Design.Size.s24) }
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
        // A filter for an app that no longer has rows would hide every row with no chip left to clear it.
        .onChange(of: Self.apps(in: mirror.items ?? [])) { _, remaining in
            if let selected = app, !remaining.contains(selected) { app = nil }
        }
    }

    private func open(_ bundleID: String) {
        AppLauncher.open(NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID), named: Self.name(bundleID))
    }
}

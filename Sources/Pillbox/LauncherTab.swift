import AppKit
import Foundation
import SwiftUI

/// The launcher's three pages: pinned apps, Apple Shortcuts, and built-in actions.
enum LauncherPage: Hashable {
    case apps, shortcuts, actions

    var title: LocalizedStringKey {
        switch self {
        case .apps: return "Apps"
        case .shortcuts: return "Shortcuts"
        case .actions: return "Actions"
        }
    }
}

/// The search above the launcher: case-insensitive substring of the name, blank shows everything.
enum LauncherFilter {
    static func matches(_ name: String, query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        return q.isEmpty || name.localizedCaseInsensitiveContains(q)
    }

    static func filter<T>(_ items: [T], query: String, name: (T) -> String) -> [T] {
        items.filter { matches(name($0), query: query) }
    }
}

/// Columns and height shared by the app and shortcut tiles, so both pages show the same tile.
private let tileColumns = [GridItem(.adaptive(minimum: 84, maximum: 96), spacing: Design.gap)]
private let tileHeight: CGFloat = Design.Size.s80

struct LauncherTab: View {
    @ObservedObject var model = NotchModel.shared
    @State private var page: LauncherPage
    @State private var query: String
    @FocusState private var focused: Bool

    init(page: LauncherPage = .apps, query: String = "") { _page = State(initialValue: page); _query = State(initialValue: query) }

    var body: some View {
        VStack(spacing: Design.gap) {
            TextField("Search", text: $query).pillField().focused($focused).frame(width: Design.Size.s300)
                .keepsIslandOpen(while: focused, in: model)
            // A search looks through the three pages at once, so the pages step back while there is one.
            let searching = !query.trimmingCharacters(in: .whitespaces).isEmpty
            PillSegmented(options: [LauncherPage.apps, .shortcuts, .actions], selection: $page, tint: Tab.launcher.tint) { $0.title }.frame(width: Design.Size.s300)
                .opacity(searching ? Level.dimmed : 1).disabled(searching)
            if searching {
                LauncherSearchResults(query: query)
            } else {
                switch page {
                case .apps: AppsGrid(query: query)
                case .shortcuts: ShortcutsGrid(query: query)
                case .actions: LauncherActionsGrid(query: query)
                }
            }
        }
    }
}

struct ShortcutsGrid: View {
    @ObservedObject var svc = ShortcutsService.shared
    var query = ""
    var body: some View {
        ScrollView {
            if svc.names.isEmpty { EmptyState(symbol: "bolt", title: "No shortcuts found. Create some in the Shortcuts app.").padding(.top, Design.Space.m) }
            LazyVGrid(columns: tileColumns, spacing: Design.gap) {
                ForEach(LauncherFilter.filter(svc.names, query: query) { $0 }, id: \.self) { ShortcutTile(name: $0, svc: svc) }
            }
        }.onAppear { svc.refresh() }
    }
}

/// The Actions page: the quick actions of Settings › Quick actions, with the search applied.
struct LauncherActionsGrid: View {
    @ObservedObject var store = QuickActionsStore.shared
    var query = ""
    var body: some View {
        ScrollView {
            if store.actions.isEmpty { Text("Add shell commands, links and web mini-apps in Settings › Quick actions").font(Design.label).foregroundStyle(Design.tertiary).frame(maxWidth: .infinity, alignment: .leading) }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: Design.Space.xs)], spacing: Design.Space.xs) {
                ForEach(LauncherFilter.filter(store.actions, query: query) { $0.name }) { ActionChip(action: $0, store: store) }
            }
        }
    }
}

struct AppsGrid: View {
    @ObservedObject var store = LauncherStore.shared
    @State private var dragging: String?
    var query = ""

    private var shown: [String] { LauncherFilter.filter(store.paths, query: query) { Self.name($0) } }

    static func name(_ path: String) -> String { ((path as NSString).lastPathComponent as NSString).deletingPathExtension }

    var body: some View {
        ScrollView {
            if store.paths.isEmpty {
                Text("Pin the apps you open most with +, drag to reorder").font(Design.label).foregroundStyle(Design.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, Design.Space.hairline)
            }
            LazyVGrid(columns: tileColumns, spacing: Design.gap) {
                ForEach(shown, id: \.self) { path in
                    AppTile(path: path, store: store)
                    .onDrag { dragging = path; return NSItemProvider(object: path as NSString) }
                    .onDrop(of: [.text], isTargeted: nil) { _ in
                        if let d = dragging { store.move(d, onto: path) }
                        return true
                    }
                    .contextMenu {
                        Button("Reveal in Finder") { NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)]) }
                        Button("Remove", role: .destructive) { store.remove(path) }
                    }
                }
                Button { store.add() } label: {
                    Image(systemName: "plus").font(Design.icon(.medium, weight: .medium)).foregroundStyle(Design.secondary).frame(maxWidth: .infinity).frame(height: tileHeight)
                }.buttonStyle(.plain).rowCard(radius: Design.tileRadius).hoverTip(localized("Add an app")).accessibilityLabel("Add an app")
            }
        }
    }
}

/// A pinned app: its icon and name. A screen reader hears a button with the app's name, and can launch it.
struct AppTile: View {
    let path: String
    let store: LauncherStore

    var body: some View {
        let name = AppsGrid.name(path)
        VStack(spacing: Design.Space.hairline) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: path)).resizable().frame(width: Design.Size.s48, height: Design.Size.s48)
            Text(verbatim: name).font(Design.caption).lineLimit(1).minimumScaleFactor(0.75).truncationMode(.middle).padding(.horizontal, Design.Space.xs)
        }
        .frame(maxWidth: .infinity).frame(height: tileHeight)
        .rowCard(radius: Design.tileRadius)
        .onTapGesture { store.launch(path) }
        .accessibilityElement(children: .ignore).accessibilityLabel(Text(verbatim: name)).accessibilityAddTraits(.isButton)
        .accessibilityAction { store.launch(path) }
    }
}

/// An Apple Shortcut: a coloured monogram, as the system gives no icon, and its name.
struct ShortcutTile: View {
    let name: String
    @ObservedObject var svc: ShortcutsService

    var body: some View {
        Button { svc.run(name) } label: {
            VStack(spacing: Design.Space.hairline) {
                MonogramIcon(name: name, running: svc.running == name)
                Text(verbatim: name).font(Design.caption).lineLimit(1).minimumScaleFactor(0.75).truncationMode(.middle).padding(.horizontal, Design.Space.xs)
            }
            .frame(maxWidth: .infinity).frame(height: tileHeight)
            .rowCard(radius: Design.tileRadius)
        }.buttonStyle(.plain).accessibilityLabel(Text(verbatim: name))
    }
}

/// A quick action as a row: the kind of action and its name.
struct ActionChip: View {
    let action: QuickAction
    @ObservedObject var store: QuickActionsStore

    var body: some View {
        Button { store.run(action) } label: {
            HStack(spacing: Design.Space.xs) {
                Image(systemName: action.kind == .shell ? "terminal" : action.kind == .web ? "macwindow" : "link").foregroundStyle(Status.caution)
                Text(verbatim: action.name).lineLimit(1)
            }.font(Design.label).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs)
            .rowCard()
        }.buttonStyle(.plain).contextMenu { Button("Remove") { store.remove(action) } }
    }
}

/// What a search finds in the three pages at once, each under its own header.
struct LauncherSearchResults: View {
    let query: String
    @ObservedObject var apps = LauncherStore.shared
    @ObservedObject var svc = ShortcutsService.shared
    @ObservedObject var actions = QuickActionsStore.shared

    var body: some View {
        let foundApps = LauncherFilter.filter(apps.paths, query: query) { AppsGrid.name($0) }
        let foundShortcuts = LauncherFilter.filter(svc.names, query: query) { $0 }
        let foundActions = LauncherFilter.filter(actions.actions, query: query) { $0.name }
        if foundApps.isEmpty && foundShortcuts.isEmpty && foundActions.isEmpty {
            EmptyState(symbol: "magnifyingglass", title: "No match", message: "Nothing in the apps, the shortcuts or the actions")
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: Design.Space.s) {
                    if !foundApps.isEmpty {
                        SectionHeader("Apps")
                        LazyVGrid(columns: tileColumns, spacing: Design.gap) { ForEach(foundApps, id: \.self) { AppTile(path: $0, store: apps) } }
                    }
                    if !foundShortcuts.isEmpty {
                        SectionHeader("Shortcuts")
                        LazyVGrid(columns: tileColumns, spacing: Design.gap) { ForEach(foundShortcuts, id: \.self) { ShortcutTile(name: $0, svc: svc) } }
                    }
                    if !foundActions.isEmpty {
                        SectionHeader("Actions")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: Design.Size.s140), spacing: Design.Space.xs)], spacing: Design.Space.xs) { ForEach(foundActions) { ActionChip(action: $0, store: actions) } }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

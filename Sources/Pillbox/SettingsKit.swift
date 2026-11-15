import SwiftUI

/// The settings window's own look: a sidebar of tinted panes and, in each page, titled cards of explained rows.
/// It follows the theme chosen in General (system, light or dark); the island itself always stays dark.
enum SettingsStyle {
    /// Window background that follows the appearance of the window.
    static let window = NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0.106, green: 0.106, blue: 0.118, alpha: 1) : NSColor(srgbRed: 0.961, green: 0.961, blue: 0.969, alpha: 1)
    }
    static let sidebar = NSColor(name: nil) { appearance in
        NSColor.black.withAlphaComponent(appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? 0.18 : 0.04)
    }
    static let accent = Identity.blue
    static let dim = Adaptive.faint

    /// The window's appearance for the saved theme: nil follows macOS.
    static func appearance(for theme: String?) -> NSAppearance? {
        switch theme {
        case "light": NSAppearance(named: .aqua)
        case "dark": NSAppearance(named: .darkAqua)
        default: nil
        }
    }
}

enum SettingsPane: String, CaseIterable, Identifiable {
    case general, island, tabs, alerts, audio, windows, integrations, shortcuts, permissions, about
    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .general: "General"
        case .island: "Island"
        case .tabs: "Tabs and menu bar"
        case .alerts: "Alerts"
        case .audio: "Audio and sounds"
        case .windows: "Windows and keyboard"
        case .integrations: "Integrations"
        case .shortcuts: "Shortcuts"
        case .permissions: "Permissions"
        case .about: "About"
        }
    }

    var symbol: String {
        switch self {
        case .general: "gearshape.fill"
        case .island: "capsule.fill"
        case .tabs: "menubar.rectangle"
        case .alerts: "bell.badge.fill"
        case .audio: "speaker.wave.2.fill"
        case .windows: "macwindow"
        case .integrations: "puzzlepiece.extension.fill"
        case .shortcuts: "keyboard.fill"
        case .permissions: "lock.shield.fill"
        case .about: "info.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .general: Identity.grey
        case .island: Identity.blue
        case .tabs: Identity.violet
        case .alerts: Identity.red
        case .audio: Identity.rose
        case .windows: Identity.amber
        case .integrations: Identity.purple
        case .shortcuts: Identity.teal
        case .permissions: Identity.crimson
        case .about: Identity.blue
        }
    }

    /// What the search matches: the pane's title, then the card, row and permission titles it shows. The list is
    /// generated from the pane sources (SettingsIndex.swift), so it follows the code.
    var keywords: [String] { (Self.indexed[self] ?? []).map { localized($0) } }

    /// The panes that match a search. An empty search matches every pane.
    static func matching(_ query: String) -> [SettingsPane] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return allCases }
        return allCases.filter { pane in pane.keywords.contains { $0.lowercased().contains(q) } }
    }
}

/// A titled, rounded group of rows. Each row draws the hairline above itself, so rows can come and go.
struct SettingsCard<Content: View>: View {
    var title: LocalizedStringKey?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            if let title {
                Text(title).font(Design.labelStrong).foregroundStyle(SettingsStyle.dim).textCase(.uppercase).padding(.leading, Design.Space.xs)
            }
            VStack(spacing: Design.Space.none) { content }
                .background(Adaptive.fillFaint)
                .clipShape(RoundedRectangle(cornerRadius: Design.tileRadius))
                .overlay(RoundedRectangle(cornerRadius: Design.tileRadius).stroke(Adaptive.fill))
        }
    }
}

/// One setting: a title, an optional explanation and the control on the right.
struct SettingsRow<Control: View>: View {
    var title: LocalizedStringKey
    var subtitle: LocalizedStringKey?
    @ViewBuilder var control: Control

    var body: some View {
        HStack(alignment: .center, spacing: Design.Space.m) {
            VStack(alignment: .leading, spacing: Design.Space.hairline) {
                Text(title).font(Design.title).foregroundStyle(Adaptive.strong)
                if let subtitle {
                    Text(subtitle).font(Design.label).foregroundStyle(SettingsStyle.dim).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            control
        }
        .padding(.horizontal, Design.Space.m).padding(.vertical, Design.Space.s)
        .overlay(alignment: .top) { Rectangle().fill(Adaptive.fill).frame(height: Design.Size.hairline).padding(.leading, Design.Space.m) }
    }
}

struct SettingsToggle: View {
    var title: LocalizedStringKey
    var subtitle: LocalizedStringKey?
    @Binding var isOn: Bool
    /// The permission the feature needs. While it is missing, a warning sits under the switch, so the gap is seen here
    /// rather than discovered later through a silent feature.
    var needs: PermissionKind?

    init(_ title: LocalizedStringKey, _ subtitle: LocalizedStringKey? = nil, isOn: Binding<Bool>, needs: PermissionKind? = nil) {
        self.title = title; self.subtitle = subtitle; self._isOn = isOn; self.needs = needs
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.none) {
            SettingsRow(title: title, subtitle: subtitle) {
                Toggle("", isOn: $isOn).labelsHidden().toggleStyle(.switch).controlSize(.small).tint(SettingsStyle.accent)
            }
            if let needs, PermissionsCenter.shared.state(of: needs) != .granted {
                Label(localized("Needs %@ permission", needs.title), systemImage: "exclamationmark.triangle.fill")
                    .font(Design.label).foregroundStyle(Status.caution)
                    .padding(.horizontal, Design.Space.m).padding(.bottom, Design.Space.s)
            }
        }
    }
}

/// A footnote under a card.
struct SettingsNote: View {
    var text: LocalizedStringKey
    init(_ text: LocalizedStringKey) { self.text = text }
    var body: some View { Text(text).font(Design.label).foregroundStyle(SettingsStyle.dim).fixedSize(horizontal: false, vertical: true) }
}

/// A scrolling page with its tinted icon and title.
struct SettingsPage<Content: View>: View {
    var pane: SettingsPane
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Space.xl) {
                HStack(spacing: Design.Space.s) {
                    Image(systemName: pane.symbol).font(Design.icon(.medium, weight: .semibold)).foregroundStyle(Ink.full)
                        .frame(width: Design.Size.s28, height: Design.Size.s28).background(RoundedRectangle(cornerRadius: Design.rowRadius).fill(pane.tint.gradient))
                    Text(pane.title).font(Design.text(.titleLarge, weight: .bold)).foregroundStyle(.primary)
                }
                content
                if !(SettingsPane.preferenceKeys[pane] ?? []).isEmpty {
                    Button("Reset this pane", role: .destructive) { pane.resetPreferences() }.controlSize(.small)
                        .padding(.top, Design.Space.s)
                }
            }
            .padding(.horizontal, Design.Space.xxl).padding(.top, Design.Space.paneTop).padding(.bottom, Design.Space.xxl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The sidebar: a search field, then one tinted tile and a name per pane that matches it.
struct SettingsSidebar: View {
    @Binding var pane: SettingsPane
    @Binding var query: String

    private var panes: [SettingsPane] { SettingsPane.matching(query) }

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.hairline) {
            TextField(localized("Search settings"), text: $query)
                .textFieldStyle(.roundedBorder).controlSize(.small)
                .padding(.horizontal, Design.Space.xs).padding(.bottom, Design.Space.s)
            ForEach(panes) { p in
                Button { pane = p } label: {
                    HStack(spacing: Design.Space.s) {
                        Image(systemName: p.symbol).font(Design.labelStrong).foregroundStyle(Ink.full)
                            .frame(width: Design.Size.s24, height: Design.Size.s24).background(RoundedRectangle(cornerRadius: Design.chipRadius).fill(p.tint.gradient))
                        Text(p.title).font(Design.title).foregroundStyle(pane == p ? Color.primary : Adaptive.strong)
                        Spacer()
                    }
                    .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs)
                    .background(RoundedRectangle(cornerRadius: Design.rowRadius).fill(pane == p ? Adaptive.selected : Color.clear))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(pane == p ? .isSelected : [])
                if p == .windows { Spacer().frame(height: Design.Size.s8) }
            }
            if panes.isEmpty {
                Text(localized("No matching settings")).font(Design.body).foregroundStyle(SettingsStyle.dim).padding(.horizontal, Design.Space.s)
            }
            Spacer()
            SettingsSidebarFooter()
        }
        .padding(.horizontal, Design.Space.s).padding(.top, Design.Space.titleBar)
        .frame(width: Design.Size.column)
        .background(Color(nsColor: SettingsStyle.sidebar))
        .onChange(of: query) { _, _ in
            if let first = panes.first, !panes.contains(pane) { pane = first }
        }
    }
}

/// The app's icon, name and version at the foot of the sidebar.
struct SettingsSidebarFooter: View {
    private var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "" }

    var body: some View {
        VStack(spacing: Design.Space.none) {
            Divider().overlay(Adaptive.fill).padding(.horizontal, Design.Space.hairline).padding(.bottom, Design.Space.s)
            HStack(spacing: Design.Space.s) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: Design.Size.s32, height: Design.Size.s32)
                VStack(alignment: .leading, spacing: Design.Space.hairline) {
                    Text(verbatim: "Pillbox").font(Design.bodyStrong).foregroundStyle(Adaptive.strong)
                    Text(verbatim: localized("Version %@", version)).font(Design.label).foregroundStyle(SettingsStyle.dim)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Design.Space.xs).padding(.bottom, Design.Space.m)
        }
    }
}

extension SettingsPane {
    /// Puts back to their defaults the preferences this pane edits, after a confirmation. Data elsewhere is kept.
    @MainActor func resetPreferences() {
        let alert = NSAlert()
        alert.messageText = localized("Reset %@?", localized(Self.indexed[self]?.first ?? ""))
        alert.informativeText = localized("Its settings go back to their defaults. Your data is kept.")
        alert.alertStyle = .warning
        alert.addButton(withTitle: localized("Reset"))
        alert.addButton(withTitle: localized("Cancel"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        for key in Self.preferenceKeys[self] ?? [] { UserDefaults.standard.removeObject(forKey: key) }
    }
}

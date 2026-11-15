import SwiftUI
import Foundation
import AppKit

struct Note: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var done = false
    var date = Date()
}

@MainActor
final class NotesStore: ObservableObject {
    static let shared = NotesStore()
    @Published var notes: [Note] = Store.load("notes.json", as: [Note].self) ?? []
    @Published var draft = ""

    func add() {
        let t = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        notes.insert(Note(text: t), at: 0); draft = ""; save()
    }
    func toggle(_ n: Note) { if let i = notes.firstIndex(where: { $0.id == n.id }) { notes[i].done.toggle(); save() } }
    func remove(_ n: Note) { notes.removeAll { $0.id == n.id }; save() }
    func clearDone() { notes.removeAll(where: \.done); save() }
    func save() { Store.save(notes, "notes.json") }
}

struct NotesTab: View {
    @ObservedObject var store = NotesStore.shared
    @ObservedObject var model = NotchModel.shared
    /// Whether the finished notes are shown under the ones to do.
    @State private var showDone = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Design.gap) {
            HStack(spacing: Design.gap) {
                TextField("Jot something down…", text: $store.draft).pillField().focused($focused)
                    .onSubmit { store.add() }
            }
            .keepsIslandOpen(while: focused, in: model)
            if store.notes.isEmpty {
                EmptyState(symbol: "note.text", title: "No notes yet", message: "Quick notes and to-dos stay here until you check them off")
            } else {
                ScrollView {
                    VStack(spacing: Design.Space.xs) {
                        ForEach(NotesGrouping.open(store.notes)) { n in row(n) }
                        let done = NotesGrouping.done(store.notes)
                        if !done.isEmpty {
                            // Finished notes are out of the way until asked for, so they do not pile up between the ones to do.
                            HStack(spacing: Design.Space.xs) {
                                Button { withAnimation(Motion.standard) { showDone.toggle() } } label: {
                                    HStack(spacing: Design.Space.xs) {
                                        Image(systemName: "chevron.right").font(Design.icon(.xs, weight: .semibold)).rotationEffect(.degrees(showDone ? 90 : 0))
                                        SectionHeader("Done").fixedSize()
                                        Text(verbatim: "\(done.count)").font(Design.micro).foregroundStyle(Design.tertiary)
                                    }.foregroundStyle(Design.secondary).contentShape(Rectangle())
                                }.buttonStyle(.plain).accessibilityValue(Text(showDone ? "Expanded" : "Collapsed"))
                                Spacer(minLength: 0)
                                Button("Clear") { withAnimation(Motion.standard) { store.clearDone() } }.buttonStyle(.plain).font(Design.captionMedium).foregroundStyle(Design.secondary)
                            }.padding(.top, Design.Space.xs)
                            if showDone { ForEach(done) { n in row(n) } }
                        }
                    }
                }
            }
        }
    }

    private func row(_ n: Note) -> some View {
        HStack(spacing: Design.Space.s) {
            Button { store.toggle(n) } label: { Image(systemName: n.done ? "checkmark.circle.fill" : "circle").foregroundStyle(n.done ? Tab.notes.tint : Design.secondary) }.buttonStyle(.plain).accessibilityLabel(LocalizedStringKey(n.done ? "Mark as not done" : "Mark as done"))
            VStack(alignment: .leading, spacing: Design.Space.hairline) {
                Text(n.text).strikethrough(n.done).foregroundStyle(n.done ? Design.secondary : Ink.full).lineLimit(2)
                Text(n.date, style: .relative).font(Design.micro).foregroundStyle(Design.tertiary)
            }
            Spacer(minLength: 0)
            IconButton(symbol: "trash", label: localized("Delete")) { store.remove(n) }
        }
        .font(Design.body).padding(.leading, Design.Space.s).padding(.trailing, Design.Space.xs).padding(.vertical, Design.Space.hairline).rowCard()
        .contextMenu {
            Button("Copy") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(n.text, forType: .string) }
            Button(LocalizedStringKey(n.done ? "Mark as not done" : "Mark as done")) { store.toggle(n) }
            Button("Delete", role: .destructive) { store.remove(n) }
        }
    }
}

/// The notes split into those still to do and those done, each in the order of the list.
enum NotesGrouping {
    static func open(_ notes: [Note]) -> [Note] { notes.filter { !$0.done } }
    static func done(_ notes: [Note]) -> [Note] { notes.filter(\.done) }
}

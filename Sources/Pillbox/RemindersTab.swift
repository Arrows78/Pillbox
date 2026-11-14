import AppKit
import Foundation
import SwiftUI

struct RemindersTab: View {
    @ObservedObject var rem = RemindersService.shared
    @ObservedObject var model = NotchModel.shared
    @FocusState private var focused: Bool
    @State private var filter: ReminderFilter = .all
    /// Reminders ticked a moment ago: they fade before the list drops them.
    @State private var completing: Set<String> = []

    var body: some View {
        if !rem.authorized {
            EmptyState(symbol: "checklist", title: "Pillbox needs access to your reminders", actionTitle: "Allow", tint: Tab.reminders.tint) { PermissionsCenter.shared.request(.reminders) }
        } else {
            VStack(spacing: Design.gap) {
                HStack(spacing: Design.Space.xs) {
                    Image(systemName: "plus.circle.fill").foregroundStyle(Tab.reminders.tint)
                    TextField("Add a reminder, e.g. call mum tomorrow at 9am", text: $rem.draft).textFieldStyle(.plain).font(Design.body).focused($focused)
                        .onSubmit { rem.add() }
                        .keepsIslandOpen(while: focused, in: model)
                }
                .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs)
                .background(Design.card, in: RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Design.rowRadius, style: .continuous).strokeBorder(Design.hairline, lineWidth: 0.5))
                HStack(spacing: Design.Space.xs) {
                    ForEach(ReminderFilter.allCases, id: \.self) { f in
                        FilterChip(symbol: f.symbol, label: localized(f.title), selected: filter == f, tint: Tab.reminders.tint) { filter = f }
                    }
                    Spacer()
                }
                let shown = rem.items.filter { filter.matches($0) }
                if rem.items.isEmpty {
                    EmptyState(symbol: "checkmark.circle", title: "Nothing to do", message: "Type a reminder above, with a date like tomorrow at 9am")
                } else if shown.isEmpty {
                    EmptyState(symbol: filter.symbol, title: "Nothing here", message: "No reminder matches this filter")
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Design.Space.xs) {
                            ForEach(ReminderGrouping.sections(shown), id: \.section) { group in
                                HStack(spacing: Design.Space.xs) {
                                    SectionHeader(group.section.title).fixedSize()
                                    Text(verbatim: "\(group.items.count)").font(Design.micro).foregroundStyle(Design.tertiary)
                                    Spacer(minLength: 0)
                                }.padding(.top, Design.Space.xs)
                                ForEach(group.items) { r in row(r, in: group.section) }
                            }
                        }
                    }
                    .animation(Motion.standard, value: rem.items)
                }
            }
        }
    }

    /// One reminder: its circle, its title, and its date. Overdue ones carry an icon as well as the colour; today's show the time only.
    private func row(_ r: ReminderItem, in section: ReminderSection) -> some View {
        let done = completing.contains(r.id)
        return HStack(spacing: Design.Space.s) {
            Button { complete(r) } label: {
                Image(systemName: done ? "checkmark.circle.fill" : "circle").foregroundStyle(done ? Tab.reminders.tint : Design.secondary)
            }.buttonStyle(.plain).accessibilityLabel("Complete")
            Text(r.title).lineLimit(1).strikethrough(done)
            Spacer()
            if let d = r.due {
                HStack(spacing: Design.Space.xs) {
                    if section == .overdue { Image(systemName: "exclamationmark.circle.fill").font(Design.icon(.xs)).accessibilityLabel("Overdue") }
                    if section == .today { Text(d, format: .dateTime.hour().minute()) }
                    else { Text(d, format: .dateTime.day().month(.abbreviated).hour().minute()) }
                }.foregroundStyle(section == .overdue ? Status.alert : Design.secondary)
            }
        }
        .font(Design.body).opacity(done ? Level.dimmed : 1)
        .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).rowCard()
        .contextMenu { Button("Complete") { complete(r) } }
        .transition(.opacity)
    }

    /// Ticks the circle, lets the row fade, then completes the reminder.
    private func complete(_ r: ReminderItem) {
        withAnimation(Motion.standard) { _ = completing.insert(r.id) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { rem.complete(r); completing.remove(r.id) }
    }
}

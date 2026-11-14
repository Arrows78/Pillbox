import AppKit
import Foundation
import SwiftUI

struct RemindersTab: View {
    @ObservedObject var rem = RemindersService.shared
    @ObservedObject var model = NotchModel.shared
    @FocusState private var focused: Bool
    @State private var filter: ReminderFilter = .all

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
                        VStack(spacing: Design.Space.xs) {
                            ForEach(shown) { r in
                                HStack(spacing: Design.Space.s) {
                                    Button { rem.complete(r) } label: { Image(systemName: "circle").foregroundStyle(Design.secondary) }.buttonStyle(.plain).accessibilityLabel("Complete")
                                    Text(r.title).lineLimit(1)
                                    Spacer()
                                    if let d = r.due { Text(d, format: .dateTime.day().month(.abbreviated).hour().minute()).foregroundStyle(r.overdue ? Status.alert : Design.secondary) }
                                }
                                .font(Design.body).padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).rowCard()
                                .contextMenu { Button("Complete") { rem.complete(r) } }
                            }
                        }
                    }
                }
            }
        }
    }
}

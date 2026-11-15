import SwiftUI
import EventKit
import Combine

struct AgendaEvent: Identifiable, Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let allDay: Bool
    let calendar: String
    let color: Color
    let join: URL?
}

/// One day of the agenda: its offset from today (0 is today) and the events that overlap it, all-day ones first.
struct AgendaDay: Equatable {
    let offset: Int
    let start: Date
    let events: [AgendaEvent]
}

/// Pure date helpers behind the Calendar tab, so the grouping can be tested without EventKit.
enum AgendaGrouping {
    /// The colours of the dots a day shows in the strip: one per calendar (so a busy day in one calendar is one dot), at most `limit`,
    /// in the order the events come.
    static func dotColors(_ day: AgendaDay, limit: Int = 3) -> [Color] {
        var seen = Set<String>(), out: [Color] = []
        for e in day.events where seen.insert(e.calendar).inserted { out.append(e.color) }
        return Array(out.prefix(limit))
    }

    /// Whether a timed event is going on at `now`. An all-day event is never "now": it would accent the first card of every day.
    static func isCurrent(_ e: AgendaEvent, now: Date) -> Bool { !e.allDay && e.start <= now && e.end > now }

    /// Where the "now" line goes among a day's events (all-day ones first): before the first timed event that has not ended,
    /// so the events above it are past and the one right below it is the one going on or coming next. Nil when the day has no timed event.
    static func nowLineIndex(in events: [AgendaEvent], now: Date) -> Int? {
        guard events.contains(where: { !$0.allDay }) else { return nil }
        return events.firstIndex { !$0.allDay && $0.end > now } ?? events.count
    }

    /// The `count` days from the start of `now`'s day. An event belongs to every day it overlaps, so a
    /// multi-day event shows on each of its days and one that is still running counts as today.
    static func days(_ events: [AgendaEvent], count: Int, now: Date, calendar: Calendar = .current) -> [AgendaDay] {
        let first = calendar.startOfDay(for: now)
        return (0..<max(count, 0)).compactMap { offset in
            guard let dayStart = calendar.date(byAdding: .day, value: offset, to: first),
                  let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return nil }
            let rows = events.filter { $0.start < dayEnd && ($0.end > dayStart || $0.start >= dayStart) }
                .sorted { ($0.allDay ? 0 : 1, $0.start, $0.title) < ($1.allDay ? 0 : 1, $1.start, $1.title) }
            return AgendaDay(offset: offset, start: dayStart, events: rows)
        }
    }

    /// The day of `day` at the hour and minute of `time`.
    static func combine(day: Date, time: Date, calendar: Calendar = .current) -> Date {
        let t = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: t.hour ?? 0, minute: t.minute ?? 0, second: 0, of: day) ?? day
    }

    /// The next full hour after `date`: the default start of a new event.
    static func nextHour(after date: Date, calendar: Calendar = .current) -> Date {
        calendar.nextDate(after: date, matching: DateComponents(minute: 0), matchingPolicy: .nextTime) ?? date
    }
}

/// Finds the link that joins a video call in an event's URL, location or notes.
enum MeetingLink {
    private static let hosts = ["zoom.us", "meet.google.com", "teams.microsoft.com", "teams.live.com", "webex.com", "whereby.com", "facetime.apple.com", "gotomeeting.com"]

    static func find(in texts: [String?]) -> URL? {
        for t in texts.compactMap({ $0 }) {
            let det = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
            for m in det?.matches(in: t, range: NSRange(t.startIndex..., in: t)) ?? [] {
                if let u = m.url, let h = u.host?.lowercased(), u.scheme?.hasPrefix("http") == true,
                   hosts.contains(where: { h == $0 || h.hasSuffix("." + $0) }) { return u }
            }
        }
        return nil
    }
}

@MainActor
final class AgendaModel: ObservableObject {
    static let shared = AgendaModel()
    @Published private(set) var events: [AgendaEvent] = []
    @Published private(set) var denied = false
    private var previewing = false

    /// For `--render` only: shows these events and reads no calendar.
    func preview(_ list: [AgendaEvent]) { previewing = true; denied = false; events = list }
    private var observer: NSObjectProtocol?
    private var feedChanges: AnyCancellable?

    func refresh() {
        guard !previewing else { return }
        denied = EKEventStore.authorizationStatus(for: .event) != .fullAccess && ICSFeeds.shared.feeds.isEmpty
        let own = EKEventStore.authorizationStatus(for: .event) == .fullAccess ? CalendarService.shared.agenda() : []
        events = (own + ICSFeeds.shared.events).sorted { ($0.allDay ? 0 : 1, $0.start) < ($1.allDay ? 0 : 1, $1.start) }
        MeetingAlert.shared.check(events)
        if observer == nil {
            observer = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
        // Adding or removing a feed changes the events too, not only the next fetch.
        if feedChanges == nil {
            feedChanges = ICSFeeds.shared.$feeds.dropFirst().receive(on: DispatchQueue.main).sink { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
    }
}

struct CalendarTab: View {
    @ObservedObject var model = AgendaModel.shared
    @ObservedObject var feeds = ICSFeeds.shared
    /// The day of the week strip that is open (0 is today), or nil for the agenda of today and tomorrow.
    @State private var selectedDay: Int?

    init(selectedDay: Int? = nil) { _selectedDay = State(initialValue: selectedDay) }
    @State private var adding = false
    /// The calendars the menu shows; the same set Settings edits (CalendarChoice.hiddenKey).
    @State private var hidden = CalendarChoice.hidden

    private func days(at now: Date) -> [AgendaDay] {
        if let selectedDay { return AgendaGrouping.days(model.events, count: 7, now: now).filter { $0.offset == selectedDay } }
        return AgendaGrouping.days(model.events, count: 2, now: now).filter { !$0.events.isEmpty }
    }

    var body: some View {
        Group {
            if model.denied {
                VStack(spacing: Design.Space.s) {
                    Image(systemName: "calendar.badge.exclamationmark").font(Design.icon(.large)).foregroundStyle(Ink.faint)
                    Text("Calendar access is off").foregroundStyle(.secondary)
                    Button("Allow Calendar Access") { PermissionsCenter.shared.request(.calendar) }.buttonStyle(PillButtonStyle(tint: Status.alert))
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: Design.Space.s) {
                    header
                    if adding {
                        NewEventForm { adding = false }
                    } else if days(at: Date()).allSatisfy({ $0.events.isEmpty }) {
                        VStack(spacing: Design.Space.xs) {
                            Image(systemName: "calendar").font(Design.icon(.large)).foregroundStyle(Ink.faint)
                            Text(selectedDay == nil ? "No events today or tomorrow" : "No events that day").foregroundStyle(.secondary)
                            if !feeds.failed.isEmpty {
                                Text("Some calendar links could not be loaded").font(Design.label).foregroundStyle(Status.caution)
                            }
                        }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        // Redrawn every minute: the "now" line moves and an event that has begun takes its accent.
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            ScrollView {
                                VStack(alignment: .leading, spacing: Design.Space.s) {
                                    ForEach(days(at: context.date), id: \.offset) { day in
                                        SectionHeader(Text(verbatim: dayTitle(day)))
                                        let line = day.offset == 0 ? AgendaGrouping.nowLineIndex(in: day.events, now: context.date) : nil
                                        ForEach(Array(day.events.enumerated()), id: \.element.id) { i, e in
                                            if i == line { NowLine(now: context.date) }
                                            row(e, now: context.date)
                                        }
                                        if line == day.events.count { NowLine(now: context.date) }
                                    }
                                }.frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
            }
        }
        .onAppear { model.refresh(); hidden = CalendarChoice.hidden }
    }

    private var header: some View {
        HStack(spacing: Design.Space.s) {
            CalendarDayStrip(days: AgendaGrouping.days(model.events, count: 7, now: Date()), selected: $selectedDay)
            Spacer()
            if EKEventStore.authorizationStatus(for: .event) == .fullAccess { calendarMenu }
            if !adding { Button("New event") { adding = true }.buttonStyle(PillButtonStyle()) }
        }.controlSize(.small)
    }

    /// Checkmarks for the macOS calendars that feed this tab.
    private var calendarMenu: some View {
        Menu {
            ForEach(CalendarService.eventStore.calendars(for: .event).sorted { $0.title < $1.title }, id: \.calendarIdentifier) { c in
                Toggle(isOn: visibility(c.calendarIdentifier)) { Text(verbatim: c.title) }
            }
        } label: {
            Label("Calendars", systemImage: "checklist")
        }
        .menuStyle(.borderlessButton).fixedSize()
    }

    private func visibility(_ id: String) -> Binding<Bool> {
        Binding(get: { !hidden.contains(id) }, set: { on in
            if on { hidden.remove(id) } else { hidden.insert(id) }
            UserDefaults.standard.set(Array(hidden).sorted(), forKey: CalendarChoice.hiddenKey)
            CalendarService.shared.refresh(); AgendaModel.shared.refresh()
        })
    }

    private func dayTitle(_ day: AgendaDay) -> String {
        switch day.offset {
        case 0: return localized("Today")
        case 1: return localized("Tomorrow")
        default: return day.start.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
        }
    }

    private func row(_ e: AgendaEvent, now: Date) -> some View {
        let current = AgendaGrouping.isCurrent(e, now: now)
        let shape = RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous)
        return HStack(spacing: Design.Space.s) {
            RoundedRectangle(cornerRadius: Design.barRadius).fill(e.color).frame(width: Design.Size.s4, height: Design.Size.s32)
            VStack(alignment: .leading, spacing: Design.Space.hairline) {
                Text(verbatim: e.title).font(Design.bodyMedium).lineLimit(1)
                Text(verbatim: e.allDay ? localized("All day") : "\(e.start.formatted(date: .omitted, time: .shortened)) – \(e.end.formatted(date: .omitted, time: .shortened))")
                    .font(Design.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if current { Text("Now").font(Design.captionStrong).foregroundStyle(e.color).padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.hairline).background(e.color.opacity(Level.soft), in: Capsule()) }
            if let url = e.join, e.end > now {
                Button { NSWorkspace.shared.open(url) } label: { Label("Join", systemImage: "video.fill") }.buttonStyle(PillButtonStyle(tint: Status.positive))
            }
        }
        .opacity(e.end < now && !e.allDay ? Level.dimmed : 1)
        .padding(Design.Space.s)
        .background(current ? e.color.opacity(Level.wash) : Design.card, in: shape)
        .overlay(shape.strokeBorder(current ? e.color.opacity(Level.strong) : .clear, lineWidth: 1))
        .accessibilityElement(children: .contain).accessibilityAddTraits(current ? .isSelected : [])
    }
}

/// The seven days from today as a strip: the weekday, the date and a dot per calendar with something on, so a glance says which days are busy.
/// A click opens the day; "Two days" goes back to the agenda of today and tomorrow.
struct CalendarDayStrip: View {
    let days: [AgendaDay]
    @Binding var selected: Int?

    var body: some View {
        HStack(spacing: Design.Space.xs) {
            Button { selected = nil } label: {
                Text("Two days").font(Design.labelStrong).foregroundStyle(selected == nil ? Ink.full : Ink.mid).lineLimit(1).fixedSize()
                    .padding(.horizontal, Design.Space.s).frame(height: Design.Size.s40)
                    .background(selected == nil ? Tab.calendar.tint.opacity(Level.mid) : Fill.faint, in: RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
            }.buttonStyle(.plain).accessibilityAddTraits(selected == nil ? .isSelected : [])
            ForEach(days, id: \.offset) { day in
                let on = selected == day.offset
                Button { selected = on ? nil : day.offset } label: {
                    VStack(spacing: Design.Space.hairline) {
                        Text(day.start, format: .dateTime.weekday(.narrow)).font(Design.micro).foregroundStyle(on ? Ink.full : Design.secondary)
                        Text(day.start, format: .dateTime.day()).font(Design.labelStrong).foregroundStyle(on ? Ink.full : (day.offset == 0 ? Tab.calendar.tint : Ink.high))
                        HStack(spacing: Design.Space.hairline) {
                            ForEach(Array(AgendaGrouping.dotColors(day).enumerated()), id: \.offset) { _, c in Circle().fill(c).frame(width: Design.Size.s4, height: Design.Size.s4) }
                        }.frame(height: Design.Size.s4)
                    }
                    .frame(width: Design.Size.s36, height: Design.Size.s40)
                    .background(on ? Tab.calendar.tint.opacity(Level.mid) : Fill.faint, in: RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore).accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityLabel(Text(day.start, format: .dateTime.weekday(.wide).day().month(.wide)))
                .accessibilityValue(Text(verbatim: day.events.isEmpty ? localized("No events") : day.events.count == 1 ? localized("1 event") : localized("%lld events", day.events.count)))
            }
        }
    }
}

/// A line across the day's list where the time is now: a dot, a hairline and the time, in red.
struct NowLine: View {
    let now: Date

    var body: some View {
        HStack(spacing: Design.Space.xs) {
            Circle().fill(Status.alert).frame(width: Design.Size.s8, height: Design.Size.s8)
            Rectangle().fill(Status.alert).frame(height: Design.Size.hairline)
            Text(now, format: .dateTime.hour().minute()).font(Design.text(.caption, weight: .semibold, design: .monospaced)).foregroundStyle(Status.alert)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel(Text("Now")).accessibilityValue(Text(now, format: .dateTime.hour().minute()))
    }
}

/// Title, day, start time and length of a new event, saved to the default calendar. A failure stays on the form.
struct NewEventForm: View {
    var onDone: () -> Void
    @State private var title = ""
    @State private var day = Date()
    @State private var time = AgendaGrouping.nextHour(after: Date())
    @State private var minutes = 60
    @State private var error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.s) {
            TextField("Event title", text: $title).textFieldStyle(.roundedBorder)
            HStack(spacing: Design.Space.s) {
                DatePicker("", selection: $day, displayedComponents: .date).labelsHidden()
                Text("Start").font(Design.label).foregroundStyle(.secondary)
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute).labelsHidden()
            }
            HStack(spacing: Design.Space.s) {
                Picker("", selection: $minutes) {
                    Text(localized("%d min", 30)).tag(30)
                    Text(localized("%d min", 60)).tag(60)
                }.pickerStyle(.segmented).labelsHidden().frame(width: Design.Size.narrow)
                Spacer()
                Button("Cancel") { onDone() }.buttonStyle(PillButtonStyle())
                Button("Add") { add() }.buttonStyle(PillButtonStyle(tint: Status.positive))
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if let message = error {
                Text(message).font(Design.label).foregroundStyle(Status.caution)
            }
        }
        .controlSize(.small)
    }

    private func add() {
        let name = title.trimmingCharacters(in: .whitespaces)
        do {
            try CalendarService.shared.createEvent(title: name, start: AgendaGrouping.combine(day: day, time: time), duration: TimeInterval(minutes * 60))
            onDone()
        } catch {
            self.error = (error as? CalendarAddError ?? .saveFailed).message
        }
    }
}

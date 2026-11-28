import SwiftUI

/// Sample data for `--render` only: every tab that reads something from the Mac shows the same made-up content, so a
/// render says how a tab looks with data, without reading (or writing) the real files, calendars or accounts.
@MainActor
enum DemoData {
    static func install() {
        let now = Date()
        func ago(_ minutes: Double) -> Date { now.addingTimeInterval(-minutes * 60) }
        func later(_ minutes: Double) -> Date { now.addingTimeInterval(minutes * 60) }

        // Stocks: one rising, one falling, a crypto pair that never closes.
        let stocks = StocksService.shared
        stocks.previewing = true
        stocks.watchlist = [Watch(symbol: "AAPL", above: 240, below: 210), Watch(symbol: "MSFT"), Watch(symbol: "^GSPC"), Watch(symbol: "BTC-USD"), Watch(symbol: "WPEA.PA")]
        func wave(_ base: Double, _ drift: Double) -> [Double] {
            (0..<40).map { i -> Double in
                let t = Double(i)
                let trend: Double = drift * t / 40
                let ripple: Double = sin(t / 3) * base * 0.004
                return base + trend + ripple
            }
        }
        stocks.quotes = [
            "AAPL": Quote(symbol: "AAPL", price: 228.4, previousClose: 224.1, series: wave(224, 4.3), state: "Open"),
            "MSFT": Quote(symbol: "MSFT", price: 412.9, previousClose: 418.7, series: wave(418, -5.8), state: "Open"),
            "^GSPC": Quote(symbol: "^GSPC", price: 5931.2, previousClose: 5902.0, series: wave(5900, 31), state: "Open"),
            "BTC-USD": Quote(symbol: "BTC-USD", price: 96_410, previousClose: 97_050, series: wave(97_000, -640), state: "Open"),
            "WPEA.PA": Quote(symbol: "WPEA.PA", price: 5.64, previousClose: 5.64, series: wave(5.64, 0), state: "Closed"),
        ]
        stocks.pinned = "AAPL"

        // Pull requests across two repositories, with every checks and review state.
        PullRequestsService.shared.preview(
            mine: [
                PullRequest(title: "Group the tabs in four families", repo: "Arrows78/Pillbox", number: 42, url: "https://github.com/Arrows78/Pillbox/pull/42", draft: false, checks: .passing, review: .approved),
                PullRequest(title: "Show the app a clipboard entry came from", repo: "Arrows78/Pillbox", number: 43, url: "https://github.com/Arrows78/Pillbox/pull/43", draft: false, checks: .pending, review: .required),
                PullRequest(title: "Draft: rework the teleprompter controls", repo: "Arrows78/Pillbox", number: 44, url: "https://github.com/Arrows78/Pillbox/pull/44", draft: true),
                PullRequest(title: "Fix the retry loop on a 429 answer", repo: "Arrows78/homebrew-pillbox", number: 7, url: "https://github.com/Arrows78/homebrew-pillbox/pull/7", draft: false, checks: .failing, review: .changes),
            ],
            review: [
                PullRequest(title: "Add a sidecar mode for the metadata writer", repo: "Arrows78/tagvault", number: 18, url: "https://github.com/Arrows78/tagvault/pull/18", draft: false, checks: .passing, review: .required),
            ])

        // Reminders: late, today, later and without a date.
        RemindersService.shared.preview([
            ReminderItem(id: "r1", title: "Send the invoice to the accountant", due: ago(26 * 60)),
            ReminderItem(id: "r2", title: "Renew the domain name", due: ago(3 * 60)),
            ReminderItem(id: "r3", title: "Call mum", due: later(2 * 60)),
            ReminderItem(id: "r4", title: "Review the release notes", due: later(30 * 60)),
            ReminderItem(id: "r5", title: "Book the train for the 21st", due: later(3 * 24 * 60)),
            ReminderItem(id: "r6", title: "Buy a birthday present", due: nil),
        ])

        // Notifications from three apps, one of them with several rows.
        NotificationMirror.shared.preview([
            NotificationItem(id: 1, app: "com.apple.MobileSMS", title: "Camille", body: "Are you coming tonight? We keep you a seat.", date: ago(4), sender: "Camille"),
            NotificationItem(id: 2, app: "com.tinyspeck.slackmacgap", title: "#releases", body: "Pillbox 0.13.0 is out. Thanks everyone for the reviews!", date: ago(18)),
            NotificationItem(id: 3, app: "com.tinyspeck.slackmacgap", title: "Antoine", body: "Can you look at the CI before lunch?", date: ago(32)),
            NotificationItem(id: 4, app: "com.apple.mail", title: "Your receipt from Apple", body: "Apple One, 1 month", date: ago(95)),
            NotificationItem(id: 5, app: "com.apple.mail", title: "Weekly digest", body: "Seven things you missed this week.", date: ago(180)),
        ])

        // AI usage: Claude Code with its 5-hour window, Codex with a limit, a tool idle this week.
        let days = ["M", "T", "W", "T", "F", "S", "S"]
        func series(_ values: [Int]) -> [(label: String, tokens: Int)] { Array(zip(days, values)).map { ($0, $1) } }
        AIUsageService.shared.preview([
            ProviderUsage(name: "Claude Code", symbol: "sparkles", fiveHour: 1_240_000, today: 3_800_000, week: 21_500_000, cacheRead: 180_000_000,
                          days: series([2_100_000, 4_800_000, 3_900_000, 5_200_000, 3_800_000, 900_000, 800_000]), lastActivity: ago(6),
                          limitPercent: 72, limitWindowMinutes: 300, limitResetsAt: later(95), installed: true),
            ProviderUsage(name: "Codex", symbol: "terminal", fiveHour: 120_000, today: 640_000, week: 2_900_000,
                          days: series([300_000, 450_000, 600_000, 520_000, 640_000, 200_000, 190_000]), lastActivity: ago(240),
                          limitPercent: 34, limitWindowMinutes: 300, limitResetsAt: later(210), installed: true),
            ProviderUsage(name: "Gemini CLI", symbol: "diamond", week: 0, lastActivity: nil, installed: true),
        ])

        // Calendar: a meeting in progress, one soon with a link, an all-day event and tomorrow.
        let cal = Calendar.current, day = cal.startOfDay(for: now)
        AgendaModel.shared.preview([
            AgendaEvent(id: "e0", title: "Team off-site", start: day, end: day.addingTimeInterval(86_400), allDay: true, calendar: "Events", color: .purple, join: nil),
            AgendaEvent(id: "e1", title: "Design review", start: ago(20), end: later(25), allDay: false, calendar: "Work", color: Status.info, join: nil),
            AgendaEvent(id: "e2", title: "1:1 with Antoine", start: later(40), end: later(70), allDay: false, calendar: "Work", color: Status.info, join: URL(string: "https://meet.example.com/abc")),
            AgendaEvent(id: "e3", title: "Dentist", start: later(26 * 60), end: later(27 * 60), allDay: false, calendar: "Personal", color: Status.caution, join: nil),
        ])

        // Clipboard: text, a link, a secret, an image, with their apps.
        ClipboardService.shared.items = [
            ClipItem(text: "Let's meet at 3pm to go over the roadmap and the open questions.", date: ago(2), source: "com.apple.Notes"),
            ClipItem(text: "https://developer.apple.com/design/human-interface-guidelines", date: ago(9), source: "com.apple.Safari"),
            ClipItem(text: "sk-demo-xxxxxxxxxxxxxxxx", date: ago(2), secret: true, source: "com.apple.Terminal"),
            ClipItem(text: "swift build -c release --build-system native", date: ago(40), pinned: true, source: "com.apple.Terminal"),
            ClipItem(text: "Order #48213 shipped, arrives Thursday", date: ago(120), source: "com.apple.mail"),
        ]

        // Shelf: files that exist on every Mac.
        ShelfService.shared.items = ["/System/Applications/Calendar.app", "/System/Applications/Notes.app", "/System/Applications/Preview.app", "/System/Applications/Utilities/Terminal.app"].map { ShelfItem(path: $0) }

        // Prompter: two scripts, the second one selected (a new data folder has none).
        let prompter = PrompterStore.shared
        prompter.add(); prompter.setText("Welcome back.\nToday: the roadmap, the open questions, and what we decide before Friday.")
        prompter.add(); prompter.setText("Good evening, and thank you for joining us.\nTonight we look at three things: the plan, the numbers, and what comes next.\nLet us start with the plan.\nIt has four steps, and each one builds on the last.\nThe first is the simplest, and it is the one most teams skip.")

        // Launcher: apps that exist on every Mac, shortcuts and actions.
        LauncherStore.shared.paths = ["/System/Applications/Calendar.app", "/System/Applications/Notes.app", "/System/Applications/Preview.app", "/System/Applications/Utilities/Terminal.app"]
        ShortcutsService.shared.preview(["Morning routine", "Resize image", "Send to Antoine", "Turn on focus", "Quick note"])
        QuickActionsStore.shared.actions = [QuickAction(name: "Open the repository", kind: .url, value: "https://github.com/Arrows78/Pillbox"), QuickAction(name: "Flush DNS", kind: .shell, value: "dscacheutil -flushcache")]

        // Music: a track on Spotify with a generated cover.
        let music = MusicService.shared
        music.player = .spotify
        music.title = "Blue in Green"; music.artist = "Miles Davis"; music.album = "Kind of Blue"
        music.duration = 337; music.position = 94; music.isPlaying = true
        music.artwork = NSImage(size: NSSize(width: 300, height: 300), flipped: false) { rect in
            NSGradient(colors: [NSColor(srgbRed: 0.05, green: 0.2, blue: 0.5, alpha: 1), NSColor(srgbRed: 0.1, green: 0.55, blue: 0.75, alpha: 1)])?.draw(in: rect, angle: 60)
            return true
        }

        // Notes: two open, one done.
        NotesStore.shared.notes = [
            Note(text: "Ask for the logo in SVG", date: ago(5)),
            Note(text: "Rename the release branch", date: ago(60)),
            Note(text: "Book the venue", done: true, date: ago(24 * 60)),
        ]
    }
}

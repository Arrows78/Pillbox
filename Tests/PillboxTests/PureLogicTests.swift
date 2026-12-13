import Foundation
import Testing
@testable import Pillbox

/// The palette: fuzzy matching, recent commands and prefixes.
@MainActor
@Suite struct PaletteLogicTests {
    @Test func lettersMustAllBeThereInOrder() {
        #expect(FuzzyMatch.score("kbl", in: "Keyboard backlight") != nil)
        #expect(FuzzyMatch.score("snx", in: "Snap center") == nil)
    }

    @Test func aRunOfLettersBeatsScatteredOnes() {
        #expect(FuzzyMatch.score("snap", in: "Snap center") ?? 0 > FuzzyMatch.score("snap", in: "Sensor nominal active payload") ?? 0)
    }

    @Test func prefixesSplitTheQuery() {
        if case .commands(let rest) = PalettePrefix(">mute") {
            #expect(rest == "mute")
        } else {
            Issue.record("> should keep commands")
        }
        if case .clipboard(let rest) = PalettePrefix("/code") {
            #expect(rest == "code")
        } else {
            Issue.record("/ should keep the clipboard")
        }
        if case .none = PalettePrefix("mute") {} else { Issue.record("no prefix means everything") }
    }

    @Test func recentCommandsComeFirstOnceEach() {
        let key = PaletteRecents.key
        let saved = UserDefaults.standard.object(forKey: key)
        defer { UserDefaults.standard.set(saved, forKey: key) }
        UserDefaults.standard.removeObject(forKey: key)
        PaletteRecents.record("Alpha")
        PaletteRecents.record("Beta")
        PaletteRecents.record("Alpha")
        #expect(PaletteRecents.titles == ["Alpha", "Beta"])
    }
}

/// The quiet hours of the islands, including the period that crosses midnight.
@MainActor
@Suite struct QuietHoursTests {
    @Test func daytimePeriod() {
        #expect(QuietHours.isQuiet(hour: 14, from: 13, to: 15))
        #expect(!QuietHours.isQuiet(hour: 15, from: 13, to: 15))
    }

    @Test func periodOverMidnightHoldsLateAndEarly() {
        #expect(QuietHours.isQuiet(hour: 23, from: 22, to: 7))
        #expect(QuietHours.isQuiet(hour: 3, from: 22, to: 7))
        #expect(!QuietHours.isQuiet(hour: 12, from: 22, to: 7))
    }

    @Test func offWithoutAStart() {
        #expect(!QuietHours.isQuiet(hour: 3, from: -1, to: 7))
    }
}

/// The pomodoro cycle and the timer's CSV export.
@MainActor
@Suite struct TimerLogicTests {
    @Test func everyFourthFocusSessionGivesTheLongBreak() {
        #expect(Pomodoro.longBreakDue(focusDone: 4, every: 4))
        #expect(!Pomodoro.longBreakDue(focusDone: 3, every: 4))
        #expect(!Pomodoro.longBreakDue(focusDone: 4, every: 0))
        #expect(!Pomodoro.longBreakDue(focusDone: 0, every: 4))
    }

    @Test func cSVHasAHeaderAndOneSortedRowPerDay() {
        #expect(FocusExport.csv(["2026-11-02": 3, "2026-11-01": 1]) == "date,focus_sessions\n2026-11-01,1\n2026-11-02,3\n")
        #expect(FocusExport.csv([:]) == "date,focus_sessions\n")
    }

    @Test func theEndSoundIsOneOfTheOfferedOnes() {
        #expect(FocusExport.sounds.contains(Preferences.timerSound.defaultValue))
    }
}

/// The reminder filters, with fixed dates so the test does not depend on today.
@MainActor
@Suite struct ReminderFilterTests {
    private let cal = Calendar(identifier: .gregorian)
    private func date(_ day: Int, _ hour: Int) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour))!
    }

    @Test func filters() {
        let now = date(11, 12)
        let undated = ReminderItem(id: "u", title: "u", due: nil)
        let today = ReminderItem(id: "t", title: "t", due: date(11, 9))
        let late = ReminderItem(id: "l", title: "l", due: date(10, 9))
        let later = ReminderItem(id: "n", title: "n", due: date(12, 9))
        #expect([undated, today, late, later].allSatisfy { ReminderFilter.all.matches($0, now: now, calendar: cal) })
        #expect(ReminderFilter.today.matches(today, now: now, calendar: cal))
        #expect(!ReminderFilter.today.matches(late, now: now, calendar: cal))
        #expect(!ReminderFilter.today.matches(later, now: now, calendar: cal))
        #expect(ReminderFilter.overdue.matches(late, now: now, calendar: cal))
        #expect(!ReminderFilter.overdue.matches(later, now: now, calendar: cal))
        #expect(!ReminderFilter.today.matches(undated, now: now, calendar: cal))
        #expect(!ReminderFilter.overdue.matches(undated, now: now, calendar: cal))
    }
}

/// Pull requests: GitHub's checks and review from gh's JSON, GitLab's merge requests from glab's.
@MainActor
@Suite struct PullRequestParsingTests {
    private func state(_ json: String) -> (checks: PRChecks, review: PRReview)? {
        GitHubPRs.summarize(Data(json.utf8))
    }

    @Test func aFailedCheckWinsOverTheOthers() {
        let s = state(#"{"reviewDecision":"APPROVED","statusCheckRollup":[{"conclusion":"SUCCESS","status":"COMPLETED"},{"conclusion":"FAILURE","status":"COMPLETED"}]}"#)
        #expect(s?.checks == .failing)
        #expect(s?.review == .approved)
    }

    @Test func aRunningCheckIsPendingAndAReviewAskedIsRequired() {
        let s = state(#"{"reviewDecision":"REVIEW_REQUIRED","statusCheckRollup":[{"conclusion":"","status":"IN_PROGRESS"},{"conclusion":"SUCCESS","status":"COMPLETED"}]}"#)
        #expect(s?.checks == .pending)
        #expect(s?.review == .required)
    }

    @Test func aCommitStatusCountsAndNoDecisionIsNone() {
        let s = state(#"{"reviewDecision":"","statusCheckRollup":[{"state":"SUCCESS"}]}"#)
        #expect(s?.checks == .passing)
        #expect(s?.review == PRReview.none)
    }

    @Test func noChecksAtAllIsNone() {
        #expect(state(#"{"reviewDecision":"CHANGES_REQUESTED","statusCheckRollup":[]}"#)?.checks == PRChecks.none)
    }

    @Test func gitLabMergeRequestKeepsProjectNumberAndDraft() {
        let json = #"[{"title":"Fix login","web_url":"https://gitlab.example.com/team/app/-/merge_requests/12","iid":12,"draft":true,"references":{"short":"!12","full":"team/app!12"}},{"title":"Bad","web_url":"http://insecure","iid":1,"references":{"full":"x!1"}}]"#
        let prs = GitLabMRs.parse(Data(json.utf8))
        #expect(prs.count == 1)
        #expect(prs.first?.repo == "team/app")
        #expect(prs.first?.number == 12)
        #expect(prs.first?.draft == true)
    }
}

/// Weather: the hourly forecast and the rain rule.
@MainActor
@Suite struct WeatherLogicTests {
    @Test func eachCompleteHourIsKeptInOrder() {
        let json = #"{"hourly":{"time":["2026-11-11T14:00","2026-11-11T15:00","2026-11-11T16:00"],"temperature_2m":[12.4,11.6,10.2],"precipitation_probability":[10,70,90]}}"#
        let hours = WeatherService.parseHourly(Data(json.utf8), status: 200)
        #expect(hours.count == 3)
        #expect(hours.first?.temperature == 12)
        #expect(hours[1].rainChance == 70)
        #expect(WeatherService.parseHourly(Data(json.utf8), status: 500).isEmpty)
        let now = hours[0].hour
        #expect(WeatherService.rainSoon(hours, now: now, threshold: 60)?.rainChance == 70)
        #expect(WeatherService.rainSoon(hours, now: now, threshold: 95) == nil)
    }
}

/// The shelf, notifications, the menu bar calendar, music volume, the keyboard backlight and the browser's media.
@MainActor
@Suite struct MiscLogicTests {
    @Test func shelfEntriesAgeOutAfterTheDaysChosen() {
        let now = Date()
        #expect(ShelfService.cutoff(keepDays: 0, now: now) == nil)
        #expect(ShelfService.cutoff(keepDays: 7, now: now).map { now.timeIntervalSince($0) } == 7.0 * 86400)
    }

    @Test func aShelfEntryFromBeforeDatesStillLoads() throws {
        let old = Data(#"{"id":"6B6F2C1E-0000-4000-8000-000000000001","path":"/tmp/a.txt"}"#.utf8)
        #expect(try JSONDecoder().decode(ShelfItem.self, from: old).path == "/tmp/a.txt")
    }

    @Test func notificationMuteIsPerApp() {
        let key = NotificationMute.key
        let saved = UserDefaults.standard.object(forKey: key)
        defer { UserDefaults.standard.set(saved, forKey: key) }
        UserDefaults.standard.removeObject(forKey: key)
        NotificationMute.setMuted("com.apple.mail", true)
        #expect(NotificationMute.isMuted("com.apple.mail"))
        #expect(!NotificationMute.isMuted("com.apple.Notes"))
        NotificationMute.setMuted("com.apple.mail", false)
        #expect(!NotificationMute.isMuted("com.apple.mail"))
    }

    @Test func menuBarCalendarShowsWithinTheHoursChosen() {
        let now = Date()
        #expect(MenuBarCalendar.showsEvent(starting: now.addingTimeInterval(9 * 3600), within: 0, now: now))
        #expect(MenuBarCalendar.showsEvent(starting: now.addingTimeInterval(3600), within: 1, now: now))
        #expect(!MenuBarCalendar.showsEvent(starting: now.addingTimeInterval(4 * 3600), within: 3, now: now))
    }

    @Test func musicVolumeIsKeptBetweenZeroAndOneHundred() {
        #expect(MusicService.clampVolume(-5) == 0)
        #expect(MusicService.clampVolume(130) == 100)
        #expect(MusicService.clampVolume(40) == 40)
    }

    @Test func keyboardBacklightShowsOnlyChangesMadeOutsideTheApp() {
        #expect(KeyboardBacklight.shouldShow(previous: 0.25, current: 0.5, appliedByApp: nil))
        #expect(!KeyboardBacklight.shouldShow(previous: 0.25, current: 0.5, appliedByApp: 0.5))
        #expect(!KeyboardBacklight.shouldShow(previous: 0.5, current: 0.5, appliedByApp: nil))
        #expect(!KeyboardBacklight.shouldShow(previous: nil, current: 0.5, appliedByApp: nil))
    }

    @Test func browserMediaAnswerIsReadFromTheEnd() {
        let now = BrowserMusic.parse("Song | Live|0|12.5|200", bundleID: "com.google.Chrome", browser: "Chrome")
        #expect(now?.title == "Song | Live")
        #expect(now?.playing == true)
        #expect(now?.position == 12.5)
        #expect(now?.duration == 200)
        #expect(BrowserMusic.parse("T|1|0|0", bundleID: "x", browser: "x")?.playing == false)
        #expect(BrowserMusic.parse("none", bundleID: "x", browser: "x") == nil)
        #expect(BrowserMusic.script(bundleID: "com.google.Chrome", js: "1") != nil)
        #expect(BrowserMusic.script(bundleID: "org.mozilla.firefox", js: "1") == nil)
    }
}

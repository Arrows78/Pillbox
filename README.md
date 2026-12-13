<div align="center">

<img src="docs/icon.png" alt="Pillbox app icon" width="128">

# 💊 Pillbox

**A notch island for macOS: music, timers, clipboard, files and system alerts, one hover away.**

![GitHub last commit](https://img.shields.io/github/last-commit/Arrows78/Pillbox?style=for-the-badge&color=FD8494&logoColor=D9E0EE&logo=github)
![GitHub commit activity](https://img.shields.io/github/commit-activity/m/Arrows78/Pillbox?style=for-the-badge&color=FF6022&logoColor=D9E0EE&logo=git)
![GitHub repo size](https://img.shields.io/github/repo-size/Arrows78/Pillbox?style=for-the-badge&color=FECB02&logoColor=D9E0EE&logo=databricks)
![Github open issues](https://img.shields.io/github/issues/Arrows78/Pillbox?style=for-the-badge&color=D9E0EE&logoColor=D9E0EE&logo=jira)

[![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=D9E0EE)](https://www.swift.org/)
[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?style=for-the-badge&logo=apple&logoColor=D9E0EE)](https://www.apple.com/macos/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-AppKit-0D96F6?style=for-the-badge&logo=swift&logoColor=D9E0EE)](https://developer.apple.com/xcode/swiftui/)
[![CI](https://img.shields.io/github/actions/workflow/status/Arrows78/Pillbox/ci.yml?branch=main&style=for-the-badge&label=CI&logo=githubactions&logoColor=D9E0EE)](https://github.com/Arrows78/Pillbox/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-CBA6F7?style=for-the-badge&logo=opensourceinitiative&logoColor=D9E0EE)](LICENSE)

</div>

**Pillbox** turns the notch of your MacBook into a small control centre. Hover it and it opens into tabs for what is playing, your timers, your clipboard history, a shelf for files and your pinned apps. Collapsed, it shows live activity on both sides and pops short islands for events such as a download finishing or the battery reaching a level. On Macs and monitors without a notch it becomes a virtual pill at the top of the screen.

> [!NOTE]
> Pillbox has no account and no analytics, and keeps its data on your Mac. A few features do talk to the network, only when you use them: see [What leaves your Mac](#-what-leaves-your-mac).

## ✨ Features

The highlights below. The full list, with every option and limit, is in **[docs/FEATURES.md](docs/FEATURES.md)**.

### 🏝️ Island

- **Hover to open**, auto-close when the pointer leaves. Tabs: Home, Timer, Calendar, Reminders, Notifications, Notes, Music, Prompter, Pull requests, AI usage, Terminal, Launcher, Stocks, Clipboard, Shelf.
- **Switch tabs** with ⌘1–9 (your visible tabs, in your order) or a two-finger swipe; hide and reorder them in Settings.
- **Live wings** on the collapsed pill (art and equalizer, timer, keep-awake, mic and camera dots, a pinned stock) and **activity islands** that queue instead of replacing each other.
- **Any Mac**: a virtual pill where there is no notch. Four themes, quiet hours, and a panel size from 80 to 130 %.
- **English, French, Spanish and German** (Spanish and German are machine translations, not yet reviewed by a native speaker). VoiceOver labels throughout.

### 🎵 Music

- **Spotify and Apple Music**: artwork, seek, transport, shuffle, repeat and favourite.
- **Synced lyrics** (LRCLIB), a **floating player** and full-screen lyrics.
- **App volume** and a **system equalizer** (macOS 14.4+ for app volume).

### ⏱️ Timer

- **Focus, break, countdown and stopwatch**, wall-clock based so they never drift, with chaining, streaks and a 7-day chart.
- **Block distracting apps** while a Focus timer runs (opt-in), ambient noise and emoji mascots.

### 📋 Clipboard

- **History** with pins and search, capped at 60 unpinned items; **OCR** of copied images; smart cards for links, colours and emails.
- **Snippets**, a **copy stack** to paste several items in order, and import from Maccy or Alfred.
- Concealed items from password managers are skipped.

### 🗂️ Shelf and apps

- **File shelf**: drop files on the notch and drag them back out later; AirDrop, zip, reveal in Finder.
- **Annotate** and **convert** images, audio and video, offline; screenshots land on the shelf.
- **Launcher** for pinned apps and Apple Shortcuts, **quick actions** (shell commands, links, web mini-apps), **Notes** and a real **Terminal** tab.

### 📈 Stocks and weather

- **Watchlist** with sparklines (Yahoo Finance), price alerts at ±2 % or ±5 %, and one symbol pinned to the pill.
- **Weather** on Home from Open-Meteo, with an optional rain alert.

### 🤖 AI tools

- **AI usage**: tokens for Claude Code, Codex, Gemini CLI, OpenCode and Cursor (plus Copilot, opt-in), read from local logs, with a limit alert.
- **Pull requests** from GitHub (`gh`) or GitLab (`glab`), using their existing login.
- **Agent approvals**: Allow / Deny islands for Claude Code tool calls and other agents.
- **Long-command and build islands**, and a Claude Code turn summary.

### 🔔 Alerts and tools

- **System and battery**: battery alerts and 24 h history, fast-drain alert, Bluetooth audio, downloads, drives with one-tap Eject, call and privacy indicators.
- **Screen tools**: colour picker, area screenshot, screen recording, QR codes, window watch, and **Ask about screen** (Vision OCR, optional Anthropic key).
- **Focus and wellbeing**: break reminder, eye breaks, keyboard-cleaning lock, Focus mode island.
- **Display and audio**: volume and brightness islands, external display brightness, extra brightness on XDR screens, keyboard backlight, mic mute.
- **Windows and input**: eight snap zones, window drag, Hyper key, keystroke display, dictation.
- **Menu bar and desktop**: hide menu bar icons, pop tabs out as their own icons, desktop widgets.
- **Calendar and reminders**: next event with a Join button, meeting alerts, `.ics` subscriptions, Apple Reminders with natural-language entry.

### ⌨️ Command palette

- `⌃⌥K` opens it from anywhere: jump to a tab, start a timer, run a Shortcut, paste from the clipboard history, calculate, convert units.
- `event dinner tomorrow 8pm` adds a calendar event and `note buy milk` saves an Apple Note.
- Anything else is a **web search**, with bangs such as `yt`, `gh` and `w`, and `tr` to translate.

### 🔌 For AI apps

- **MCP server**: `Pillbox --mcp` lets an AI app start timers, control the music, add files to the shelf, show a message or keep the Mac awake. It works only while the local API is on.

### 🔗 Developer API

Off by default (**Settings › Developer API**). Scripts and CI can show a message in the notch; `/approve`, `/action` and `/turn` serve the AI hooks. It listens on `127.0.0.1` only, with a per-install token.

```bash
curl -X POST http://127.0.0.1:9998/notify \
  -H "Authorization: Bearer <token>" \
  -d '{"title":"Build done","message":"main passed","symbol":"hammer.fill","duration":4}'
```

Titles are limited to 120 characters, messages to 500, durations to 1–10 seconds. Details in [docs/FEATURES.md](docs/FEATURES.md#developer-api).

## ⌨️ Default shortcuts

| Shortcut | Action |
| --- | --- |
| `⌃⌥K` | Command palette |
| `⌃⌥N` | Toggle the notch |
| `⌃⌥V` | Paste the next item of the copy stack (opt-in) |
| `⌃⌥D` | Dictate (off until you turn it on in Settings › Shortcuts) |
| `⌘1`–`⌘9` | Switch tab while the notch is open |
| `⌃⌥` + drag | Move the window under the pointer, add `⇧` to resize (opt-in) |

Search bangs in the palette: `g`, `ddg`, `b`, `br`, `e`, `yt`, `w`, `gh`, `map`, and `tr` to translate.

## 🛠️ Scripts

<details>
<summary>Build, check and debug commands</summary>

| Command | Description |
| --- | --- |
| `./build.sh` | Builds `build/Pillbox.app`, then **installs it into `/Applications`** and relaunches it. `PILLBOX_NO_INSTALL=1` skips the install (CI does too), `PILLBOX_UNIVERSAL=1` builds for Apple Silicon and Intel, `PILLBOX_SIGN_IDENTITY` picks the signing identity. |
| `./install.sh` | Builds, installs into `/Applications` and relaunches. `--no-launch` skips the relaunch, `--no-build` reuses the last build. |
| `./scripts/ci.sh` | The same checks as CI: release tool tests, release files check, translations check, settings index check, `swift test`, the build, then the self-test in English, French, Spanish and German. |
| `python3 scripts/check_l10n.py` | Fails when an English text has no French, Spanish or German translation. |
| `python3 scripts/gen_lproj.py` | Rebuilds the Spanish and German strings from `scripts/data/translations.tsv`, refusing missing keys and changed placeholders. |
| `python3 scripts/gen_settings_index.py` | Rebuilds `SettingsIndex.swift` (the titles the settings search matches); `--check` fails when it is out of date. |
| `scripts/make_signing_identity.sh` | Creates a self-signed `Pillbox Local Signing` certificate in your login keychain so rebuilds keep their permissions (asks for your password; not a Developer ID). |
| `build/Pillbox.app/Contents/MacOS/Pillbox --selftest` | Non-interactive checks (parsers, maths, timers, stores, shelf zip, conversions, usage scan, SQLite and Keychain access, island geometry, approvals) against a throwaway data folder. Add `-AppleLanguages "(fr)"` to run it in another language. |
| `build/Pillbox.app/Contents/MacOS/Pillbox --render <dir>` | Draws the island, activities, approval, snap zones and some tabs to PNG without a screen. |
| `build/Pillbox.app/Contents/MacOS/Pillbox --usage` | Prints the AI usage scan and how long it took. |
| `build/Pillbox.app/Contents/MacOS/Pillbox --open-tab <tab>` | Opens the notch on a tab and keeps it open (`home`, `timer`, `calendar`, `reminders`, `notifications`, `notes`, `music`, `prompter`, `pulls`, `ai`, `terminal`, `launcher`, `stocks`, `clipboard`, `shelf`). |
| `build/Pillbox.app/Contents/MacOS/Pillbox --mcp` | Runs the MCP server over stdio (what an AI app starts). |
| `swift Resources/make_icon.swift <out.png>` | Renders the 1024 px app icon. |
| `scripts/render_cask.sh VERSION SHA256` | Prints the Homebrew cask of a release (used by the release workflow). |
| `python3 scripts/release.py prepare` | Next version, version bump and changelog from the commit messages. |

To publish a release, see [`docs/RELEASING.md`](docs/RELEASING.md).

</details>

## 🔐 Permissions

Pillbox asks for nothing at launch. **Settings › Permissions** (opened on first launch) shows the state of each one with an **Allow** button that triggers the system prompt, or **Open Settings** once macOS has refused.

| Permission | Used by | Why |
| --- | --- | --- |
| Automation (Spotify, Music) | Music | Read the current track and send transport commands. |
| Calendars | Home, Calendar tab | Show the next event, today's and tomorrow's agenda. |
| Reminders | Reminders tab | List, add and complete reminders. |
| GitHub CLI login (`gh auth login`), or `glab` for GitLab | Pull requests tab | Read your PRs. Nothing is stored by Pillbox. |
| Automation (Notes) | `note` in the palette | Create an Apple Note. |
| Contacts | Reply to a text from its notification | Find the phone number of the sender. |
| Location | Home | Local weather. |
| Camera | Camera mirror | Show the preview. |
| Microphone, Speech Recognition | Prompter (voice following), Dictation | Follow your reading, turn speech into text. Asked only when you first use them; recognition runs on the Mac when it can. |
| Input Monitoring | Keystroke display, double-press Control, activity counter, typing sounds | Observe key presses system-wide (the counter keeps only daily totals). |
| Screen Recording | Window watch, Ask about screen, screen recording, Read QR code | Read the pixels of an area you pick, record the screen, find QR codes. |
| Full Disk Access | Notification mirror, Focus island | Read Notification Center and Do Not Disturb files. |
| Accessibility | Hyper key, keyboard lock, window snapping and drag, clipboard paste | Block keys, move windows, send ⌘V. |
| Audio capture (System Audio Recording) | Live audio spectrum, App volume | Read app audio through a Core Audio process tap. Nothing is recorded. |
| Downloads and Desktop folders | Download and screenshot alerts, screen recording | Notice new files, save recordings to the Desktop. |
| Bluetooth | Bluetooth audio island (opt-in) | Notice AirPods and headphones connecting. |

## 🧱 Technology stack

| Area | Technologies |
| --- | --- |
| Language | Swift 6 (language mode with strict concurrency, Swift Package, no Xcode project) |
| Dependencies | [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm) (MIT) for the terminal tab, [lottie-ios](https://github.com/airbnb/lottie-ios) (Apache 2.0) for the idle animation |
| User interface | SwiftUI (island, tabs, settings), AppKit (borderless panel, hover and drag monitors); the colours, spacing and shared controls come from `Design`, the in-house design system (`Sources/Pillbox/DesignSystem.swift`) |
| Media | AppleScript for Spotify and Music, LRCLIB for lyrics, AVFoundation (camera mirror, typing sounds) |
| Web data | Open-Meteo (weather), Yahoo Finance (quotes), GitHub releases (updates) |
| System | IOKit (battery, keep awake), IOBluetooth, Swift Charts, Mach (CPU and memory), CoreAudio and CoreMediaIO (volume, mic, camera), EventKit, CoreLocation, Network.framework, Accessibility |
| Recognition | Vision (clipboard OCR) |
| Persistence | JSON files in Application Support, `UserDefaults` for settings, the Keychain for secrets |
| Tests | [Swift Testing](https://developer.apple.com/documentation/testing) (`swift test`) for the pure logic, plus the non-interactive `--selftest` |

## 📦 Installation

### Homebrew

```bash
brew install arrows78/pillbox/pillbox
```

Use the full name: Homebrew 7 only loads casks from third-party taps you trust, and naming the tap in the command trusts that cask. If you ran `brew tap arrows78/pillbox` first, run `brew trust --tap arrows78/pillbox` before installing. Update with `brew upgrade --cask pillbox`; `brew uninstall --zap --cask pillbox` also removes its settings. The tap is [`Arrows78/homebrew-pillbox`](https://github.com/Arrows78/homebrew-pillbox).

### Download

Grab `Pillbox-<version>.zip` from the [latest release](https://github.com/Arrows78/Pillbox/releases/latest), unzip it and move **Pillbox.app** to `/Applications`. Releases are universal (Apple Silicon and Intel) and need macOS 14 or later.

> [!WARNING]
> Releases are signed ad hoc, not notarised, so macOS blocks the first launch. Open **System Settings › Privacy & Security** and click **Open Anyway**, or run `xattr -dr com.apple.quarantine /Applications/Pillbox.app`.

On first launch, **Settings › Permissions** opens: grant what you want to use.

### Build from source

You need macOS 14 or later and [Xcode](https://developer.apple.com/xcode/) with its command-line tools.

```bash
git clone git@github.com:Arrows78/Pillbox.git
cd Pillbox
./build.sh        # builds build/Pillbox.app, installs it into /Applications and launches it
```

A local build always ends with the app in `/Applications`, replacing the previous copy (the running one is quit first, and Caps Lock is restored if the Hyper key was on). Use `PILLBOX_NO_INSTALL=1 ./build.sh` to only build `build/Pillbox.app`.

> [!TIP]
> `build.sh` signs with a local identity named `Pillbox Local Signing` when your keychain has one, and falls back to an ad-hoc signature otherwise. An ad-hoc signature changes on every build, so macOS asks for the permissions again after each rebuild. Run `scripts/make_signing_identity.sh` to create that certificate, or set `PILLBOX_SIGN_IDENTITY` to one you already have, to keep them. For distribution you would need an Apple Developer ID and notarisation, which this project does not do.

> [!NOTE]
> `build.sh` uses SwiftPM's native build system so packages are linked statically: the default one would produce a `Lottie.framework` that is not in the app bundle and the packaged app would crash at launch.

## 📂 Project structure

<details>
<summary>Repository layout</summary>

```text
Pillbox/
├── Package.swift             # Swift Package: the app target and the Swift Testing target
├── build.sh                  # Builds and signs build/Pillbox.app, installs it into /Applications
├── install.sh                # Builds, installs into /Applications, relaunches
├── Resources/                # Info.plist, app icon and its generator, en, fr, es and de .lproj
├── scripts/                  # ci.sh, release.py and its tests, l10n tools and table, signing helper, Claude Code hooks
├── packaging/homebrew/       # Cask template for the Homebrew tap
├── docs/                     # Features, releasing guide, release notes, app icon
├── Tests/PillboxTests/       # Swift Testing suites (swift test)
├── .github/workflows/        # CI, prepare-release and release
└── Sources/Pillbox/
    ├── main.swift, AppDelegate.swift      # Entry point, status item and main menu, hover and drag monitors
    ├── NotchModel, NotchPanel, NotchView  # Island state, click-through panel, island views
    ├── IslandQueue, IslandAppearance      # Queue of islands, themes
    ├── IdlePill, PointerHider, Haptics    # Resting pill, hide the pointer, haptics
    ├── CommandPalette, HotKeys, Calculator # Palette, global shortcuts, quick maths
    ├── Settings*.swift                    # Settings window and its panes
    ├── Home/Music/Timer/Notes/Clipboard/Shelf/Launcher/Stocks/AIUsage/Reminders/Notifications/ tabs (…Tab.swift and their services)
    ├── Music, Lyrics, FloatingPlayer, CopyStack   # Now playing, lyrics, floating player, copy stack
    ├── TimerService, Pomodoro, Wellbeing, BreakReminder   # Focus timer, eye breaks, ambient noise, break reminders
    ├── Clipboard, ClipboardImport, Snippets, Notes, Launcher, Shelf, Converter, Annotate
    ├── Stocks, Weather, AIUsage, PullRequests, Updater    # Quotes, weather, AI usage, pull requests, updates (app and Homebrew)
    ├── SystemStats, BatteryLog, Network, DeviceBatteries, Bluetooth, Caffeine, SystemActions
    ├── Audio, AppVolume, SystemEqualizer, Spectrum, TypingSounds
    ├── Brightness, ExternalBrightness, ExtraBrightness, KeyboardBacklight
    ├── Capture, ScreenTools, RegionPicker, AskAboutScreen, CameraMirror, Keychain
    ├── Dictation, Teleprompter, Privacy, Focus, Spaces, CameraGuard
    ├── WindowSnap, WindowDrag, SnapZones, AXWindow, Cleaning, ActivityCounter, Keystrokes
    ├── LocalAPI, MCPServer, DesktopWidgets, MessageReply, CalendarService, ICSFeeds
    ├── Permissions, Localization (localized()), DesignSystem (Design tokens), Store, Defaults, Pasteboard
    └── SelfTest.swift, SelfTest+*.swift   # Behind --selftest
```

</details>

## 🌐 What leaves your Mac

Nothing is sent to the author, there is no telemetry, and no feature needs an account. These are the only network calls:

| Feature | Sent to | What is sent |
| --- | --- | --- |
| Synced lyrics | `lrclib.net` | Artist, title, album and duration of the current track. |
| Spotify artwork | Spotify's image server | A request for the cover of the current track. |
| Weather | `api.open-meteo.com` | Your approximate coordinates (needs Location). |
| Stocks | `query1.finance.yahoo.com` | The symbols of your watchlist. |
| Ask about screen | `api.anthropic.com` | The text recognised in the area you picked and your question, only when you press **Ask** and have saved your own API key. Never the picture. |
| Pull requests, Copilot usage | GitHub or GitLab, through the `gh` and `glab` commands | Nothing from Pillbox: they use their own login. |
| Update checks (opt-in, and *Check for updates…*) | `api.github.com`, `github.com` | A request for the latest release; with **Update**, the release zip and its checksum are downloaded. No identifier is sent. |
| Homebrew check (opt-in) | Homebrew, through `brew outdated` | Nothing from Pillbox. |
| Calendar subscriptions | The `.ics` links you add | A request to each link. |
| Web search, translation, web mini-apps | Your browser (search engines, `translate.google.com`), or a small window you configured | The query or link you chose. |
| Local API and MCP server | `127.0.0.1` only | Off by default, protected by a per-install token. |

Everything else (OCR, clipboard history, usage scans, notifications, calendars, files) stays on the Mac.

## 💾 Local data

| What | Where |
| --- | --- |
| Settings | `UserDefaults` (bundle identifier `dev.labs.pillbox`) |
| Clipboard history and its images | `~/Library/Application Support/Pillbox/clipboard.json` and `Clipboard/` |
| Shelf, notes, launcher, snippets, quick actions, watchlist, focus sessions, calculation history, battery history | `~/Library/Application Support/Pillbox/*.json` |
| Your Anthropic API key (optional) | The macOS Keychain |
| Local API token | The macOS Keychain (`dev.labs.pillbox.devapi`) |

Deleting `~/Library/Application Support/Pillbox` and the preferences resets the app.

## 🗺️ Roadmap

Not done yet, or not verifiable without hardware or accounts:

- **Phone islands**: answering calls from the island (replying to a text from its notification already works).
- **Song identification**: ShazamKit refuses a self-signed build (error 202, "Missing entitlements": it needs an App ID with the ShazamKit service).
- **Widgets**: lock-screen and WidgetKit widgets (they need an Xcode project).
- **Distribution**: notarised releases, and a native review of the Spanish and German texts.
- **Smaller ones**: in-app translation (Apple's Translation framework; `tr` opens your browser for now), importing more clipboard managers' history (Maccy and Alfred work), knock to control.

Face Unlock is deliberately left out: it would mean storing your password to type it at the lock screen.

## 🙌 Contributing

Issues and pull requests are welcome.

1. Fork the repository and create a branch.
2. Make your change; extend the self-test in `Sources/Pillbox/SelfTest.swift` for anything testable without a screen, and add French, Spanish and German strings for new texts (`scripts/check_l10n.py` fails without them).
3. Run the checks:

   ```bash
   ./scripts/ci.sh
   ```

4. Commit using [Conventional Commits](https://www.conventionalcommits.org/): the type decides the version bump and the changelog entry ([`docs/RELEASING.md`](docs/RELEASING.md)), and CI checks it on pull requests.
5. Push the branch and open a pull request. Keep pull requests focused and describe user-facing behaviour changes.

See the [changelog](CHANGELOG.md) for what changed in each version.

## ©️ License

Pillbox is released under the [MIT License](LICENSE).

Copyright © Thomas Jost.

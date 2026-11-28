# Pillbox features

The full list of what Pillbox does. The [README](../README.md) has the short version. Features marked *opt-in* or *off by default* are switched on in **Settings**.

- [Island](#island)
- [Music](#music)
- [Timer](#timer)
- [Clipboard](#clipboard)
- [Shelf and apps](#shelf-and-apps)
- [Calendar and reminders](#calendar-and-reminders)
- [Stocks and weather](#stocks-and-weather)
- [AI tools](#ai-tools)
- [Screen tools](#screen-tools)
- [Volume, display and audio](#volume-display-and-audio)
- [System and battery](#system-and-battery)
- [Focus and wellbeing](#focus-and-wellbeing)
- [Windows and input](#windows-and-input)
- [Menu bar and desktop](#menu-bar-and-desktop)
- [Updates and data](#updates-and-data)
- [Command palette](#command-palette)
- [For AI apps (MCP server)](#for-ai-apps-mcp-server)
- [Developer API](#developer-api)

## Island

- **Hover to open**, auto-close when the pointer leaves, adjustable delay. A flick to the top edge counts.
- **Tabs**: Home, Timer, Calendar, Reminders, Notifications, Notes, Music, Prompter, Pull requests, AI usage, Terminal, Launcher, Stocks, Clipboard, Shelf. Settings › Tabs and menu bar hides and reorders them (Home always stays first). Switch with ⌘1–9 (the first nine visible tabs, in your order) or a two-finger swipe. The selected tab shows its name; tabs that do not fit go behind a **…** menu.
- **Live wings** on the collapsed pill: album art and equalizer, running timer, keep-awake countdown, microphone and camera dots, a pinned stock.
- **Activity islands**: short messages in place of the pill, with an optional action button.
- **Several islands in a row**: when events pile up (a download, a build, a notification…) they wait their turn instead of replacing each other, an update of the island on screen (a volume bar) replaces it in place, and the backlog is capped.
- **Quiet hours**: between two hours you choose, islands that are not urgent wait. Urgent ones (low battery, a call, a verification code) still show.
- **Any Mac**: virtual pill with an adjustable width when there is no hardware notch.
- **Display options**: choose which display hosts the island, and hide it in full screen or while the screen is mirrored (projector, TV).
- **Hide the notch**: an option that paints the top strip black behind the menu bar, so the notch blends into it.
- **Hide from capture**: asks screenshot and screen-sharing tools to leave the island out (some apps may still capture it).
- **Themes**: black, graphite, translucent glass or accent for the open panel. The collapsed pill stays black so it melts into the notch.
- **Panel size**: a slider in Settings scales the open panel from 80 to 130 %.
- **Gestures on the pill**: double and triple clicks run an action you choose (play / pause, keep awake, palette, clipboard, shelf, settings), and a right click opens a menu with **Quit Pillbox**, which also works without a menu bar icon.
- **Double-press Control** (opt-in) opens the notch on any Mac.
- **Mini player on hover** (opt-in): hovering the pill during playback opens the Music tab.
- **Idle animation**: choose your own Lottie JSON for the pill (Settings › Island), and optionally an idle clock or other resting wings.
- **Haptics** (opt-in): a light trackpad tap when the island opens or closes.
- **Swipe the resting pill to change desktop** (opt-in) and a **desktop name island** (opt-in): switching Spaces briefly shows *Desktop 3*, or the app's name in a full-screen space (private CGS API: silently absent where unavailable).
- **Languages**: English, French, Spanish and German, following the macOS language. Dates, weekdays and relative times follow it too. The Spanish and German texts are machine translations that no native speaker has reviewed yet.
- **VoiceOver**: icon-only controls carry labels and the toggles announce their state.

## Music

- **Spotify and Apple Music**: title, artist, artwork, seek, previous / play / next.
- **Synced lyrics** from LRCLIB, the current line shown under the title.
- **Floating player**: a small always-on-top player in four sizes (right-click to choose), with a swipe on the cover to skip tracks. **Full-screen lyrics** show the current line big and its neighbours dimmed; Esc or a click closes them. Both are in the palette.
- **Shuffle and repeat** for both players (state read back from the app), and a **favourite** heart for Apple Music.
- **Browser music** (opt-in): shows the music or video playing in a browser tab on the Music tab. It asks the browser for its tab.
- **Video speed**: 1×, 1.5× and 2× from the palette for the video in the front browser tab (the browser must allow JavaScript from Apple Events).
- **Live audio spectrum** (opt-in): the pill's equalizer follows real system audio through a Core Audio process tap (macOS 14.4+, asks for audio capture).
- **System equalizer** (opt-in): a three-band bass / mid / treble equalizer for the whole system output (macOS 14.2+).
- **Sound output switcher**: the speaker menu in the island header (and the palette) changes the output device in one tap.

## Timer

- **Focus, break, countdown and stopwatch**, all wall-clock based so they never drift. One-click presets: 15, 25, 45 and 60 minutes for focus, 5, 10 and 15 for breaks, 1, 3, 5, 10 and 30 for countdowns.
- **Chaining** focus into break, named timers, repeat, daily streak and a 7-day chart. An optional pomodoro cycle makes every n-th break a long one.
- **Block distracting apps** (opt-in, Settings › Alerts): while a Focus timer runs, the apps you pick are hidden as soon as they launch or come to the front, with an island that offers **Allow 5 min**. Breaks, countdowns and the stopwatch never block.
- **Ambient noise** (opt-in) while focusing, and a choice of end-of-timer sound.
- **Timer mascots**: pick an emoji companion for the timer (the plant grows as the session goes on).

## Clipboard

- **History** with pins, search and a cap of 60 unpinned items that never drops pinned ones.
- **Smart cards** for links, hex colours and emails, with character and word counts for long text.
- **OCR** (Vision) of copied images, so search finds words inside screenshots.
- **Double-click to paste** into the front app. Concealed items from password managers are skipped, and copied secrets (an API key, a card number) can leave the history after a delay you choose.
- **Snippets**: reusable text, pasted from the Snippets view or by name from the command palette.
- **Copy stack** (opt-in): copy several things in a row and paste them back in order with `⌃⌥V` (needs Accessibility to type the paste).
- **Import** the text history of Maccy or Alfred (read-only: their files are never changed).

## Shelf and apps

- **File shelf**: drop files on the notch, or drag a file toward it, or shake it, and the shelf opens. Drag items back out later. Items survive relaunches, and can expire after a number of days you choose.
- **Shelf actions**: AirDrop, zip and unzip (native `ditto`, archives expand into a new folder and nothing is overwritten), reveal in Finder.
- **Annotate** an image on the shelf (button or right click): arrows, rectangles, pen, text and a pixelate box to hide personal details, six colours and undo. **Save** writes a copy next to the original (`name annotated.png`, the original is never touched) and stages it on the shelf; **Copy** puts it on the clipboard.
- **Convert** (offline, system frameworks): images between PNG, JPEG, HEIC, TIFF and PDF, background removal (Vision); video to MP4, HEVC or audio only; audio to AAC, WAV or AIFF.
- **Screenshots**: a new screenshot (wherever macOS saves them) becomes an island and is staged on the shelf, ready to drag into any app.
- **Quick actions and web mini-apps**: in **Settings › Quick actions**, add a shell command (run with a 15 s limit and a result island), a link (web and mail only) or a web mini-app that opens in its own small window. They live in the Launcher's **Actions** view and in the palette.
- **Launcher**: pin apps and reorder by dragging, or switch to **Shortcuts** for a one-tap grid of your Apple Shortcuts (run through the system `shortcuts` command, with a result island).
- **Notes**: a quick checklist that stays in the pill.
- **Terminal**: a real xterm-compatible login shell in its own tab ([SwiftTerm](https://github.com/migueldeicaza/SwiftTerm)). It keeps running when you switch tabs and restarts if you exit it.

## Calendar and reminders

- **Calendar** tab: today's and tomorrow's events with their calendar colour, past ones dimmed, and a **Join** button when the event holds a Zoom, Meet, Teams, Webex, Whereby or FaceTime link. Calendar subscriptions (`.ics` links) can be added next to your system calendars.
- **Meeting alert** (opt-in): an island 5, 10 or 15 minutes before a timed event.
- **Apple Reminders** tab: open reminders sorted by due date (overdue in red), tick to complete, and add one from a single line: `call mum tomorrow at 9am` becomes the title *call mum* with a due date and an alert. It syncs through iCloud like the Reminders app.

## Stocks and weather

- **Watchlist** with day sparklines and pre-market, open, after-hours and closed states (Yahoo Finance).
- **Price alerts** at ±2 % or ±5 % of the current price, and one symbol pinned to the collapsed pill.
- **Weather** on Home from Open-Meteo, using your location (Celsius or Fahrenheit following your region), with an optional **rain island** when rain is likely in the next hours.

## AI tools

- **AI usage**: tokens for the last 5 hours, today and 7 days, read from the local logs of **Claude Code** (`~/.claude/projects`), **Codex** (`~/.codex/sessions`), **Gemini CLI**, **OpenCode** and **Cursor** (edits instead of tokens). **Copilot** (requests, opt-in) is read through `gh api`. You choose which ones the tab shows and in what order. For Codex the limit window the CLI reports (percent used, reset time) is shown too. Cache reads are not counted.
- **Limit alert** (opt-in): a warning island when a reported limit window reaches 70, 80 or 90 %, once per window. It uses the limit Codex reports; Claude Code logs carry no limit, so only its token counts are shown.
- **Pull requests**: your open PRs and the ones waiting for your review, with their checks and review state, through the GitHub CLI (`gh`) and its existing login. GitLab merge requests (opt-in, including a self-hosted server) come through `glab`. Pillbox stores no token. Click one to open it.
- **Long commands**: **Settings › Developer API › Copy zsh hook** gives an opt-in `preexec` / `precmd` snippet that shows an island when a command ran for 15 seconds or more.
- **Builds**: a stopwatch on the pill while `xcodebuild` or `swift build` runs, and its duration when it ends (no error count).
- **Agent approvals**: when Claude Code is about to run a tool, an Allow / Deny island appears and your answer goes back through a `PreToolUse` hook. *Ask in terminal*, or two minutes without an answer, hands the decision back to Claude Code's normal prompt. Enable the local API, then **Settings › Developer API › Copy Claude Code approval hook** and paste the result into `~/.claude/settings.json`. Other agents can ask too (`POST /approve?agent=<name>`, see `scripts/agent-approval-hook.sh`).
- **Turn summary**: see [For AI apps](#for-ai-apps-mcp-server).
- **Verification codes**: an island with the code when a notification carries one (on by default, needs Full Disk Access).

## Screen tools

- **Colour eyedropper** (HEX copied) and **area screenshot** to the clipboard.
- **Ask about screen**: pick an area, read its text on device (Vision), then copy it, search it, translate it, open its links, or ask a question with your own Anthropic API key stored in the Keychain. Only the recognised text is sent, never the picture.
- **Read QR code on screen** (palette): finds QR codes and barcodes on every display with Vision, on device, and shows the content in an island with **Open link** for web links or **Copy** for anything else.
- **Screen recording**: record the display under the pointer or an area you pick, from the palette. The pill shows a red dot and the elapsed time; stop from the pill's right-click menu, the button in the open panel or the palette. The movie (H.264 .mov, no sound) lands on the Desktop and on the shelf, and Pillbox's own windows are left out of it.
- **Window watch**: watch a part of the screen (a percentage, a build status, a price) and get an island when its text changes. Needs Screen Recording.
- **Camera mirror**: a local preview under the notch. Nothing is recorded.
- **Teleprompter**: the **Prompter** tab keeps a list of scripts, with Slow / Normal / Fast / Sprint speeds and **Start**, which shows the script scrolling under the webcam (`Open teleprompter` in the palette too). Turn on the microphone switch and it **follows your voice** instead, with on-device speech recognition. The panel is excluded from screen sharing and recordings, so only you see it.
- **Dictation** (opt-in, Settings › Shortcuts): `⌃⌥D` starts listening, the pill shows a microphone with the live level and your words, `⌃⌥D` again or Escape pastes the text in the front app and copies it (just copies without Accessibility), ✕ throws it away. `Dictate` in the palette too. Recognition runs on the Mac when it can.
- **Keystrokes** (off by default): shows the shortcuts you press, or everything you type if you turn *Shortcuts only* off. Never shown while macOS secure input is on (password fields), never stored.

## Volume, display and audio

- **Volume and brightness style**: bar in the island, a slim **edge bar** on the right of the screen, or a circle. **Brightness island** for the built-in display (private DisplayServices API: silently absent where unavailable).
- **External display brightness**: up and down from the palette over DDC/CI (Apple silicon, when an external display is connected).
- **Extra brightness** (opt-in): lifts XDR and HDR screens above standard white. It switches off on its own in Low Power Mode, on a low battery or when the Mac runs hot.
- **Keyboard backlight**: up, down and off from the palette, plus an island (private CoreBrightness client: silently absent on Macs without a backlit keyboard).
- **App volume** (macOS 14.4+): the Music tab (slider button, or "App volume" in the palette) lists the apps playing sound, with a volume bar and a mute button each. Muting uses a Core Audio process tap; a lower volume taps the app and plays it back at that level through a private aggregate device. Nothing runs while every app is at 100 %, settings last until quit, and changing the output device rebuilds the taps. Asks for audio capture.
- **Mic mute**: one switch mutes the input device itself, so every call app goes silent.
- **Volume** island with a level bar, **Caps Lock** island.
- **Typing sounds** (opt-in): a mechanical-keyboard click on every key press, made from synthesised samples. Needs Input Monitoring; nothing about which key is pressed is kept.

## System and battery

- **Home**: clock, weather, next calendar event, CPU, memory and battery gauges, live network speed with a 10-minute sparkline, the battery of your Magic Mouse, Keyboard and Trackpad, and your AirPods and other Bluetooth accessories (per bud and case).
- **Battery**: plugged in, unplugged, charged at a level you choose (80–100 %), low battery.
- **Battery history**: tap the battery gauge on Home for the last 24 hours of charge (sampled every 5 minutes, 48 hours kept), with charging periods, time remaining, maximum capacity and cycle count. Time remaining also shows under the gauge on battery.
- **Fast drain** (opt-in): an island when the level falls faster than 3, 5 or 8 % in 10 minutes on battery.
- **Bluetooth audio** (opt-in): an island when AirPods or headphones connect, with the battery of each bud and the case when macOS reports it, and when they disconnect. Asks for Bluetooth access when turned on. A paired device that is not connected can be connected from the island.
- **Keep awake**: indefinite, 30 min, 1 h, 2 h or until 6 pm (right-click the Awake button on Home).
- **Downloads**: the pill shows the size of a download in progress (partial files and Safari's `.download` folders), then an island with a Reveal button when it lands in Downloads, whatever the browser.
- **Drives**: an island with a one-tap **Eject** when a removable drive is plugged in, then *Safe to disconnect*.
- **Notifications**: a **notification mirror** tab and a **Focus mode island**, both reading system files (**Full Disk Access**, everything stays on the Mac). An opt-in setting also shows each new notification as an island. Replying to a text from its notification goes through Messages (asks for Contacts to find the sender).
- **Call island**: while Zoom, Teams, FaceTime, WhatsApp, Slack, Discord or Skype is open and the microphone is live, the pill shows the call and its duration.
- **Privacy indicator**: dots on the pill while any app uses the microphone or the camera.
- **Camera island** (opt-in): an island the moment an app turns the camera on. macOS does not say which app it is, so the app in front is named as the likely one. Pillbox's own mirror never triggers it.
- **Activity counter** (off by default, Settings › Alerts): counts clicks, keystrokes and how far the mouse travels (converted to metres from each screen's physical size), per day, with a 7-day bar chart. Only daily totals are kept, on the Mac, for 7 days, never which keys. `Activity today` in the palette shows today's figures. Needs Input Monitoring.

## Focus and wellbeing

- **Break reminder** (opt-in): after 20, 30, 45 or 60 minutes of activity, one minute without input counts as a break.
- **Eye breaks** (opt-in): every 20 minutes, a nudge to look at something 20 feet away for 20 seconds, counted down on the island.
- **Cleaning**: lock the keyboard for 60 s (⌘⎋ unlocks) or black out the displays.
- **Hide the pointer** (opt-in): after a few seconds without movement, in every app (films, presentations); any movement brings it back (private CGS API: stays off where unavailable).

## Windows and input

- **Snap zones** (opt-in): drag a window to the notch and eight zones appear (four halves, left and right thirds, centre and full screen); release over one to snap. A real file drag is told apart from a window drag through the drag pasteboard's change count.
- **Window snapping**: the same eight placements from the command palette.
- **Window drag** (opt-in): hold ⌃⌥ and drag to move the window under the pointer, add ⇧ to resize it. Needs Accessibility.
- **Hyper key** (opt-in): Caps Lock becomes ⌃⌥⇧⌘, and a quick press sends Escape. It remaps Caps Lock to F18 with `hidutil` and an event tap adds the modifiers; the remap is undone when Pillbox quits and never survives a reboot.

## Menu bar and desktop

- **Menu bar**: hide icons behind a divider (⌘-drag them to its left), show the next calendar event with a countdown, and pop Timer, Stocks, AI usage, Reminders, Notes or Clipboard out as their own menu bar icons with a popover.
- **Desktop widgets** (opt-in): clock, world clocks, weather and now playing, draggable, sitting under your windows.

## Updates and data

- **Updates** (opt-in): a daily check of GitHub releases (and an optional beta channel) with an **Update** button that downloads the zip, verifies its SHA-256, swaps the app in and relaunches. *Check for updates…* in Settings only offers the release page. A daily **Homebrew** check (`brew outdated`) offers to upgrade in the Terminal tab.
- **Backup**: export, import and reset your settings, and back up the data in Application Support (notes, clipboard history, shelf, snippets, quick actions) as one zip. The local API switch and token and the Keychain items are left out.

## Command palette

`⌃⌥K` opens it from anywhere. Type `event dinner tomorrow 8pm` (or `ev`) to add a calendar event (one hour, default calendar) or `note buy milk` (or `n`) to save an Apple Note. Otherwise: jump to a tab, toggle keep awake, start a timer, pick a colour, switch the sound output, run a Shortcut, search the clipboard and paste, convert units, or type a calculation. It keeps your last ten results and lists them when it is empty; pick one to copy it again. You can give commands short aliases in Settings (`mute` finds *Mute microphone*).

Anything else becomes a **web search** with your default engine (Google, DuckDuckGo, Bing, Brave, Ecosia, YouTube, Wikipedia, GitHub or Apple Maps, set in Settings). Start with a bang to pick one:

| Bang | Engine |
| --- | --- |
| `g` | Google |
| `ddg` | DuckDuckGo |
| `b` | Bing |
| `br` | Brave Search |
| `e` | Ecosia |
| `yt` | YouTube |
| `w` | Wikipedia |
| `gh` | GitHub |
| `map` | Apple Maps |
| `tr` | Translate into your language (Google Translate, in your browser) |

For example `yt lofi`, `gh swiftterm`, `w notch`, `tr good morning`.

## For AI apps (MCP server)

- **MCP server**: `Pillbox --mcp` speaks the Model Context Protocol over stdio. The tools are `start_timer`, `stop_timer`, `music_control` (play / pause, next, previous), `add_to_shelf`, `show_notification` and `keep_awake`. **Settings › Developer API › Copy MCP configuration** gives the JSON to paste into the app. Every call goes through the local API, so it works only while that switch is on. Arguments are validated (timers 1 to 180 minutes, keep awake 1 to 1440 minutes, files must exist, titles up to 120 characters) and an unknown tool is refused.
- **Turn summary**: a Claude Code `Stop` hook (**Copy Claude Code turn-summary hook**) shows how many tokens the turn that just ended used, cache reads excluded. The API only reads transcripts under `~/.claude`.

## Developer API

Off by default. When enabled in **Settings**, scripts and CI can show a message in the notch:

```bash
curl -X POST http://127.0.0.1:9998/notify \
  -H "Authorization: Bearer <token>" \
  -d '{"title":"Build done","message":"main passed","symbol":"hammer.fill","duration":4}'
```

- `POST /notify` shows a message. Titles are limited to 120 characters (longer ones get a 400), messages are cut at 500, durations are clamped to 1–10 seconds.
- `POST /approve` takes a Claude Code hook payload and answers with its decision (see AI tools). Add `?agent=<name>` for any other agent: the island names it and the answer is `{"decision":"allow|deny|ask","reason":...}`.
- `POST /action` runs one of the MCP tool calls above.
- `POST /turn` takes a Claude Code `Stop` hook payload.
- Requests may arrive in several TCP segments: the API reads up to `Content-Length`.
- It listens on `127.0.0.1` only. The token is generated per install and kept in the Keychain (**Settings › Developer API › Copy example request**); it can be regenerated.

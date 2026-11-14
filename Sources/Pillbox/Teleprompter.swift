import Foundation
import AppKit
import SwiftUI

/// A script that scrolls under the webcam. The panel is excluded from screen sharing, so only you see it.
@MainActor
final class Teleprompter: ObservableObject {
    static let shared = Teleprompter()
    /// The text on the panel is the library's current script (see `PrompterStore`), so an edit here is an edit there.
    var script: String {
        get { PrompterStore.shared.current?.text ?? "" }
        set { PrompterStore.shared.setText(newValue) }
    }
    @Published var speed: Double { didSet { UserDefaults.standard.set(speed, forKey: "teleSpeed") } }
    @Published private(set) var offset: CGFloat = 0
    @Published private(set) var running = false
    @Published var editing = false
    @Published var voice: Bool { didSet { UserDefaults.standard.set(voice, forKey: "teleVoice") } }
    private let follower = VoiceFollower()
    /// Measured from the laid-out text; internal so the self-test can give it a height.
    var textHeight: CGFloat = 0
    private var timer: Timer?
    private var panel: NSPanel?
    /// Counts the microphone requests, so only the newest one can start the follower.
    private var accessRequest = 0

    /// The script is laid out 404 points wide: the panel's 460, less 16 on each side and 24 for the text's inset.
    static let textWidth: CGFloat = 404
    static let panelWidth: CGFloat = 460
    static let panelHeight: CGFloat = 230

    init() {
        speed = UserDefaults.standard.double(forKey: "teleSpeed").nonZero ?? 30
        voice = UserDefaults.standard.bool(forKey: "teleVoice")
        editing = script.isEmpty
    }

    /// Starts the library's current script from the top, scrolling by itself or following your voice.
    func begin() {
        if running { toggle() }
        editing = false; restart()
        show()
        toggle()
    }

    /// Moves the text up by `speed` points per second, between the start and the end of the script; stops at the end.
    func tick(_ dt: Double) {
        offset = min(max(0, offset + CGFloat(speed * dt)), textHeight)
        if offset >= textHeight, running { toggle() }
    }

    func toggle() {
        running.toggle()
        timer?.invalidate(); follower.stop()
        guard running else { return }
        textHeight = Self.measure(script, width: Self.textWidth)
        if offset >= textHeight { offset = 0 }   // Play at the end starts again from the top
        if voice {
            accessRequest += 1
            let request = accessRequest   // a pause and a resume while the answer is pending leave only the newest request live
            VoiceFollower.requestAccess { [weak self] ok in
                guard let self, self.running, request == self.accessRequest else { return }
                guard ok else { self.voice = false; self.running = false; self.notice(localized("Voice follow needs speech recognition access")); return }
                let started = self.follower.start(script: self.script) { [weak self] fraction in
                    MainActor.assumeIsolated { self?.offset = max(0, CGFloat(fraction) * (self?.textHeight ?? 0)) }
                }
                if !started { self.voice = false; self.running = false; self.notice(localized("Voice follow could not start listening")); return }
                self.follower.onEnded = { [weak self] in MainActor.assumeIsolated {
                    guard let self, self.voice else { return }
                    self.voice = false; self.running = false; self.notice(localized("Voice follow could not start listening"))
                } }
            }
        } else {
            timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.tick(1.0 / 30) } }
        }
    }

    /// Says in the island why voice following stopped.
    private func notice(_ message: String) {
        NotchModel.shared.show(Activity(symbol: "mic.slash.fill", title: message, tint: Status.caution))
    }

    func restart() { offset = 0 }

    /// Whether the controls show. While the script runs and the pointer is away they step aside, so the text gets their height;
    /// while editing, paused or under the pointer they are there.
    nonisolated static func controlsVisible(running: Bool, hovering: Bool, editing: Bool) -> Bool { editing || !running || hovering }

    static func measure(_ text: String, width: CGFloat) -> CGFloat {
        let font = NSFont.systemFont(ofSize: 22, weight: .semibold)
        return ceil((text as NSString).boundingRect(with: NSSize(width: width, height: .greatestFiniteMagnitude), options: .usesLineFragmentOrigin, attributes: [.font: font]).height)
    }

    func show() {
        NotchModel.shared.collapse()
        let size = NSSize(width: Self.panelWidth, height: Self.panelHeight)
        let p = panel ?? {
            let p = NotchPanel(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.styleAsOverlay(level: .mainMenu + 2)
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            p.sharingType = .none
            p.contentView = NSHostingView(rootView: TeleprompterView())
            panel = p; return p
        }()
        if let sc = NotchModel.shared.geometry.screen ?? NSScreen.main {
            p.setFrameOrigin(NSPoint(x: sc.frame.midX - size.width / 2, y: sc.frame.maxY - NotchModel.shared.geometry.height - size.height - 6))
        }
        p.orderFrontRegardless()
    }

    func close() { if running { toggle() }; follower.stop(); panel?.orderOut(nil) }
}

struct TeleprompterView: View {
    @ObservedObject var tele = Teleprompter.shared
    @ObservedObject var store = PrompterStore.shared
    @State private var hovering = false

    var body: some View {
        let controls = Teleprompter.controlsVisible(running: tele.running, hovering: hovering, editing: tele.editing)
        VStack(spacing: Design.Space.s) {
            if tele.editing {
                TextEditor(text: Binding(get: { store.current?.text ?? "" }, set: { store.setText($0) })).font(Design.text(.subtitle)).scrollContentBackground(.hidden)
                    .padding(Design.Space.xs).background(Fill.base, in: RoundedRectangle(cornerRadius: Design.rowRadius))
            } else {
                GeometryReader { g in
                    Text(verbatim: tele.script).font(Design.text(.titleLarge, weight: .semibold)).multilineTextAlignment(.center)
                        .frame(width: g.size.width - 24, alignment: .top)
                        .offset(x: Design.Space.m, y: Design.Size.s40 - tele.offset)
                        .frame(width: g.size.width, height: g.size.height, alignment: .topLeading).clipped()
                        // What has been read fades above the reading line, so the line being read is the one that stands out.
                        .mask(LinearGradient(stops: [.init(color: Scrim.solid.opacity(Level.wash), location: 0), .init(color: Scrim.solid.opacity(Level.mid), location: 0.12), .init(color: Scrim.solid, location: 0.22)], startPoint: .top, endPoint: .bottom))
                        // The reading line is marked at the edges, not by a bar across the text, which struck through the words it passed.
                        .overlay(alignment: .top) {
                            HStack {
                                Image(systemName: "arrowtriangle.right.fill"); Spacer(); Image(systemName: "arrowtriangle.left.fill")
                            }.font(Design.icon(.xs)).foregroundStyle(Status.caution).offset(y: Design.Size.s32 + Design.Space.hairline).accessibilityHidden(true)
                        }
                        .overlay {
                            if !tele.running {
                                Label("Click to resume", systemImage: "play.fill").font(Design.labelStrong)
                                    .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).background(Scrim.backdrop, in: Capsule())
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { tele.toggle() }
                }
                .accessibilityAddTraits(.isButton).accessibilityLabel(LocalizedStringKey(tele.running ? "Pause" : "Play"))
            }
            if controls { HStack(spacing: Design.Space.m) {
                Button { tele.editing.toggle() } label: { Image(systemName: tele.editing ? "checkmark" : "pencil") }.accessibilityLabel(LocalizedStringKey(tele.editing ? "Done editing" : "Edit script"))
                if !tele.editing {
                    Button { tele.restart() } label: { Image(systemName: "backward.end.fill") }.accessibilityLabel("Restart")
                    Button { tele.toggle() } label: { Image(systemName: tele.running ? "pause.fill" : "play.fill") }.accessibilityLabel(LocalizedStringKey(tele.running ? "Pause" : "Play"))
                    Image(systemName: "tortoise.fill").font(Design.caption)
                    Slider(value: $tele.speed, in: 10...120).frame(width: Design.Size.s112)
                    Image(systemName: "hare.fill").font(Design.caption)
                }
                Spacer()
                Button { tele.close() } label: { Image(systemName: "xmark") }.accessibilityLabel("Close")
            }.buttonStyle(.plain).font(Design.title).transition(.opacity) }
        }
        .animation(Motion.standard, value: controls)
        .onHover { hovering = $0 }
        .foregroundStyle(Ink.full)
        .padding(.horizontal, Design.Space.l).padding(.top, Design.Space.m).padding(.bottom, Design.Space.s)
        .frame(width: Teleprompter.panelWidth, height: Teleprompter.panelHeight)
        .background(UnevenRoundedRectangle(bottomLeadingRadius: Design.shellRadius, bottomTrailingRadius: Design.shellRadius).fill(.black))
        .environment(\.colorScheme, .dark)
    }
}

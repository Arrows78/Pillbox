import SwiftUI
import AVFoundation
import Speech

struct PrompterScript: Codable, Identifiable, Equatable {
    var id = UUID()
    var text = ""
    var title: String {
        let first = text.split(whereSeparator: \.isNewline).first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? ""
        return first.isEmpty ? localized("Untitled script") : first
    }
}

enum PrompterSpeed: CaseIterable {
    case slow, normal, fast, sprint
    var title: String {
        switch self {
        case .slow: localized("Slow")
        case .normal: localized("Normal")
        case .fast: localized("Fast")
        case .sprint: localized("Sprint")
        }
    }
    /// Points per second.
    var points: Double {
        switch self {
        case .slow: 15
        case .normal: 30
        case .fast: 55
        case .sprint: 90
        }
    }
    static func nearest(_ speed: Double) -> PrompterSpeed { allCases.min { abs($0.points - speed) < abs($1.points - speed) }! }
}

/// Word matching for the voice-following mode, kept free of audio so the self-test can run it.
enum PrompterText {
    static func normalize(_ s: String) -> String { s.lowercased().filter { $0.isLetter || $0.isNumber } }

    /// The script's words with the character offset each one starts at.
    static func words(_ script: String) -> [(word: String, start: Int)] {
        var out: [(String, Int)] = []
        var i = script.startIndex
        var offset = 0   // character offset of `i`, counted as it moves (measuring from the start each time is quadratic)
        while i < script.endIndex {
            while i < script.endIndex, script[i].isWhitespace { i = script.index(after: i); offset += 1 }
            let start = i, startOffset = offset
            while i < script.endIndex, !script[i].isWhitespace { i = script.index(after: i); offset += 1 }
            if start < i {
                let w = normalize(String(script[start..<i]))
                if !w.isEmpty { out.append((w, startOffset)) }
            }
        }
        return out
    }

    /// Index of the next word to read, given the words just heard. Looks a few words back and a bit ahead of
    /// `from` for the last (up to three) heard words and keeps the closest match; stays put when nothing matches.
    static func advance(_ script: [String], from: Int, heard: [String]) -> Int {
        let tail = Array(heard.map(normalize).filter { !$0.isEmpty }.suffix(3))
        guard !tail.isEmpty, !script.isEmpty else { return from }
        for k in stride(from: tail.count, through: 1, by: -1) where script.count >= k {
            let want = Array(tail.suffix(k))
            var best: Int?
            let lowest = max(0, from - 3), highest = min(script.count - k, from + 40)
            guard lowest <= highest else { continue }
            for s in lowest...highest {
                if Array(script[s..<s + k]) == want, best.map({ abs(s - from) < abs($0 - from) }) ?? true { best = s }
            }
            if let b = best { return b + k }
        }
        return from
    }
}

/// Listens to the microphone and moves the teleprompter to where you are reading.
@MainActor
final class VoiceFollower {
    private let listener = SpeechListener()
    /// Called when the listener stops on its own (for example it could not restart), so the caller can turn voice off.
    var onEnded: (() -> Void)?
    private var words: [String] = []
    private var starts: [Int] = []
    private var total = 1
    private var position = 0
    private var onMove: ((Double) -> Void)?

    static func requestAccess(_ done: @escaping @MainActor (Bool) -> Void) { SpeechListener.requestAccess(done) }

    /// `onMove` receives the read fraction of the script, 0...1.
    func start(script: String, onMove: @escaping (Double) -> Void) -> Bool {
        let parsed = PrompterText.words(script)
        words = parsed.map(\.word); starts = parsed.map(\.start); total = max(script.count, 1); position = 0
        self.onMove = onMove
        // Each new recognition request starts from the words heard so far, so `position` carries over.
        return listener.start(onStopped: { [weak self] in self?.onEnded?() }) { [weak self] heard, _, _ in if !heard.isEmpty { self?.consume(heard) } }
    }

    private func consume(_ heard: [String]) {
        let next = PrompterText.advance(words, from: position, heard: heard)
        guard next != position else { return }
        position = next
        let i = min(next, starts.count - 1)
        onMove?(starts.isEmpty ? 0 : Double(starts[i]) / Double(total))
    }

    func stop() { listener.stop() }
}

@MainActor
final class PrompterStore: ObservableObject {
    static let shared = PrompterStore()
    @Published var scripts: [PrompterScript] = Store.load("prompter.json", as: [PrompterScript].self) ?? []
    @Published var selected: UUID?

    init() {
        // The single script the panel kept before the library existed: moved in once, then its key is cleared so it cannot come back.
        if scripts.isEmpty, let old = UserDefaults.standard.string(forKey: "teleScript"), !old.isEmpty { scripts = [PrompterScript(text: old)]; save() }
        UserDefaults.standard.removeObject(forKey: "teleScript")
        selected = scripts.first?.id
    }

    var current: PrompterScript? { scripts.first { $0.id == selected } }

    func add() { let s = PrompterScript(); scripts.insert(s, at: 0); selected = s.id; save() }
    func remove(_ s: PrompterScript) {
        scripts.removeAll { $0.id == s.id }
        if selected == s.id { selected = scripts.first?.id }
        save()
    }
    func setText(_ text: String) {
        guard let i = scripts.firstIndex(where: { $0.id == selected }) else { return }
        scripts[i].text = text; save()
    }
    func save() { Store.save(scripts, "prompter.json") }
}

struct PrompterTab: View {
    @ObservedObject var store = PrompterStore.shared
    @ObservedObject var tele = Teleprompter.shared

    var body: some View {
        HStack(alignment: .top, spacing: Design.Space.m) {
            VStack(alignment: .leading, spacing: Design.Space.xs) {
                HStack {
                    SectionHeader("Scripts")
                    Spacer()
                    Button { store.add() } label: { Image(systemName: "plus") }.buttonStyle(.plain).accessibilityLabel("New script")
                }
                ScrollView {
                    VStack(spacing: Design.Space.hairline) {
                        ForEach(store.scripts) { s in
                            Button { store.selected = s.id } label: {
                                ListRow(title: s.title, selected: store.selected == s.id, accent: Tab.prompter.tint) {
                                    Image(systemName: "doc.text.fill").font(Design.caption)
                                } trailing: { EmptyView() }
                            }
                            .buttonStyle(.plain)
                            .contextMenu { Button("Delete", role: .destructive) { store.remove(s) } }
                        }
                    }
                }
            }
            .frame(width: Design.Size.narrow)

            VStack(spacing: Design.Space.s) {
                if store.current != nil {
                    TextEditor(text: Binding(get: { store.current?.text ?? "" }, set: { store.setText($0) }))
                        .font(Design.text(.subtitle)).scrollContentBackground(.hidden)
                        .padding(Design.Space.xs).background(Fill.base, in: RoundedRectangle(cornerRadius: Design.tileRadius, style: .continuous))
                } else {
                    VStack(spacing: Design.Space.xs) {
                        Image(systemName: "text.alignleft").font(Design.icon(.large)).foregroundStyle(Ink.faint)
                        Text("No script yet").foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                HStack(spacing: Design.Space.s) {
                    HStack(spacing: Design.Space.none) {
                        ForEach(PrompterSpeed.allCases, id: \.self) { sp in
                            let on = PrompterSpeed.nearest(tele.speed) == sp
                            Button { tele.speed = sp.points } label: {
                                Text(verbatim: sp.title).font(Design.labelStrong).frame(maxWidth: .infinity).padding(.vertical, Design.Space.xs)
                                    .background(on ? Fill.strong : .clear, in: Capsule())
                                    .foregroundStyle(on ? Ink.full : Ink.low)
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(Design.Space.hairline).background(Fill.base, in: Capsule())
                    Button { tele.voice.toggle() } label: {
                        Image(systemName: tele.voice ? "mic.fill" : "mic.slash.fill").frame(width: Design.Size.s32, height: Design.Size.s28)
                            .background(tele.voice ? Tab.prompter.tint.opacity(Level.mid) : Fill.base, in: Capsule())
                    }.buttonStyle(.plain).help("Follow my voice").accessibilityLabel("Follow my voice")
                    Button { tele.begin() } label: { Label("Start", systemImage: "play.fill") }
                        .buttonStyle(PillButtonStyle(tint: Tab.prompter.tint)).disabled(store.current?.text.isEmpty ?? true)
                }
            }
        }
    }
}

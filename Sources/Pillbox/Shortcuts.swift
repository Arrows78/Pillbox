import AppKit
import Foundation

/// Apple Shortcuts through the system `shortcuts` command.
@MainActor
final class ShortcutsService: ObservableObject {
    static let shared = ShortcutsService()
    @Published private(set) var names: [String] = []
    @Published private(set) var running: String?
    private var previewing = false

    /// For `--render` only: shows these shortcuts and runs the `shortcuts` command for none.
    func preview(_ list: [String]) { previewing = true; names = list }
    private nonisolated static let tool = "/usr/bin/shortcuts"

    nonisolated static func parseList(_ output: String) -> [String] {
        output.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    func refresh() {
        guard !previewing, FileManager.default.isExecutableFile(atPath: Self.tool) else { return }
        DispatchQueue.global(qos: .utility).async {
            let out = Self.exec(["list"], timeout: 30).output
            let list = Self.parseList(out)
            DispatchQueue.main.async { MainActor.assumeIsolated { self.names = list } }
        }
    }

    func run(_ name: String) {
        guard running == nil else { return }
        running = name
        NotchModel.shared.collapse()
        DispatchQueue.global(qos: .userInitiated).async {
            let r = Self.exec(["run", name], timeout: 120)
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    self.running = nil
                    NotchModel.shared.show(Activity(symbol: r.status == 0 ? "checkmark.circle.fill" : "xmark.octagon.fill", title: name,
                                                    subtitle: r.status == 0 ? localized("Shortcut finished") : localized("Shortcut failed"), tint: r.status == 0 ? Status.positive : Status.alert))
                }
            }
        }
    }

    /// A hung shortcut is stopped after `timeout` seconds, so the next run is not blocked behind it.
    private nonisolated static func exec(_ args: [String], timeout: TimeInterval = 0) -> (status: Int32, output: String) {
        let p = Process(); p.executableURL = URL(fileURLWithPath: tool); p.arguments = args
        let pipe = Pipe(); p.standardOutput = pipe
        // Nothing reads stderr, so it goes to the null device: a pipe nobody reads fills up and blocks the shortcut.
        p.standardError = FileHandle.nullDevice
        guard (try? p.run()) != nil else { return (-1, "") }
        if timeout > 0 { DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { if p.isRunning { p.terminate() } } }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}

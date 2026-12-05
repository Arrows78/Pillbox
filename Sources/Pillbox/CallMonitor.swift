import Foundation
import AppKit
import SQLite3
import SwiftUI
import CoreAudio

/// Shows a call as an island with its duration while a known call app is itself capturing the microphone.
/// A call app that is merely open (Slack, Teams) or a microphone held by another app is not a call.
@MainActor
final class CallMonitor: ObservableObject {
    static let shared = CallMonitor()
    nonisolated static let apps = ["us.zoom.xos": "Zoom", "com.microsoft.teams2": "Teams", "com.microsoft.teams": "Teams", "com.apple.FaceTime": "FaceTime",
                       "net.whatsapp.WhatsApp": "WhatsApp", "com.tinyspeck.slackmacgap": "Slack", "com.hnc.Discord": "Discord", "com.skype.skype": "Skype"]
    @Published private(set) var call: (name: String, since: Date)?
    private var timer: Timer?

    /// The call app among the processes that capture the microphone. Helper processes (`<app id>.helper`) count as their app.
    nonisolated static func detect(micUsers: [String]) -> String? {
        micUsers.lazy.compactMap { id in apps.first { id == $0.key || id.hasPrefix($0.key + ".") }?.value }.first
    }

    /// Bundle ids of the processes that have audio input running right now. nil when the system cannot say (before macOS 14.2).
    nonisolated static func micUsers() -> [String]? {
        guard #available(macOS 14.2, *) else { return nil }
        var list = audioAddress(kAudioHardwarePropertyProcessObjectList)
        let sys = AudioObjectID(kAudioObjectSystemObject)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(sys, &list, 0, nil, &size) == noErr else { return nil }
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(sys, &list, 0, nil, &size, &ids) == noErr else { return nil }
        return ids.compactMap { id in
            guard readUInt32(id, audioAddress(kAudioProcessPropertyIsRunningInput)) == 1 else { return nil }
            var a = audioAddress(kAudioProcessPropertyBundleID)
            var s: Unmanaged<CFString>?; var n = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
            guard AudioObjectGetPropertyData(id, &a, 0, nil, &n, &s) == noErr else { return nil }
            return s?.takeRetainedValue() as String?
        }
    }

    func start() {
        timer = PowerGate.timer(every: 2) { [weak self] in MainActor.assumeIsolated { self?.poll() } }
    }

    private func poll() {
        let name = Defaults.bool("callIsland", default: true) ? Self.micUsers().flatMap(Self.detect(micUsers:)) : nil
        switch (call, name) {
        case (nil, let n?):
            call = (n, Date())
            NotchModel.shared.show(Activity(symbol: "phone.fill", title: localized("In a call"), subtitle: n, tint: Status.positive, duration: 3, priority: .high, kind: .call))
        case (let c?, let n?) where c.name != n:
            // A call that moves to another app keeps its start time, under the new name.
            call = (n, c.since)
        case (_?, nil): call = nil
        default: break
        }
        NotificationCenter.default.post(name: .notchStateChanged, object: nil)
    }
}

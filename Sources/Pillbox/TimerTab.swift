import AppKit
import Foundation
import SwiftUI

struct TimerTab: View {
    @ObservedObject var service = TimerService.shared
    /// The "Custom" chip was tapped: the stepper is shown even when the length is one of the presets.
    @State private var customOpen = false

    var body: some View {
        HStack(spacing: Design.Space.l) {
            ZStack {
                Circle().stroke(Fill.hover, lineWidth: 7)
                Circle().trim(from: 0, to: service.progress).stroke(Tab.timer.tint, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .rotationEffect(.degrees(-90)).shadow(color: Status.caution.opacity(service.running ? Level.strong : 0), radius: 5)
                VStack(spacing: Design.Space.none) {
                    if let emoji = Mascot.emoji(for: Mascot.current, progress: service.progress) { Text(emoji).font(Design.text(.titleLarge)).scaleEffect(service.running ? 1.08 : 1).animation(service.running ? Motion.slow.repeatForever() : .default, value: service.running) }
                    Text(service.display).font(Design.text(.display, weight: .semibold, design: .monospaced))
                    Text(LocalizedStringKey(service.mode.rawValue)).font(Design.caption).foregroundStyle(.secondary)
                }
            }
            // The ring grows with the panel (a taller panel gives it more room) between a floor and a ceiling, and stays round.
            .aspectRatio(1, contentMode: .fit).frame(minWidth: Design.Size.s140, maxWidth: Design.Size.s220, maxHeight: .infinity)

            VStack(alignment: .leading, spacing: Design.Space.s) {
                PillSegmented(options: TimerService.Mode.allCases, selection: $service.mode, tint: Tab.timer.tint) { LocalizedStringKey($0.rawValue) }
                HStack(spacing: Design.Space.s) {
                    Button { service.toggle() } label: { Label(LocalizedStringKey(service.running ? "Pause" : "Start"), systemImage: service.running ? "pause.fill" : "play.fill") }
                        .buttonStyle(PillButtonStyle(tint: Tab.timer.tint))
                    Button("Reset") { service.reset() }.buttonStyle(PillButtonStyle())
                    if service.mode == .countdown { Button("Repeat") { service.repeatTimer() }.buttonStyle(PillButtonStyle()) }
                    AmbientMenu()
                    Spacer(minLength: 0)
                    if showStepper {
                        HStack(spacing: Design.Space.xs) {
                            Button { stepBinding.wrappedValue = max(1, stepBinding.wrappedValue - 1) } label: { Image(systemName: "minus") }.accessibilityLabel("Fewer minutes")
                            Text("\(stepBinding.wrappedValue) min").font(Design.labelStrong).monospacedDigit().frame(minWidth: Design.Size.s44)
                            Button { stepBinding.wrappedValue = min(180, stepBinding.wrappedValue + 1) } label: { Image(systemName: "plus") }.accessibilityLabel("More minutes")
                        }
                        .buttonStyle(.plain).font(Design.text(.label, weight: .bold)).foregroundStyle(Ink.high)
                        .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs).background(Design.card, in: Capsule())
                        .disabled(service.running).opacity(service.running ? Level.disabled : 1)
                    }
                }
                HStack(spacing: Design.Space.xs) {
                    ForEach(service.mode.presets, id: \.self) { minutes in
                        chip(Text("\(minutes) min"), on: stepBinding.wrappedValue == minutes && !showStepper) { stepBinding.wrappedValue = minutes; customOpen = false }
                    }
                    if !service.mode.presets.isEmpty { chip(Text("Custom"), on: showStepper) { customOpen.toggle() } }
                    if service.mode == .stopwatch { Text("Counts up until you stop it").font(Design.label).foregroundStyle(Design.secondary) }
                    Spacer(minLength: 0)
                }.opacity(service.running ? Level.reduced : 1)
                // The foot: what is about the timer rather than the countdown, quiet, on one line under the ring's controls.
                HStack(spacing: Design.Space.s) {
                    TextField("Name this timer", text: $service.label).pillField().frame(minWidth: Design.Size.s120)
                    Toggle("Chain", isOn: $service.chain).toggleStyle(.switch).controlSize(.mini).tint(Tab.timer.tint).font(Design.label).fixedSize()
                    Label("\(service.streak) day streak", systemImage: "flame.fill").font(Design.label).foregroundStyle(Tab.timer.tint).lineLimit(1).fixedSize()
                    Spacer(minLength: 0)
                    HStack(alignment: .bottom, spacing: Design.Space.hairline) {
                        ForEach(Array(service.week.enumerated()), id: \.offset) { _, day in
                            Capsule().fill(day.count > 0 ? Tab.timer.tint : Fill.strong)
                                .frame(width: Design.Size.s4, height: Design.Size.s4 + CGFloat(min(day.count, 6)) * Design.Size.s2)
                        }
                    }.frame(height: Design.Size.s24, alignment: .bottom).hoverTip(localized("Focus sessions, last 7 days"))
                }
            }
        }
        .onChange(of: service.mode) { _, _ in customOpen = false }
    }

    /// The stepper sets any minute value, so it shows whenever the length is not a preset or "Custom" was tapped. Never for the stopwatch.
    private var showStepper: Bool {
        service.mode != .stopwatch && (customOpen || !service.mode.presets.contains(stepBinding.wrappedValue))
    }

    private func chip(_ title: Text, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            title.font(Design.labelStrong).monospacedDigit()
                .foregroundStyle(on ? Ink.full : Ink.mid)
                .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs)
                .background(on ? Tab.timer.tint.opacity(Level.mid) : Design.card, in: Capsule())
                .overlay(Capsule().strokeBorder(on ? Tab.timer.tint.opacity(Level.solid) : Design.hairline, lineWidth: 0.5))
        }.buttonStyle(.plain).disabled(service.running)
    }

    /// The length the stepper and the presets edit: each mode has its own. The stopwatch has no length, so it shows 0 and the stepper is off.
    private var stepBinding: Binding<Int> {
        switch service.mode {
        case .focus: $service.focusMinutes
        case .rest: $service.breakMinutes
        case .countdown: $service.countdownMinutes
        case .stopwatch: .constant(0)
        }
    }
}

import AppKit
import Foundation
import SwiftUI

/// What a provider's usage counts: AI-written edits, premium requests, or tokens (the default for local logs).
enum UsageUnit: String {
    case tokens, edits, requests
}

struct AIUsageTab: View {
    /// The shortest bar of the daily chart and the height a day's peak adds to it, in points.
    private static let barBase: CGFloat = 6, barSpan: CGFloat = 40
    /// The room under each bar for its day label.
    private static let labelRoom: CGFloat = 16
    /// `room` is the height the chart has: the peak day fills it, so the chart grows with the window instead of staying small.
    private static func barHeight(_ tokens: Int, peak: Int, room: CGFloat) -> CGFloat {
        barBase + max(barSpan, room - labelRoom - barBase) * CGFloat(tokens) / CGFloat(peak)
    }
    @ObservedObject var usage = AIUsageService.shared
    @State private var selected = 0
    /// The usual rate-limit window (5 hours), for a provider that does not give its own.
    private static let defaultLimitMinutes = 300

    var body: some View {
        if usage.providers.isEmpty {
            EmptyState(symbol: "sparkles", title: LocalizedStringKey(usage.loading ? "Reading local logs…" : "No Claude Code, Codex, Gemini CLI, OpenCode or Cursor activity in the last 7 days"))
                .onAppear { usage.refresh() }
        } else {
            let index = min(selected, usage.providers.count - 1)
            let provider = usage.providers[index]
            let unit = UsageUnit(rawValue: provider.unit) ?? .tokens
            HStack(alignment: .top, spacing: Design.Space.m) {
                // One row per tool: a list scales to any number of tools, where a segmented control overflowed.
                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    ForEach(Array(usage.providers.indices), id: \.self) { i in
                        providerRow(usage.providers[i], selected: i == index) { selected = i }
                    }
                    Spacer(minLength: 0)
                }
                .frame(width: Design.Size.narrow, alignment: .topLeading)
                detail(provider, unit: unit)
            }
            .onAppear { usage.refresh() }
        }
    }

    /// A tool in the list. An installed tool with no activity this week is dimmed on its own row, not the whole view.
    private func providerRow(_ p: ProviderUsage, selected: Bool, action: @escaping () -> Void) -> some View {
        let idle = p.unit != UsageUnit.requests.rawValue && p.week == 0
        return Button(action: action) {
            ListRow(title: p.name, selected: selected, dimmed: idle, accent: Tab.ai.tint) {
                Image(systemName: p.symbol).font(Design.caption)
            } trailing: {
                if !idle { Text(verbatim: AIUsageService.short(p.week)).font(Design.text(.caption, design: .rounded)).foregroundStyle(.secondary) }
            }
        }
        .buttonStyle(.plain)
    }

    /// The selected tool: its limit first (it is what the user comes for), then its three figures side by side, then its daily chart.
    private func detail(_ provider: ProviderUsage, unit: UsageUnit) -> some View {
        let windowMinutes = provider.limitWindowMinutes ?? Self.defaultLimitMinutes
        let peak = max(provider.days.map(\.tokens).max() ?? 1, 1)
        return VStack(alignment: .leading, spacing: Design.Space.s) {
            HStack(alignment: .firstTextBaseline) {
                Label(provider.name, systemImage: provider.symbol).font(Design.titleStrong).lineLimit(1)
                Spacer(minLength: Design.Space.s)
                if let lastActivity = provider.lastActivity { Text("Last activity \(lastActivity, style: .relative)").font(Design.micro).foregroundStyle(.secondary).lineLimit(1) }
            }
            if let percent = provider.limitPercent {
                let tone = Load.tone(percent / 100, base: Tab.ai.tint)
                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    HStack(alignment: .firstTextBaseline) {
                        Group { if windowMinutes >= 7 * 24 * 60 { Text("Monthly limit") } else { Text("\(windowMinutes / 60)h limit") } }.font(Design.label).foregroundStyle(.secondary)
                        Spacer()
                        Text(String(format: "%.0f%%", percent)).font(Design.text(.titleLarge, weight: .semibold, design: .rounded)).foregroundStyle(tone)
                    }
                    ProgressBar(value: percent, total: 100, tint: tone)   // read-only: the limit is not ours to change
                        .accessibilityLabel(Text("Limit")).accessibilityValue(Text(verbatim: String(format: "%.0f%%", percent) + Load.spoken(percent / 100)))
                    if let resets = provider.limitResetsAt { Text("Resets \(resets, style: .relative)").font(Design.micro).foregroundStyle(.secondary) }
                }.padding(Design.Space.s).rowCard()
            }
            if unit == .requests {
                StatCard(label: "Used this month", value: AIUsageService.short(provider.today))
                Text("Premium requests, read through the GitHub CLI").font(Design.micro).foregroundStyle(.secondary)
            } else {
                HStack(spacing: Design.Space.s) {
                    StatCard(label: "Last 5 hours", value: AIUsageService.short(provider.fiveHour))
                    StatCard(label: "Today", value: AIUsageService.short(provider.today))
                    StatCard(label: "7 days", value: AIUsageService.short(provider.week))
                }
                if provider.week == 0 { Text("No activity in the last 7 days").font(Design.caption).foregroundStyle(.secondary) }
            }
            if unit != .requests {
                VStack(alignment: .leading, spacing: Design.Space.xs) {
                    SectionHeader({
                        switch unit {
                        case .edits: Text("AI-written code edits per day")
                        case .requests: Text("Monthly budget: no daily history")
                        case .tokens: Text("Tokens per day (cache reads excluded)")
                        }
                    }())
                    GeometryReader { geo in
                        HStack(alignment: .bottom, spacing: Design.Space.s) {
                            ForEach(Array(provider.days.enumerated()), id: \.offset) { _, day in
                                VStack(spacing: Design.Space.hairline) {
                                    Capsule().fill(Status.caution.opacity(day.tokens > 0 ? 1 : Level.empty)).frame(width: Design.Size.s20, height: Self.barHeight(day.tokens, peak: peak, room: geo.size.height))
                                    Text(day.label).font(Design.micro).foregroundStyle(.secondary)
                                }
                                .accessibilityElement(children: .ignore).accessibilityLabel(Text(verbatim: day.label)).accessibilityValue(Text(verbatim: AIUsageService.short(day.tokens)))
                            }
                        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    }
                }.frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

}

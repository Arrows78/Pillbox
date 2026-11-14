import AppKit
import Foundation
import SwiftUI

struct StocksTab: View {
    @ObservedObject var stocks = StocksService.shared
    @ObservedObject var model = NotchModel.shared
    @State private var symbol = ""
    /// The symbol whose detail is open under its row.
    @State private var expanded: String?

    init(expanded: String? = nil) { _expanded = State(initialValue: expanded) }
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Design.Space.s) {
            HStack(spacing: Design.gap) {
                TextField("Add a symbol (AAPL, ^GSPC, BTC-USD…)", text: $symbol).pillField().focused($focused)
                    .onSubmit { stocks.add(symbol); symbol = "" }
                IconButton(symbol: "arrow.clockwise", label: localized("Refresh")) { stocks.refresh() }
            }
            .keepsIslandOpen(while: focused, in: model)
            if stocks.watchlist.isEmpty {
                EmptyState(symbol: "chart.line.uptrend.xyaxis", title: "Your watchlist is empty", message: "Type a symbol above and press Return")
            } else {
                ScrollView {
                    VStack(spacing: Design.Space.xs) {
                        ForEach(stocks.watchlist, id: \.symbol) { w in row(w) }
                    }
                }
            }
        }
    }

    private func row(_ watch: Watch) -> some View {
        let quote = stocks.quotes[watch.symbol]
        let tone = Self.tone(quote?.change ?? 0)
        let open = expanded == watch.symbol
        return VStack(spacing: Design.Space.s) {
            HStack(spacing: Design.Space.s) {
                VStack(alignment: .leading, spacing: Design.Space.none) {
                    HStack(spacing: Design.Space.xs) {
                        Text(watch.symbol).font(Design.bodyStrong)
                        if stocks.pinned == watch.symbol { Image(systemName: "pin.fill").font(Design.icon(.xs)).foregroundStyle(Status.caution).accessibilityLabel("Pinned to the pill") }
                        if watch.above != nil { Image(systemName: "bell.fill").font(Design.icon(.xs)).foregroundStyle(Status.notice).accessibilityLabel("Alert set") }
                    }
                    Text(LocalizedStringKey(quote?.state ?? (stocks.failed.contains(watch.symbol) ? "Unavailable" : "…"))).font(Design.micro).foregroundStyle(.secondary)
                }.frame(width: Design.Size.s92, alignment: .leading)
                Sparkline(values: quote?.series ?? [], color: tone).frame(height: Design.Size.s24)
                if let quote {
                    Text(quote.price, format: .number.precision(.fractionLength(2))).font(Design.body.monospaced())
                        .frame(width: Design.Size.s88, alignment: .trailing)
                    DeltaPill(change: quote.change).frame(width: Design.Size.s80, alignment: .trailing)
                }
                Image(systemName: "chevron.down").font(Design.icon(.xs, weight: .semibold)).foregroundStyle(Design.tertiary)
                    .rotationEffect(.degrees(open ? 180 : 0)).accessibilityHidden(true)
            }
            if open, let quote { detail(watch, quote, tone: tone) }
        }
        .padding(.horizontal, Design.Space.s).padding(.vertical, Design.Space.xs)
        .rowCard()
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(Motion.standard) { expanded = open ? nil : watch.symbol } }
        .accessibilityAddTraits(.isButton).accessibilityValue(Text(open ? "Expanded" : "Collapsed"))
        .contextMenu {
            Button(LocalizedStringKey(stocks.pinned == watch.symbol ? "Unpin from pill" : "Pin to pill")) { stocks.pinned = stocks.pinned == watch.symbol ? nil : watch.symbol }
            Button("Alert at ±2%") { stocks.setAlert(watch.symbol, percent: 2) }
            Button("Alert at ±5%") { stocks.setAlert(watch.symbol, percent: 5) }
            Button("Clear alert") { stocks.setAlert(watch.symbol, percent: nil) }
            Divider()
            Button("Remove", role: .destructive) { stocks.remove(watch.symbol) }
        }
    }

    /// The colour of a change: green up, red down, neutral when flat.
    static func tone(_ change: Double) -> Color { change > 0 ? Status.positive : change < 0 ? Status.alert : Ink.mid }

    /// The open row: a larger chart, the day's figures read from it, and the link that used to be the whole row's click.
    private func detail(_ watch: Watch, _ quote: Quote, tone: Color) -> some View {
        let low = quote.series.min() ?? quote.price, high = quote.series.max() ?? quote.price
        return VStack(alignment: .leading, spacing: Design.Space.s) {
            Sparkline(values: quote.series, color: tone).frame(height: Design.Size.s56)
            HStack(spacing: Design.Space.m) {
                figure("Previous close", quote.previousClose)
                figure("Low", low)
                figure("High", high)
                Spacer(minLength: 0)
                Button("Open on Yahoo Finance") {
                    // Symbols such as ^GSPC or BTC-USD need escaping to make a valid address.
                    if let symbol = watch.symbol.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
                       let url = URL(string: "https://finance.yahoo.com/quote/\(symbol)") { NSWorkspace.shared.open(url) }
                }.buttonStyle(PillButtonStyle(tint: Tab.stocks.tint.opacity(Level.bold)))
            }
        }
        .transition(.opacity)
    }

    private func figure(_ name: LocalizedStringKey, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.none) {
            Text(name).font(Design.micro).foregroundStyle(Design.secondary)
            Text(value, format: .number.precision(.fractionLength(2))).font(Design.label.monospaced())
        }
    }
}

struct Sparkline: View {
    let values: [Double]
    let color: Color
    var body: some View {
        GeometryReader { g in
            if values.count > 1, let lo = values.min(), let hi = values.max() {
                Path { p in
                    for (i, v) in values.enumerated() {
                        let x = g.size.width * CGFloat(i) / CGFloat(values.count - 1)
                        let y = g.size.height * (1 - CGFloat(hi == lo ? 0.5 : (v - lo) / (hi - lo)))
                        i == 0 ? p.move(to: CGPoint(x: x, y: y)) : p.addLine(to: CGPoint(x: x, y: y))
                    }
                }.stroke(color, lineWidth: 1.5)
            }
        }
    }
}

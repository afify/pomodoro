import PomoCore
import SwiftUI

struct HistoryView: View {
    @ObservedObject var store: HistoryStore
    @ObservedObject var model: HistoryModel

    var body: some View {
        let stats = model.stats
        let period = model.period
        let records = stats.records(in: period)
        let buckets = stats.buckets(model.span, in: period)

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                controls
                Headline(buckets: buckets, streak: stats.streak(now: model.now), model: model)
                if records.isEmpty {
                    empty
                } else {
                    BarChart(buckets: buckets, store: store, model: model)
                    NameTotals(records: records, store: store)
                }
                ActivityGrid(days: stats.days(weeks: 26, now: model.now), model: model)
                if !records.isEmpty { SessionList(records: records, store: store) }
            }
            .padding(EdgeInsets(top: 8, leading: 28, bottom: 28, trailing: 28))
        }
        .frame(minWidth: 720, minHeight: 480)
        .background(Theme.ground)
        .foregroundStyle(.white)
    }

    private var controls: some View {
        HStack(spacing: 6) {
            arrow("chevron.left", "Earlier", -1)
            Text(model.title).font(.system(size: 15, weight: .semibold)).frame(minWidth: 130)
            arrow("chevron.right", "Later", 1).disabled(model.offset == 0).opacity(model.offset == 0 ? 0.3 : 1)
            Spacer()
            Picker("Show", selection: $model.span) {
                ForEach(Span.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
        }
    }

    private func arrow(_ symbol: String, _ name: String, _ steps: Int) -> some View {
        Button { model.move(steps) } label: {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 28, height: 28)
                .background(Theme.key, in: Circle())
        }
        .buttonStyle(Press())
        .help(name)
        .accessibilityLabel(name)
    }

    private var empty: some View {
        VStack(spacing: 6) {
            Text(store.records.isEmpty ? "Your first session will show up here" : "No sessions in this period")
                .font(.system(size: 16, weight: .semibold))
            Text("A focus session is saved when it runs to the end.")
                .foregroundStyle(Theme.quiet)
        }
        .frame(maxWidth: .infinity, minHeight: 160)
        .background(Theme.raised, in: RoundedRectangle(cornerRadius: 14))
    }
}

/// The period's total, large, with three smaller figures beside it.
private struct Headline: View {
    let buckets: [Bucket]
    let streak: Int
    let model: HistoryModel

    var body: some View {
        let best = buckets.max { $0.total < $1.total }.flatMap { $0.total > 0 ? $0 : nil }
        let previous = model.stats.records(in: model.stats.period(model.span, offset: model.offset - 1, now: model.now))
        let unit = model.span.rawValue.lowercased()

        HStack(alignment: .bottom, spacing: 36) {
            VStack(alignment: .leading, spacing: 2) {
                Text(duration(buckets.map(\.total).reduce(0, +)))
                    .font(.system(size: 52, weight: .semibold))
                    .tracking(-1)
                Text("focused, \(duration(previous.map(\.minutes).reduce(0, +))) the \(unit) before")
                    .foregroundStyle(Theme.quiet)
            }
            Spacer()
            figure("Sessions", "\(buckets.map(\.count).reduce(0, +))")
            figure(model.span == .year ? "Best month" : "Best day", best.map { duration($0.total) } ?? "None")
            figure("Streak", streak == 1 ? "1 day" : "\(streak) days")
        }
    }

    private func figure(_ name: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(size: 22, weight: .semibold))
            Text(name).foregroundStyle(Theme.quiet)
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

/// Section title with a line of detail on the right, which follows the pointer.
private struct Heading: View {
    let title: String
    var detail = ""

    var body: some View {
        HStack {
            Text(title).font(.system(size: 15, weight: .semibold))
            Spacer()
            Text(detail).foregroundStyle(Theme.quiet).monospacedDigit()
        }
    }
}

private struct BarChart: View {
    let buckets: [Bucket]
    @ObservedObject var store: HistoryStore
    @ObservedObject var model: HistoryModel

    private let height = 170.0

    var body: some View {
        let step = Self.step(for: buckets.map(\.total).max() ?? 0)
        let lines = max(1, Int((Double(buckets.map(\.total).max() ?? 0) / Double(step)).rounded(.up)))
        let top = Double(step * lines)

        VStack(alignment: .leading, spacing: 14) {
            Heading(title: model.span == .year ? "By month" : "By day", detail: detail)
            HStack(alignment: .top, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    ForEach(0...lines, id: \.self) { line in
                        Text(line == 0 ? "0" : duration(line * step))
                            .offset(y: height * (1 - Double(line) / Double(lines)) - 7)
                    }
                }
                .font(.system(size: 11))
                .foregroundStyle(Theme.quiet)
                .frame(width: 44, alignment: .topTrailing)

                ZStack(alignment: .top) {
                    ForEach(0...lines, id: \.self) { line in
                        Rectangle()
                            .fill(Theme.track.opacity(line == lines ? 1 : 0.5))
                            .frame(height: 1)
                            .offset(y: height * Double(line) / Double(lines))
                    }
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(Array(buckets.enumerated()), id: \.element.id) { index, bucket in
                            column(index, bucket, top)
                        }
                    }
                }
            }
        }
    }

    private var detail: String {
        guard let bucket = model.hovered else { return "" }
        let split = parts(bucket).map { "\(store.title($0.name)) \(duration($0.minutes))" }
        let total = "\(model.label(bucket)): \(duration(bucket.total))"
        return split.count > 1 ? "\(total) (\(split.joined(separator: ", ")))" : total
    }

    /// The bar's segments, always in the same order, whatever their size.
    private func parts(_ bucket: Bucket) -> [(name: UUID, minutes: Int)] {
        store.names.compactMap { name in bucket.minutes[name.id].map { (name.id, $0) } }
    }

    private func column(_ index: Int, _ bucket: Bucket, _ top: Double) -> some View {
        let segments = Array(parts(bucket).reversed())
        let dimmed = model.hovered != nil && model.hovered != bucket
        return VStack(spacing: 8) {
            VStack(spacing: 2) {
                Spacer(minLength: 0)
                ForEach(Array(segments.enumerated()), id: \.element.name) { at, part in
                    UnevenRoundedRectangle(topLeadingRadius: at == 0 ? 4 : 0, topTrailingRadius: at == 0 ? 4 : 0)
                        .fill(store.color(part.name))
                        .frame(height: max(2, height * Double(part.minutes) / top - (at == segments.count - 1 ? 0 : 2)))
                }
            }
            .frame(maxWidth: model.span == .month ? 12 : 30)
            .frame(height: height)
            .opacity(dimmed ? 0.45 : 1)
            Text(tick(index, bucket))
                .font(.system(size: 11, weight: isNow(bucket) ? .bold : .regular))
                .foregroundStyle(isNow(bucket) ? .white : Theme.quiet)
                .fixedSize()
                .frame(height: 14)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { model.hovered = bucket } else if model.hovered == bucket { model.hovered = nil }
        }
        .accessibilityElement()
        .accessibilityLabel("\(model.label(bucket)), \(duration(bucket.total))")
    }

    private func isNow(_ bucket: Bucket) -> Bool {
        Calendar.current.isDate(bucket.start, equalTo: model.now, toGranularity: model.span == .year ? .month : .day)
    }

    private func tick(_ index: Int, _ bucket: Bucket) -> String {
        switch model.span {
        case .week: bucket.start.formatted(.dateTime.weekday(.abbreviated))
        case .month: index % 7 == 0 ? bucket.start.formatted(.dateTime.day()) : " "
        case .year: bucket.start.formatted(.dateTime.month(.abbreviated))
        }
    }

    /// The smallest round step that needs at most four grid lines.
    private static func step(for most: Int) -> Int {
        [15, 30, 60, 120, 180, 300, 600, 1200, 3000, 6000].first { most <= $0 * 4 } ?? 12000
    }
}

/// How the time splits between names, largest first. Doubles as the legend.
private struct NameTotals: View {
    let records: [FocusRecord]
    @ObservedObject var store: HistoryStore

    var body: some View {
        let totals = Dictionary(grouping: records, by: \.name)
            .map { (name: $0.key, minutes: $0.value.map(\.minutes).reduce(0, +), count: $0.value.count) }
            .sorted { ($0.minutes, $1.name.uuidString) > ($1.minutes, $0.name.uuidString) }
        let all = max(1, totals.map(\.minutes).reduce(0, +))
        let most = Double(max(1, totals.first?.minutes ?? 0))

        VStack(alignment: .leading, spacing: 14) {
            Heading(title: "By name")
            Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 10) {
                ForEach(totals, id: \.name) { total in
                    GridRow {
                        HStack(spacing: 8) {
                            Circle().fill(store.color(total.name)).frame(width: 9, height: 9)
                            Text(store.title(total.name)).lineLimit(1).frame(maxWidth: 150, alignment: .leading)
                        }
                        .fixedSize()
                        GeometryReader { space in
                            UnevenRoundedRectangle(bottomTrailingRadius: 4, topTrailingRadius: 4)
                                .fill(store.color(total.name))
                                .frame(width: max(3, space.size.width * Double(total.minutes) / most))
                        }
                        .frame(height: 12)
                        Text(duration(total.minutes)).fontWeight(.semibold).gridColumnAlignment(.trailing)
                        Text("\(Int((Double(total.minutes) / Double(all) * 100).rounded()))%")
                            .foregroundStyle(Theme.quiet).gridColumnAlignment(.trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .monospacedDigit()
        }
    }
}

/// The last 26 weeks, one square per day.
private struct ActivityGrid: View {
    let days: [Bucket]
    @ObservedObject var model: HistoryModel

    private let side = 21.5
    private let gap = 4.0

    var body: some View {
        let weeks = stride(from: 0, to: days.count, by: 7).map { Array(days[$0..<min($0 + 7, days.count)]) }

        VStack(alignment: .leading, spacing: 14) {
            Heading(title: "Last 26 weeks", detail: detail)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: gap) {
                    ForEach(Array(weeks.enumerated()), id: \.offset) { index, week in
                        Text(month(week, index)).font(.system(size: 11)).foregroundStyle(Theme.quiet)
                            .fixedSize().frame(width: side, height: 13, alignment: .leading)
                    }
                }
                HStack(spacing: gap) {
                    ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                        VStack(spacing: gap) { ForEach(week) { square($0) } }
                    }
                }
            }
            HStack(spacing: 5) {
                Text("Less")
                ForEach(Array(Theme.heat.enumerated()), id: \.offset) { _, color in
                    RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 12, height: 12)
                }
                Text("More")
            }
            .font(.system(size: 11))
            .foregroundStyle(Theme.quiet)
            .accessibilityHidden(true)
        }
    }

    private var detail: String {
        guard let day = model.hoveredDay else { return "" }
        return "\(date(day)): \(day.total == 0 ? "no sessions" : duration(day.total))"
    }

    private func date(_ day: Bucket) -> String {
        day.start.formatted(.dateTime.weekday(.wide).day().month())
    }

    private func square(_ day: Bucket) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Theme.heat[level(day.total)])
            .frame(width: side, height: side)
            .opacity(day.start > model.now ? 0 : 1)
            .overlay {
                RoundedRectangle(cornerRadius: 4).strokeBorder(.white, lineWidth: model.hoveredDay == day ? 1.5 : 0)
            }
            .onHover { inside in
                if inside, day.start <= model.now { model.hoveredDay = day } else if model.hoveredDay == day { model.hoveredDay = nil }
            }
            .accessibilityLabel("\(date(day)), \(duration(day.total))")
    }

    private func level(_ minutes: Int) -> Int {
        switch minutes {
        case 0: 0
        case ...50: 1
        case ...100: 2
        case ...200: 3
        default: 4
        }
    }

    /// Names a month above the first week that starts in it.
    private func month(_ week: [Bucket], _ index: Int) -> String {
        guard let first = week.first?.start else { return "" }
        return Calendar.current.component(.day, from: first) <= 7 ? first.formatted(.dateTime.month(.abbreviated)) : ""
    }
}

private struct SessionList: View {
    let records: [FocusRecord]
    @ObservedObject var store: HistoryStore

    var body: some View {
        let days = Dictionary(grouping: records) { Calendar.current.startOfDay(for: $0.start) }
            .sorted { $0.key > $1.key }

        VStack(alignment: .leading, spacing: 14) {
            Heading(title: "Sessions", detail: "Right-click one to change its name")
            LazyVStack(alignment: .leading, spacing: 16) {
                ForEach(days, id: \.key) { day, sessions in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text(day.formatted(.dateTime.weekday(.wide).day().month()))
                            Spacer()
                            Text(duration(sessions.map(\.minutes).reduce(0, +)))
                        }
                        .foregroundStyle(Theme.quiet)
                        .padding(.bottom, 6)
                        ForEach(sessions.sorted { $0.start > $1.start }) { row($0) }
                    }
                }
            }
            .monospacedDigit()
        }
    }

    private func row(_ record: FocusRecord) -> some View {
        HStack(spacing: 10) {
            Circle().fill(store.color(record.name)).frame(width: 9, height: 9)
            Text(store.title(record.name)).lineLimit(1)
            Spacer()
            Text("\(record.start.formatted(date: .omitted, time: .shortened)) – \(record.end.formatted(date: .omitted, time: .shortened))")
                .foregroundStyle(Theme.quiet)
            Text(duration(record.minutes)).fontWeight(.medium).frame(width: 64, alignment: .trailing)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) { Rectangle().fill(Theme.track.opacity(0.6)).frame(height: 1) }
        .contentShape(Rectangle())
        .contextMenu {
            ForEach(store.active) { name in
                Button(store.title(name.id)) { store.move(record.id, to: name.id) }
            }
        }
    }
}

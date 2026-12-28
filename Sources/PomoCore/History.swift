import Foundation

/// What a focus session was for, such as Work. `slot` picks its color and never changes.
public struct SessionName: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var title: String
    public var slot: Int
    /// Removed by the user, but kept because past sessions still use it.
    public var isArchived: Bool

    public init(id: UUID = UUID(), title: String, slot: Int, isArchived: Bool = false) {
        self.id = id
        self.title = title
        self.slot = slot
        self.isArchived = isArchived
    }
}

/// A focus session that ran to the end.
public struct FocusRecord: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var start: Date
    public var end: Date
    public var minutes: Int
    public var name: UUID

    public init(id: UUID = UUID(), start: Date, end: Date, minutes: Int, name: UUID) {
        self.id = id
        self.start = start
        self.end = end
        self.minutes = minutes
        self.name = name
    }
}

public enum Span: String, CaseIterable, Sendable {
    case week = "Week", month = "Month", year = "Year"

    var unit: Calendar.Component {
        switch self {
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }

    /// One bar of the chart: a day, or a month when looking at a year.
    var step: Calendar.Component { self == .year ? .month : .day }
}

/// One bar: the minutes focused in a day or a month, split by session name.
public struct Bucket: Equatable, Identifiable, Sendable {
    public var start: Date
    public var minutes: [UUID: Int] = [:]
    public var count = 0

    public var id: Date { start }
    public var total: Int { minutes.values.reduce(0, +) }
}

/// Pure sums over the history. A session belongs to the day it started.
public struct Stats: Sendable {
    public let records: [FocusRecord]
    public let calendar: Calendar

    public init(_ records: [FocusRecord], calendar: Calendar = .current) {
        self.records = records
        self.calendar = calendar
    }

    /// The week, month or year `offset` steps from now; -1 is the previous one.
    public func period(_ span: Span, offset: Int, now: Date) -> DateInterval {
        guard let day = calendar.date(byAdding: span.unit, value: offset, to: now),
              let period = calendar.dateInterval(of: span.unit, for: day) else {
            return DateInterval(start: now, duration: 0)
        }
        return period
    }

    public func records(in period: DateInterval) -> [FocusRecord] {
        records.filter { period.start <= $0.start && $0.start < period.end }
    }

    /// Every day or month of the period, including empty ones.
    public func buckets(_ span: Span, in period: DateInterval) -> [Bucket] {
        fill(from: period.start, to: period.end, by: span.step)
    }

    /// Whole weeks of days, ending with the current week.
    public func days(weeks: Int, now: Date) -> [Bucket] {
        let last = period(.week, offset: 0, now: now)
        let first = period(.week, offset: 1 - weeks, now: now)
        return fill(from: first.start, to: last.end, by: .day)
    }

    /// Days in a row with a session. Today only counts once it has one, and
    /// doesn't break the streak before then.
    public func streak(now: Date) -> Int {
        let active = Set(records.map { calendar.startOfDay(for: $0.start) })
        var day = calendar.startOfDay(for: now)
        if !active.contains(day) { day = previous(day) }
        var count = 0
        while active.contains(day) {
            count += 1
            day = previous(day)
        }
        return count
    }

    private func previous(_ day: Date) -> Date {
        calendar.date(byAdding: .day, value: -1, to: day) ?? .distantPast
    }

    private func fill(from start: Date, to end: Date, by step: Calendar.Component) -> [Bucket] {
        var buckets: [Bucket] = []
        var next = start
        while next < end {
            buckets.append(Bucket(start: next))
            guard let after = calendar.date(byAdding: step, value: 1, to: next) else { break }
            next = after
        }
        let index = Dictionary(uniqueKeysWithValues: buckets.enumerated().map { ($1.start, $0) })
        for record in records {
            guard let start = calendar.dateInterval(of: step, for: record.start)?.start,
                  let at = index[start] else { continue }
            buckets[at].minutes[record.name, default: 0] += record.minutes
            buckets[at].count += 1
        }
        return buckets
    }
}

/// "25m", "2h" or "1h 40m".
public func duration(_ minutes: Int) -> String {
    let (hours, rest) = (minutes / 60, minutes % 60)
    if hours == 0 { return "\(rest)m" }
    return rest == 0 ? "\(hours)h" : "\(hours)h \(rest)m"
}

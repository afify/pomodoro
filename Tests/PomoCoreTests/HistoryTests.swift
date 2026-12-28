import Foundation
import Testing
@testable import PomoCore

private let work = UUID()
private let personal = UUID()

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
    calendar.firstWeekday = 2
    return calendar
}()

private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? .distantPast
}

private func record(_ start: Date, _ minutes: Int = 25, _ name: UUID = work) -> FocusRecord {
    FocusRecord(start: start, end: start.addingTimeInterval(TimeInterval(minutes * 60)), minutes: minutes, name: name)
}

private func stats(_ records: FocusRecord...) -> Stats { Stats(records, calendar: calendar) }

// 28 December 2026 is a Monday.
private let monday = at(2026, 12, 28)

@Test func weekHasSevenDaysSplitByName() {
    let s = stats(record(monday), record(at(2026, 12, 28, 11), 50, personal), record(at(2026, 12, 30)), record(at(2026, 12, 27)))
    let week = s.period(.week, offset: 0, now: at(2026, 12, 29))
    let days = s.buckets(.week, in: week)
    #expect(days.count == 7)
    #expect(days[0].minutes == [work: 25, personal: 50])
    #expect(days[0].count == 2)
    #expect(days.map(\.total) == [75, 0, 25, 0, 0, 0, 0])
    #expect(s.records(in: week).count == 3)
    #expect(s.records(in: s.period(.week, offset: -1, now: monday)).count == 1)
}

@Test func yearGroupsByMonthAndMonthByDay() {
    let s = stats(record(at(2026, 1, 31)), record(at(2026, 2, 1)), record(at(2026, 2, 28)))
    let months = s.buckets(.year, in: s.period(.year, offset: 0, now: monday))
    #expect(months.count == 12)
    #expect(months.prefix(3).map(\.total) == [25, 50, 0])
    #expect(s.buckets(.month, in: s.period(.month, offset: -10, now: monday)).count == 28)
}

@Test func streakWaitsForTodayAndStopsAtAGap() {
    let past = [record(at(2026, 12, 24)), record(at(2026, 12, 26)), record(at(2026, 12, 27)), record(at(2026, 12, 27, 15))]
    #expect(Stats(past, calendar: calendar).streak(now: monday) == 2)
    #expect(Stats(past + [record(monday)], calendar: calendar).streak(now: monday) == 3)
    #expect(Stats(past, calendar: calendar).streak(now: at(2026, 12, 29)) == 0)
    #expect(stats().streak(now: monday) == 0)
}

@Test func heatmapCoversWholeWeeks() {
    let days = stats(record(monday)).days(weeks: 26, now: at(2026, 12, 30))
    #expect(days.count == 26 * 7)
    #expect(days[25 * 7].start == at(2026, 12, 28, 0))
    #expect(days[25 * 7].total == 25)
}

@Test func daysStayWholeWhenTheClocksChange() {
    var london = calendar
    london.timeZone = TimeZone(identifier: "Europe/London") ?? .current
    let late = london.date(from: DateComponents(year: 2026, month: 3, day: 29, hour: 23)) ?? .distantPast
    let s = Stats([record(late)], calendar: london)
    let days = s.buckets(.week, in: s.period(.week, offset: 0, now: late))
    #expect(days.count == 7)
    #expect(days[6].total == 25)
}

@Test func durationsReadNaturally() {
    #expect([0, 25, 60, 100].map(duration) == ["0m", "25m", "1h", "1h 40m"])
}

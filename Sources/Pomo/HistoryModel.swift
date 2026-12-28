import Combine
import Foundation
import PomoCore

/// Which period the History window shows, and what the pointer is over.
@MainActor
final class HistoryModel: ObservableObject {
    @Published var span = Span.week {
        didSet {
            offset = 0
            hovered = nil
        }
    }
    @Published private(set) var offset = 0
    @Published private(set) var now = Date.now
    @Published var hovered: Bucket?
    @Published var hoveredDay: Bucket?

    private let store: HistoryStore
    private var changes: AnyCancellable?

    init(store: HistoryStore) {
        self.store = store
        changes = store.$records.sink { [weak self] _ in self?.refresh() }
    }

    var stats: Stats { Stats(store.records) }
    var period: DateInterval { stats.period(span, offset: offset, now: now) }

    func refresh() { now = .now }

    func move(_ steps: Int) {
        offset = min(0, offset + steps)
        hovered = nil
    }

    var title: String {
        switch (span, offset) {
        case (.week, 0): "This week"
        case (.week, -1): "Last week"
        case (.week, _):
            (period.start..<period.end.addingTimeInterval(-1)).formatted(.interval.day().month().year())
        case (.month, _): period.start.formatted(.dateTime.month(.wide).year())
        case (.year, _): period.start.formatted(.dateTime.year())
        }
    }

    func label(_ bucket: Bucket) -> String {
        span == .year
            ? bucket.start.formatted(.dateTime.month(.wide))
            : bucket.start.formatted(.dateTime.weekday(.wide).day().month())
    }
}

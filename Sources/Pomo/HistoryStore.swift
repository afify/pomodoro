import Foundation
import PomoCore
import SwiftUI

/// Session names and finished sessions, kept in one file on this Mac.
@MainActor
final class HistoryStore: ObservableObject {
    @Published private(set) var names: [SessionName]
    @Published private(set) var records: [FocusRecord] = []
    /// The name the next finished session gets.
    @Published var current: UUID { didSet { save() } }

    private struct File: Codable {
        var names: [SessionName]
        var records: [FocusRecord]
        var current: UUID
    }

    static var standardFile: URL {
        URL.applicationSupportDirectory.appending(path: "Pomo/history.json")
    }

    private let file: URL

    init(file: URL) {
        self.file = file
        let work = SessionName(title: "Work", slot: 0)
        names = [work, SessionName(title: "Personal", slot: 1)]
        current = work.id
        load()
    }

    // MARK: Names

    var active: [SessionName] { names.filter { !$0.isArchived } }
    var canAdd: Bool { active.count < Theme.names.count }
    var currentName: SessionName? { name(current) }

    func name(_ id: UUID) -> SessionName? { names.first { $0.id == id } }

    func color(_ id: UUID) -> Color {
        guard let slot = name(id)?.slot, Theme.names.indices.contains(slot) else { return Theme.quiet }
        return Theme.names[slot]
    }

    func title(_ id: UUID) -> String {
        guard let title = name(id)?.title, !title.isEmpty else { return "Untitled" }
        return title
    }

    func addName() {
        // Prefer a color no name has had, so old bars never change meaning.
        let slots = Theme.names.indices
        let free = slots.first { slot in !names.contains { $0.slot == slot } }
            ?? slots.first { slot in !active.contains { $0.slot == slot } }
        guard let free else { return }
        names.append(SessionName(title: "New name", slot: free))
        save()
    }

    func rename(_ id: UUID, to title: String) {
        guard let at = names.firstIndex(where: { $0.id == id }) else { return }
        names[at].title = title
        save()
    }

    func removeName(_ id: UUID) {
        guard active.count > 1, let at = names.firstIndex(where: { $0.id == id }) else { return }
        if records.contains(where: { $0.name == id }) {
            names[at].isArchived = true
        } else {
            names.removeAll { $0.id == id }
        }
        if current == id, let first = active.first { current = first.id } else { save() }
    }

    // MARK: Sessions

    func add(start: Date, end: Date, minutes: Int) {
        records.append(FocusRecord(start: start, end: end, minutes: minutes, name: current))
        save()
    }

    func move(_ record: UUID, to name: UUID) {
        guard let at = records.firstIndex(where: { $0.id == record }) else { return }
        records[at].name = name
        save()
    }

    // MARK: File

    private func load() {
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            let saved = try JSONDecoder().decode(File.self, from: Data(contentsOf: file))
            names = saved.names
            records = saved.records
            current = saved.current
        } catch {
            log.error("History is unreadable: \(error)")
            setAside()
        }
    }

    /// Never save over a file we couldn't read.
    private func setAside() {
        let copy = file.deletingLastPathComponent()
            .appending(path: "history-unreadable-\(Int(Date.now.timeIntervalSince1970)).json")
        do {
            try FileManager.default.moveItem(at: file, to: copy)
        } catch {
            log.error("Could not set the unreadable history aside: \(error)")
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(File(names: names, records: records, current: current)).write(to: file, options: .atomic)
        } catch {
            log.error("Could not save history: \(error)")
        }
    }
}

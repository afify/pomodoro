import Foundation
import PomoCore
import os

let log = Logger(subsystem: "dev.afify.pomodoro", category: "app")

@MainActor
final class Settings: ObservableObject {
    @Published var plan: Plan {
        didSet {
            save()
            onPlanChange(plan)
        }
    }
    @Published var notify: Bool { didSet { defaults.set(notify, forKey: "notify") } }
    @Published var look: Look { didSet { defaults.set(look.rawValue, forKey: "look") } }
    @Published var chime: String { didSet { defaults.set(chime, forKey: "chime") } }

    var onPlanChange: (Plan) -> Void = { _ in }

    private let defaults = UserDefaults.standard

    init() {
        defaults.register(defaults: ["notify": true])
        notify = defaults.bool(forKey: "notify")
        look = defaults.string(forKey: "look").flatMap(Look.init) ?? .glass
        chime = defaults.string(forKey: "chime") ?? Chime.standard
        plan = Plan()
        guard let data = defaults.data(forKey: "plan") else { return }
        do {
            plan = try JSONDecoder().decode(Plan.self, from: data)
        } catch {
            log.error("Saved plan is unreadable, using defaults: \(error)")
        }
    }

    private func save() {
        do {
            defaults.set(try JSONEncoder().encode(plan), forKey: "plan")
        } catch {
            log.error("Could not save plan: \(error)")
        }
    }
}

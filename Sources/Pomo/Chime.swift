import AppKit

/// The macOS alert sounds. An empty name means no sound.
@MainActor
enum Chime {
    static let standard = "Glass"

    static let names: [String] = {
        let folder = URL(fileURLWithPath: "/System/Library/Sounds")
        do {
            return try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
                .map { $0.deletingPathExtension().lastPathComponent }
                .sorted()
        } catch {
            log.error("Could not list sounds: \(error)")
            return [standard]
        }
    }()

    static func play(_ name: String) {
        guard !name.isEmpty else { return }
        guard let sound = NSSound(named: name) else {
            log.error("No sound named \(name)")
            return
        }
        sound.currentTime = 0
        if !sound.isPlaying, !sound.play() { log.error("Could not play \(name)") }
    }
}

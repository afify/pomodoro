import SwiftUI

enum Theme {
    static let ground = Color(hex: 0x1B1719)
    static let raised = Color(hex: 0x262022)
    static let key = Color(hex: 0x352C30)
    static let track = Color(hex: 0x3A3135)
    static let quiet = Color(hex: 0xC4B8BD)
    static let focus = Color(hex: 0xFF7A66)
    static let working = Color(hex: 0x5FD38A)
    static let rest = Color(hex: 0x7CC7F2)

    /// Colors for session names, in an order checked for color blindness on
    /// `ground`. Don't reorder them or add more.
    static let names = [0x338CED, 0xE76624, 0x00A888, 0xD28E05, 0xE24D8B, 0x0AAC23, 0x9887EF, 0xEB6263].map(Color.init(hex:))

    /// The activity grid, from an empty day to a full one.
    static let heat = [0x2E2629, 0x23523A, 0x2F7D53, 0x44A971, 0x5FD38A].map(Color.init(hex:))
}

extension Color {
    init(hex: Int) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255,
                  blue: Double(hex & 255) / 255)
    }
}

struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

import SwiftUI

/// The themes for the popover and the message.
enum Look: String, CaseIterable, Identifiable {
    case dark, glass, color, aurora, glow // in the order Settings shows them

    var id: Self { self }
    var title: String { rawValue.capitalized }
    var isGlass: Bool { self == .glass || self == .color }
}

/// A whole panel. Every theme keeps something dark under the white text, so it
/// stays readable over a bright window.
struct Panel: ViewModifier {
    let look: Look
    let tint: Color

    private let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)

    func body(content: Content) -> some View {
        Group {
            if look.isGlass {
                content
                    .background(Theme.ground.opacity(0.6), in: shape)
                    .background(look == .color ? tint.opacity(0.55) : .clear, in: shape)
                    .glassEffect(.regular, in: shape)
            } else {
                content
                    .background { if look == .aurora { Aurora() } }
                    .background(Theme.ground)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(.white.opacity(0.12)))
            }
        }
        .environment(\.colorScheme, .dark)
    }
}

/// The box around a quote.
struct Card: ViewModifier {
    let look: Look
    let tint: Color

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    func body(content: Content) -> some View {
        switch look {
        case .glass, .color:
            content
                .background(tint.opacity(look == .color ? 0.3 : 0.14), in: shape)
                .glassEffect(.clear, in: shape)
                .overlay(edge([.white.opacity(0.6), tint.opacity(0.5), .white.opacity(0.2)]))
        case .aurora:
            content
                .background(.black.opacity(0.3), in: shape)
                .overlay(edge([.white.opacity(0.6), .white.opacity(0.2)]))
        case .glow:
            content
                .background(sheen(0.16), in: shape)
                .background(Theme.ground, in: shape)
                .overlay(edge([Theme.working, Theme.rest, Theme.focus], width: 2))
                .shadow(color: tint.opacity(0.45), radius: 12)
        case .dark:
            content
                .background(sheen(0.2), in: shape)
                .overlay(edge([.white.opacity(0.5), .white.opacity(0.15)]))
        }
    }

    private func sheen(_ top: Double) -> LinearGradient {
        LinearGradient(colors: [.white.opacity(top), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom)
    }

    private func edge(_ colors: [Color], width: Double = 1) -> some View {
        shape.strokeBorder(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: width)
    }
}

/// Soft lights in the three colors of the ring.
struct Aurora: View {
    var body: some View {
        GeometryReader { area in
            light(Theme.focus, 0, 0.55, area.size)
            light(Theme.rest, 1, 0.7, area.size)
            light(Theme.working, 0.45, 1, area.size)
        }
    }

    private func light(_ color: Color, _ x: Double, _ y: Double, _ size: CGSize) -> some View {
        let side = max(size.width, size.height) * 0.75
        return RadialGradient(colors: [color.opacity(0.55), .clear], center: .center, startRadius: 0, endRadius: side / 2)
            .frame(width: side, height: side)
            .position(x: size.width * x, y: size.height * y)
    }
}

/// A row of small pictures to pick a theme from.
struct LookPicker: View {
    @Binding var look: Look

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Look.allCases) { choice in
                Button { look = choice } label: { picture(choice) }
                    .buttonStyle(Press())
                    .accessibilityLabel("\(choice.title) theme")
                    .accessibilityAddTraits(choice == look ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func picture(_ choice: Look) -> some View {
        let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
        return VStack(spacing: 5) {
            VStack(spacing: 5) {
                Circle().stroke(Theme.working, lineWidth: 2.5).frame(width: 18, height: 18)
                RoundedRectangle(cornerRadius: 3).fill(.white.opacity(0.18))
                    .strokeBorder(choice == .glow ? Theme.working : .white.opacity(0.5))
                    .frame(width: 32, height: 12)
            }
            .frame(width: 48, height: 52)
            .background { backdrop(choice) }
            .clipShape(shape)
            .padding(3)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(choice == look ? Color.accentColor : .clear, lineWidth: 2))
            Text(choice.title).font(.system(size: 11, weight: choice == look ? .semibold : .regular))
        }
    }

    @ViewBuilder private func backdrop(_ choice: Look) -> some View {
        switch choice {
        case .glass: LinearGradient(colors: [Color(hex: 0x5A7FA8), Color(hex: 0x6B4A6E)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .color: LinearGradient(colors: [Color(hex: 0x3F8F60), Color(hex: 0x1F4A33)], startPoint: .top, endPoint: .bottom)
        case .aurora: Aurora().background(Theme.ground)
        case .glow, .dark: Theme.ground
        }
    }
}

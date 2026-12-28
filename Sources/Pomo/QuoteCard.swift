import SwiftUI

/// The quote in a box of its own.
struct QuoteCard: View {
    let quote: Quote
    let tint: Color
    let look: Look

    var body: some View {
        ViewThatFits(in: .vertical) { // long lines get smaller type
            ForEach([18.0, 16, 14], id: \.self) { words($0) }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(Card(look: look, tint: tint))
    }

    private func words(_ size: Double) -> some View {
        VStack(spacing: 6) {
            Text(quote.emoji).font(.system(size: 26)).accessibilityHidden(true)
            Text(quote.text)
                .font(.system(size: size, weight: .medium, design: .serif)).italic()
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(quote.author)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
        }
    }
}

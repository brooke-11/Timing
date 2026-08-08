import SwiftUI

struct FlipClockView: View {
    @ObservedObject var model: BreakOverlayModel

    var body: some View {
        HStack(spacing: 7) {
            ForEach(Array(model.text.enumerated()), id: \.offset) {
                index,
                character in
                if character == ":" {
                    Text(":")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(.white.opacity(0.65))
                } else {
                    FlipDigitView(
                        digit: character,
                        reduceMotion: model.reduceMotion
                    )
                    .id(index)
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(width: 306, height: 96)
        .background(Color(red: 0.067, green: 0.067, blue: 0.067))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct FlipDigitView: View {
    let digit: Character
    let reduceMotion: Bool

    @State private var displayedDigit: Character
    @State private var rotation = 0.0

    init(digit: Character, reduceMotion: Bool) {
        self.digit = digit
        self.reduceMotion = reduceMotion
        _displayedDigit = State(initialValue: digit)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.14, green: 0.14, blue: 0.15))

            Text(String(displayedDigit))
                .font(.system(size: 42, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)

            Rectangle()
                .fill(.black.opacity(0.55))
                .frame(height: 1)
        }
        .frame(width: 54, height: 72)
        .rotation3DEffect(
            .degrees(rotation),
            axis: (x: 1, y: 0, z: 0),
            perspective: 0.7
        )
        .onChange(of: digit) { _, newDigit in
            if reduceMotion {
                displayedDigit = newDigit
                return
            }

            rotation = -82
            displayedDigit = newDigit
            withAnimation(.easeOut(duration: 0.18)) {
                rotation = 0
            }
        }
    }
}

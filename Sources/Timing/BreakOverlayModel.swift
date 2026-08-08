import AppKit
import SwiftUI
import TimingCore

@MainActor
final class BreakOverlayModel: ObservableObject {
    @Published var remainingSeconds = 15 * 60
    @Published var reduceMotion = NSWorkspace.shared
        .accessibilityDisplayShouldReduceMotion

    var text: String {
        TimeTextFormatter.string(seconds: remainingSeconds)
    }
}

import AppKit
import SwiftUI
import TimingCore

@MainActor
final class BreakOverlayController {
    private let model = BreakOverlayModel()
    private var panel: NSPanel?

    func update(_ snapshot: CycleSnapshot) {
        let shouldShow = snapshot.phase == .rest
            && snapshot.mode != .stopped

        guard shouldShow else {
            hide()
            return
        }

        if model.remainingSeconds != snapshot.remainingSeconds {
            model.remainingSeconds = snapshot.remainingSeconds
        }
        if panel?.isVisible != true {
            show()
        }
    }

    func repositionIfVisible() {
        guard panel?.isVisible == true else { return }
        positionPanel()
    }

    func updateAccessibilityDisplayOptions() {
        model.reduceMotion = NSWorkspace.shared
            .accessibilityDisplayShouldReduceMotion
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func show() {
        let panel = panel ?? makePanel()
        self.panel = panel
        positionPanel()
        panel.orderFrontRegardless()
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 306, height: 96),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary
        ]
        panel.contentView = NSHostingView(
            rootView: FlipClockView(
                model: model
            )
        )
        return panel
    }

    private func positionPanel() {
        guard let panel else { return }

        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first {
            NSMouseInRect(mouseLocation, $0.frame, false)
        } ?? NSScreen.main
        guard let screen else { return }

        let size = NSSize(width: 306, height: 96)
        let visibleFrame = screen.visibleFrame
        let origin = NSPoint(
            x: visibleFrame.midX - size.width / 2,
            y: visibleFrame.maxY - size.height - 14
        )
        panel.setFrame(
            NSRect(origin: origin, size: size),
            display: true
        )
    }
}

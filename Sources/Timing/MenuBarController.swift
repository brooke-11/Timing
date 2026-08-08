import AppKit
import TimingCore

@MainActor
final class MenuBarController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(
        withLength: NSStatusItem.variableLength
    )

    private let onToggle: () -> Void
    private let onRestart: () -> Void
    private let onStop: () -> Void
    private let onQuit: () -> Void

    init(
        onToggle: @escaping () -> Void,
        onRestart: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.onToggle = onToggle
        self.onRestart = onRestart
        self.onStop = onStop
        self.onQuit = onQuit
        super.init()

        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(handleClick)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.image = nil
        button.isBordered = false
        button.toolTip = "左键：开始、暂停或继续；右键：更多"
    }

    func update(_ snapshot: CycleSnapshot) {
        guard let button = statusItem.button else { return }

        let font = NSFont.monospacedDigitSystemFont(
            ofSize: 11,
            weight: .semibold
        )
        let color: NSColor = snapshot.mode == .paused
            ? .systemOrange
            : .labelColor

        button.attributedTitle = NSAttributedString(
            string: TimeTextFormatter.string(
                seconds: snapshot.remainingSeconds
            ),
            attributes: [
                .font: font,
                .foregroundColor: color
            ]
        )
        button.sizeToFit()
    }

    @objc private func handleClick() {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showContextMenu()
        } else {
            onToggle()
        }
    }

    private func showContextMenu() {
        guard let button = statusItem.button else { return }

        let menu = NSMenu()
        menu.addItem(
            withTitle: "重新开始",
            action: #selector(restart),
            keyEquivalent: "r"
        )
        menu.addItem(
            withTitle: "停止",
            action: #selector(stop),
            keyEquivalent: "."
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "退出",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        menu.items.forEach { $0.target = self }

        menu.popUp(
            positioning: nil,
            at: NSPoint(x: 0, y: button.bounds.height + 2),
            in: button
        )
    }

    @objc private func restart() {
        onRestart()
    }

    @objc private func stop() {
        onStop()
    }

    @objc private func quit() {
        onQuit()
    }
}

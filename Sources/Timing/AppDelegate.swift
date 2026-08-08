import AppKit
import TimingCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let timerController: TimerController
    private let overlayController = BreakOverlayController()
    private let automaticallyStartsForQA: Bool
    private var menuBarController: MenuBarController?
    private var workspaceObservers: [NSObjectProtocol] = []
    private var applicationObservers: [NSObjectProtocol] = []

    override init() {
        #if DEBUG
        automaticallyStartsForQA = ProcessInfo.processInfo.arguments.contains(
            "--qa-overlay"
        )
        timerController = automaticallyStartsForQA
            ? TimerController(
                timer: CycleTimer(workDuration: 2, restDuration: 30)
            )
            : TimerController()
        #else
        automaticallyStartsForQA = false
        timerController = TimerController()
        #endif
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        menuBarController = MenuBarController(
            onToggle: { [weak self] in
                self?.timerController.toggle()
            },
            onRestart: { [weak self] in
                self?.timerController.restart()
            },
            onStop: { [weak self] in
                self?.timerController.stop()
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )

        timerController.onChange = { [weak self] snapshot in
            self?.menuBarController?.update(snapshot)
            self?.overlayController.update(snapshot)
        }
        timerController.publishCurrent()
        if automaticallyStartsForQA {
            timerController.toggle()
        }

        observeSystemEvents()
    }

    func applicationWillTerminate(_ notification: Notification) {
        overlayController.hide()

        let workspaceCenter = NSWorkspace.shared.notificationCenter
        workspaceObservers.forEach(workspaceCenter.removeObserver)
        applicationObservers.forEach(
            NotificationCenter.default.removeObserver
        )
    }

    private func observeSystemEvents() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter

        workspaceObservers.append(
            workspaceCenter.addObserver(
                forName: NSWorkspace.didWakeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.timerController.refresh()
                }
            }
        )

        workspaceObservers.append(
            workspaceCenter.addObserver(
                forName: NSWorkspace
                    .accessibilityDisplayOptionsDidChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.overlayController.updateAccessibilityDisplayOptions()
                }
            }
        )

        applicationObservers.append(
            NotificationCenter.default.addObserver(
                forName: NSApplication.didChangeScreenParametersNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.overlayController.repositionIfVisible()
                }
            }
        )

        applicationObservers.append(
            NotificationCenter.default.addObserver(
                forName: .NSSystemClockDidChange,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.timerController.refresh()
                }
            }
        )
    }
}

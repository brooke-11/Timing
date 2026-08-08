import Foundation

@MainActor
public final class TimerController {
    public typealias Now = () -> Date

    private var timer: CycleTimer
    private let now: Now
    private let startsTicker: Bool
    private var ticker: Timer?

    public private(set) var snapshot: CycleSnapshot
    public var onChange: ((CycleSnapshot) -> Void)?

    public init(
        timer: CycleTimer = CycleTimer(),
        now: @escaping Now = Date.init,
        startsTicker: Bool = true
    ) {
        var timer = timer
        self.snapshot = timer.snapshot(at: now())
        self.timer = timer
        self.now = now
        self.startsTicker = startsTicker
    }

    public func publishCurrent() {
        snapshot = timer.snapshot(at: now())
        onChange?(snapshot)
    }

    public func toggle() {
        switch snapshot.mode {
        case .stopped:
            timer.start(at: now())
            startTickerIfNeeded()
        case .running:
            timer.pause(at: now())
            stopTicker()
        case .paused:
            timer.resume(at: now())
            startTickerIfNeeded()
        }
        refresh()
    }

    public func restart() {
        timer.restart(at: now())
        startTickerIfNeeded()
        refresh()
    }

    public func stop() {
        timer.stop()
        stopTicker()
        refresh()
    }

    public func refresh() {
        emit(timer.snapshot(at: now()))
    }

    private func startTickerIfNeeded() {
        guard startsTicker, ticker == nil else { return }

        let ticker = Timer(timeInterval: 1, repeats: true) {
            [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
        ticker.tolerance = 0.1
        self.ticker = ticker
        RunLoop.main.add(ticker, forMode: .common)
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func emit(_ newSnapshot: CycleSnapshot) {
        guard newSnapshot != snapshot else { return }
        snapshot = newSnapshot
        onChange?(newSnapshot)
    }
}

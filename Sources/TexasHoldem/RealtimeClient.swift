import Foundation

public protocol RealtimeDelegate: AnyObject {
    func didReceive(event: ServerEvent)
    func didChange(state: ConnectionState)
}

public enum ConnectionState { case disconnected, connecting, connected }

public protocol Realtime: AnyObject {
    var delegate: RealtimeDelegate? { get set }
    func connect()
    func disconnect()
    func send(intent: ClientIntent)
}

public protocol RealtimeDemo {
    func startDemo()
}

public final class RealtimeClient: Realtime {
    private var seq: Int = 0
    private var heartbeatTimer: Timer?
    public weak var delegate: RealtimeDelegate?

    public init() {}

    public func connect() {
        delegate?.didChange(state: .connecting)
        delegate?.didChange(state: .connected)
        startHeartbeat()
    }

    public func disconnect() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
        delegate?.didChange(state: .disconnected)
    }

    public func send(intent: ClientIntent) {
        _ = intent
    }

    private func startHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.seq += 1
            _ = ClientIntent.Heartbeat(seq: self.seq)
        }
    }
}

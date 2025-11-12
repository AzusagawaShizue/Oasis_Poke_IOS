import Foundation
import Combine

@available(macOS 10.15, iOS 13.0, *)
public final class TexasHoldemStore: ObservableObject, RealtimeDelegate {
    @Published public private(set) var connection: ConnectionState = .disconnected
    @Published public private(set) var table: TableState?
    @Published public private(set) var payouts: [Payout] = []

    private let realtime: Realtime

    public init(realtime: Realtime) {
        self.realtime = realtime
        self.realtime.delegate = self
    }

    public func connect() { realtime.connect() }
    public func disconnect() { realtime.disconnect() }
    public func send(intent: ClientIntent) { realtime.send(intent: intent) }

    public func startDemoIfAvailable() {
        if let demo = realtime as? RealtimeDemo { demo.startDemo() }
    }

    public func didReceive(event: ServerEvent) {
        switch event {
        case .tableUpdate(let state):
            table = state
        case .streetChanged:
            break
        case .payouts(let ps):
            payouts = ps
        case .ack:
            break
        }
    }

    public func didChange(state: ConnectionState) { connection = state }
}

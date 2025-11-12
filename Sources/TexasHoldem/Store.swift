import Foundation
import Combine

@available(macOS 10.15, iOS 13.0, *)
public final class TexasHoldemStore: ObservableObject, RealtimeDelegate {
    @Published public private(set) var connection: ConnectionState = .disconnected
    @Published public private(set) var table: TableState?
    @Published public private(set) var payouts: [Payout] = []
    @Published public private(set) var toActSeat: Int = -1
    @Published public private(set) var message: String?
    @Published public private(set) var timerProgress: Double = 0

    private let realtime: Realtime
    private var engine: TableEngine?
    private var timer: Timer?
    private var meId: String = "A"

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

    public func startGame() {
        let p1 = Player(id: "A", seat: 0, stack: 1000)
        let p2 = Player(id: "B", seat: 1, stack: 1000)
        let players = [p1,p2]
        let meSeat = players.first(where: { $0.id == meId })?.seat ?? 0
        let n = players.count
        let dealerIndex = ((meSeat - 3) % n + n) % n
        engine = TableEngine(players: players, dealerIndex: dealerIndex, smallBlind: 5, bigBlind: 10, rules: BettingRules(minRaise: 10, bigBlind: 10))
        engine?.startHand()
        publishFromEngine()
        startTurnTimer()
    }

    public func onAction(kind: String, amount: Int?) {
        guard let e = engine else { return }
        let idx = e.table.players.firstIndex { $0.id == meId } ?? 0
        if idx != e.toActIndex { message = "未到你行动"; return }
        switch kind {
        case "fold": _ = e.applyAction(playerIndex: idx, type: .fold)
        case "call": _ = e.applyAction(playerIndex: idx, type: .call)
        case "raise": _ = e.applyAction(playerIndex: idx, type: .raise(amount ?? 0))
        default: return
        }
        e.advanceStreetIfRoundClosed()
        publishFromEngine()
        startTurnTimer()
        if e.state == .showdown {
            payouts = e.payouts()
            message = "结算"
        }
    }

    private func publishFromEngine() {
        guard let e = engine else { return }
        let players = e.table.players.map { ps($0, reveal: $0.id == meId) }
        table = TableState(dealerIndex: e.table.dealerIndex, smallBlind: e.table.smallBlind, bigBlind: e.table.bigBlind, street: e.table.street, community: e.table.community, players: players)
        toActSeat = e.toActIndex
    }

    private func ps(_ p: Player, reveal: Bool) -> PlayerState {
        PlayerState(id: p.id, seat: p.seat, stack: p.stack, committed: p.committed, folded: p.folded, allIn: p.allIn, hole: reveal ? p.hole : nil)
    }

    private func startTurnTimer() {
        timer?.invalidate()
        timerProgress = 1.0
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] t in
            guard let self = self else { return }
            self.timerProgress -= 0.05
            if self.timerProgress <= 0 { t.invalidate(); self.onTimeout() }
        }
    }

    private func onTimeout() {
        guard let e = engine else { return }
        let idx = e.toActIndex
        _ = e.applyAction(playerIndex: idx, type: .fold)
        e.advanceStreetIfRoundClosed()
        publishFromEngine()
        startTurnTimer()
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

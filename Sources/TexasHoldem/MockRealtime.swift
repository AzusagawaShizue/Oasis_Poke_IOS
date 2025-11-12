import Foundation

public final class MockRealtime: Realtime, RealtimeDemo {
    public weak var delegate: RealtimeDelegate?
    private var timer: Timer?
    private var table: Table

    public init() {
        let p1 = Player(id: "A", seat: 0, stack: 1000)
        let p2 = Player(id: "B", seat: 1, stack: 1000)
        table = Table(players: [p1, p2], dealerIndex: 0, smallBlind: 5, bigBlind: 10)
    }

    public func connect() {
        delegate?.didChange(state: .connecting)
        delegate?.didChange(state: .connected)
        table.dealHole()
        let state = TableState(dealerIndex: table.dealerIndex, smallBlind: table.smallBlind, bigBlind: table.bigBlind, street: table.street, community: table.community, players: table.players.map { ps($0, revealHole: false) })
        delegate?.didReceive(event: .tableUpdate(state))
    }

    public func disconnect() {
        timer?.invalidate()
        timer = nil
        delegate?.didChange(state: .disconnected)
    }

    public func send(intent: ClientIntent) { }

    public func startDemo() {
        timer?.invalidate()
        var step = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            step += 1
            switch step {
            case 1:
                self.table.dealFlopTurnRiver()
            case 2:
                self.table.dealFlopTurnRiver()
            case 3:
                self.table.dealFlopTurnRiver()
            case 4:
                self.table.players[0].committed = 100
                self.table.players[1].committed = 100
            default:
                self.timer?.invalidate()
                let pays = self.table.showdownPayouts()
                self.delegate?.didReceive(event: .payouts(pays))
                return
            }
            let state = TableState(dealerIndex: self.table.dealerIndex, smallBlind: self.table.smallBlind, bigBlind: self.table.bigBlind, street: self.table.street, community: self.table.community, players: self.table.players.map { self.ps($0, revealHole: false) })
            self.delegate?.didReceive(event: .tableUpdate(state))
        }
    }

    private func ps(_ p: Player, revealHole: Bool) -> PlayerState {
        PlayerState(id: p.id, seat: p.seat, stack: p.stack, committed: p.committed, folded: p.folded, allIn: p.allIn, hole: revealHole ? p.hole : nil)
    }
}


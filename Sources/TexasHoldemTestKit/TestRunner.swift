import Foundation
import TexasHoldem

public struct StepResult { public var passed: Bool; public var details: String; public var durationMs: Double }
public struct RunResult { public var caseName: String; public var passed: Bool; public var stepResults: [StepResult]; public var durationMs: Double }

public final class TestRunner {
    private let codec: TestCaseCodec
    public init(codec: TestCaseCodec = JSONCodec()) { self.codec = codec }

    public func run(url: URL, logger: TestLogger? = nil) throws -> RunResult {
        let tc = try codec.load(from: url)
        let players = tc.initial.players.map { Player(id: $0.id, seat: $0.seat, stack: $0.stack) }
        let engine = TableEngine(players: players, dealerIndex: tc.initial.dealerIndex, smallBlind: tc.initial.smallBlind, bigBlind: tc.initial.bigBlind, rules: BettingRules(minRaise: tc.initial.bigBlind, bigBlind: tc.initial.bigBlind))
        logger?.start(caseName: tc.meta.name)
        let startCase = Date()
        if let ds = tc.initial.deckStrings { DeckInjector.apply(strings: ds, to: engine) }
        engine.startHand()
        logger?.logState(prefix: "after startHand", table: engine.table)
        var results: [StepResult] = []
        var checkpointPass: [Bool] = []
        for (i, step) in tc.steps.enumerated() {
            switch step {
            case .action(let a):
                logger?.log(stepIndex: i, message: "action \(a.type) by \(a.actorId) amount=\(a.amount ?? 0)")
                let idx = engine.table.players.firstIndex { $0.id == a.actorId } ?? engine.toActIndex
                let before = engine.table
                let s = Date()
                let res = applyAction(engine: engine, idx: idx, a: a)
                engine.advanceStreetIfRoundClosed()
                logger?.logState(prefix: "before", table: before)
                logger?.logState(prefix: "after", table: engine.table)
                results.append(StepResult(passed: res.applied, details: res.error ?? "OK", durationMs: Date().timeIntervalSince(s) * 1000))
            case .checkpoint(let cp):
                let s = Date()
                let ok = assert(engine: engine, expected: cp.expected)
                logger?.log(stepIndex: i, message: "checkpoint")
                logger?.logAssertion(result: ok.passed, details: ok.details)
                results.append(StepResult(passed: ok.passed, details: ok.details, durationMs: Date().timeIntervalSince(s) * 1000))
                checkpointPass.append(ok.passed)
            }
        }
        let checkpointsOK = checkpointPass.allSatisfy { $0 }
        let finalPass: Bool
        if let f = tc.final { finalPass = checkpointsOK && comparePayouts(engine: engine, expected: f.payouts) } else { finalPass = checkpointsOK }
        let passedCount = results.filter { $0.passed }.count
        logger?.summary(total: results.count, passed: passedCount, failed: results.count - passedCount)
        logger?.end()
        return RunResult(caseName: tc.meta.name, passed: finalPass, stepResults: results, durationMs: Date().timeIntervalSince(startCase) * 1000)
    }

    private func applyAction(engine: TableEngine, idx: Int, a: ActionStep) -> ActionResult {
        switch a.type {
        case "fold": return engine.applyAction(playerIndex: idx, type: .fold)
        case "call": return engine.applyAction(playerIndex: idx, type: .call)
        case "check": return engine.applyAction(playerIndex: idx, type: .check)
        case "raise": return engine.applyAction(playerIndex: idx, type: .raise(a.amount ?? 0))
        case "timeout": return engine.applyAction(playerIndex: idx, type: .fold)
        default: return ActionResult(applied: false, error: "unknown_action")
        }
    }

    private func assert(engine: TableEngine, expected: ExpectedState) -> StepResult {
        var details: [String] = []
        var pass = true
        if let st = expected.street, st != engine.table.street { pass = false; details.append("street exp=\(st) got=\(engine.table.street)") }
        if let comm = expected.community {
            let got = engine.table.community.map { "\($0.rank.rawValue)\(suitChar($0.suit))" }
            if comm != got { pass = false; details.append("community exp=\(comm) got=\(got)") }
        }
        if let toAct = expected.toActId {
            let id = engine.table.players[engine.toActIndex].id
            if toAct != id { pass = false; details.append("toAct exp=\(toAct) got=\(id)") }
        }
        if let stacks = expected.stacks {
            for (id, exp) in stacks {
                if let p = engine.table.players.first(where: { $0.id == id }), p.stack != exp { pass = false; details.append("stack[\(id)] exp=\(exp) got=\(p.stack)") }
            }
        }
        if let committed = expected.committed {
            for (id, exp) in committed {
                if let p = engine.table.players.first(where: { $0.id == id }), p.committed != exp { pass = false; details.append("committed[\(id)] exp=\(exp) got=\(p.committed)") }
            }
        }
        return StepResult(passed: pass, details: details.joined(separator: "; "), durationMs: 0)
    }

    private func comparePayouts(engine: TableEngine, expected: [Payout]) -> Bool {
        let got = engine.payouts()
        return got.sorted { $0.id < $1.id } == expected.sorted { $0.id < $1.id }
    }

    private func suitChar(_ s: Suit) -> String {
        switch s {
        case .hearts: return "h"
        case .diamonds: return "d"
        case .clubs: return "c"
        case .spades: return "s"
        }
    }
}

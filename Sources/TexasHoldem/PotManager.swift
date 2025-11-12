import Foundation

public struct PotManager {
    public static func computePots(contributions: [String: Int], folded: Set<String>, allInCaps: [String: Int]) -> [Pot] {
        let active = contributions.filter { !folded.contains($0.key) }
        if active.isEmpty { return [] }
        var caps = Array(Set(allInCaps.values)).sorted()
        if caps.isEmpty { caps = [active.values.max() ?? 0] }
        var pots: [Pot] = []
        var prevCap = 0
        for cap in caps {
            var amt = 0
            var elig = Set<String>()
            for (pid, contrib) in active {
                let contribToSegment = max(0, min(contrib, cap) - prevCap)
                if contribToSegment > 0 {
                    amt += contribToSegment
                    if contrib >= cap { elig.insert(pid) }
                    else { elig.insert(pid) }
                }
            }
            if amt > 0 { pots.append(Pot(amount: amt, eligible: elig)) }
            prevCap = cap
        }
        let maxContrib = active.values.max() ?? 0
        if maxContrib > prevCap {
            var amt = 0
            var elig = Set<String>()
            for (pid, contrib) in active {
                let seg = max(0, contrib - prevCap)
                if seg > 0 {
                    amt += seg
                    elig.insert(pid)
                }
            }
            if amt > 0 { pots.append(Pot(amount: amt, eligible: elig)) }
        }
        return pots
    }
}


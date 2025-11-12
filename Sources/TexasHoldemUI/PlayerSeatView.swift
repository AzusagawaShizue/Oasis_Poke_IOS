import SwiftUI
import TexasHoldem

public struct PlayerSeatView: View {
    public let player: PlayerState
    public init(player: PlayerState) { self.player = player }
    public var body: some View {
        VStack(spacing: 4) {
            Text("座位\(player.seat)").font(.caption)
            HStack(spacing: 8) {
                Text("$\(player.stack)")
                Text("投\(player.committed)")
            }
            .font(.footnote)
            .foregroundColor(player.folded ? .gray : .primary)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 8).fill(player.folded ? Color.gray.opacity(0.2) : Color.blue.opacity(0.15)))
    }
}


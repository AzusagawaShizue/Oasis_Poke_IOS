import SwiftUI
import TexasHoldem

public struct TableView: View {
    @ObservedObject var store: TexasHoldemStore
    public init(store: TexasHoldemStore) { self.store = store }
    public var body: some View {
        VStack(spacing: 12) {
            if let players = store.table?.players {
                HStack {
                    ForEach(Array(players.enumerated()), id: \.offset) { item in
                        PlayerSeatView(player: item.element)
                    }
                }
            }
            if let community = store.table?.community {
                HStack {
                    ForEach(Array(community.enumerated()), id: \.offset) { item in
                        CardView(card: item.element)
                    }
                }
            }
            HStack {
                Button("弃") {
                    let payload = ClientIntent.ActionPayload(kind: "fold", amount: nil)
                    let action = ClientIntent.Action(id: "me", payload: payload)
                    store.send(intent: .action(action))
                }
                Button("跟") {
                    let payload = ClientIntent.ActionPayload(kind: "call", amount: nil)
                    let action = ClientIntent.Action(id: "me", payload: payload)
                    store.send(intent: .action(action))
                }
                Button("加注") {
                    let payload = ClientIntent.ActionPayload(kind: "raise", amount: 20)
                    let action = ClientIntent.Action(id: "me", payload: payload)
                    store.send(intent: .action(action))
                }
            }
        }
        .padding()
    }
}

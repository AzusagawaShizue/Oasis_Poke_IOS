import SwiftUI
import TexasHoldem

public struct TableView: View {
    @ObservedObject var store: TexasHoldemStore
    @State private var raiseAmount: String = "20"
    public init(store: TexasHoldemStore) { self.store = store }
    public var body: some View {
        VStack(spacing: 12) {
            let mySeat = store.table?.players.first(where: { $0.id == "A" })?.seat ?? -1
            let isMyTurn = mySeat == store.toActSeat
            if let my = store.table?.players.first(where: { $0.id == "A" }), let hole = my.hole {
                HStack {
                    ForEach(Array(hole.enumerated()), id: \.offset) { item in
                        CardView(card: item.element)
                    }
                }
            }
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
                Button("弃") { store.onAction(kind: "fold", amount: nil) }.disabled(!isMyTurn)
                Button("跟") { store.onAction(kind: "call", amount: nil) }.disabled(!isMyTurn)
                TextField("加注", text: $raiseAmount)
                    .frame(width: 60)
                    .textFieldStyle(.roundedBorder)
                Button("加注") { store.onAction(kind: "raise", amount: Int(raiseAmount)) }.disabled(!isMyTurn)
            }
            ProgressView(value: store.timerProgress)
                .frame(width: 200)
            if let msg = store.message { Text(msg) }
        }
        .padding()
        .onAppear { store.startGame() }
    }
}

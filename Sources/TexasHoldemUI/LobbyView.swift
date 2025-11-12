import SwiftUI
import TexasHoldem

public struct LobbyView: View {
    @ObservedObject var store: TexasHoldemStore
    public init(store: TexasHoldemStore) { self.store = store }
    public var body: some View {
        VStack(spacing: 16) {
            Text("大厅")
            Button("快速匹配") { store.connect(); store.startDemoIfAvailable() }
            NavigationLink("进入牌桌", destination: TableView(store: store))
        }
        .navigationTitle("德州扑克")
        .padding()
    }
}

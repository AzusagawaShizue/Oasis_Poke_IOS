import SwiftUI
import TexasHoldem

public struct LobbyView: View {
    @ObservedObject var store: TexasHoldemStore
    @State private var goToTable: Bool = false
    public init(store: TexasHoldemStore) { self.store = store }
    public var body: some View {
        VStack(spacing: 16) {
            Text("大厅")
            Button("快速匹配") { store.connect(); store.startDemoIfAvailable() }
            NavigationLink("进入牌桌", destination: TableView(store: store))
            NavigationLink(destination: TableView(store: store), isActive: $goToTable) { EmptyView() }
        }
        .navigationTitle("德州扑克")
        .padding()
        .onChange(of: store.connection) { v in
            if v == .connected { goToTable = true }
        }
    }
}

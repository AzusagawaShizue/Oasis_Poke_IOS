import SwiftUI
import TexasHoldem

public struct RootView: View {
    private let store: TexasHoldemStore
    public init(store: TexasHoldemStore) { self.store = store }
    public var body: some View {
        NavigationView { LobbyView(store: store) }
    }
}


import SwiftUI
import TexasHoldem
import TexasHoldemUI

@main
struct TexasHoldemApp: App {
    var body: some Scene {
        WindowGroup {
            let store = TexasHoldemStore(realtime: MockRealtime())
            RootView(store: store)
        }
    }
}


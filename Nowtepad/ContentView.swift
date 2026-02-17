import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: NowtepadStore

    var body: some View {
        NavigationStack {
            ManagementView()
                .navigationDestination(for: UUID.self) { nowtepadID in
                    NowtepadViewerView(nowtepadID: nowtepadID)
                }
        }
    }
}

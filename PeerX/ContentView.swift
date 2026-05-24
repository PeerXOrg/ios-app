import SwiftUI
import PeerXCore

struct ContentView: View {
    var body: some View {
        MainFlowView(requiresBiometric: true)
    }
}

#Preview {
    ContentView()
}

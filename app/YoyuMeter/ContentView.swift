import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        SignsView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self, Sign.self, SignCheck.self], inMemory: true)
}

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        SignsView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self, Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self], inMemory: true)
}

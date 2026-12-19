import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        Text("よゆうメーター")
            .font(.largeTitle)
            .padding()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

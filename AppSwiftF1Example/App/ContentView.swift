import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Single", systemImage: "gauge.with.needle") {
                NavigationStack {
                    SingleDriverView()
                }
            }

            Tab("Compare", systemImage: "arrow.left.arrow.right") {
                NavigationStack {
                    ComparisonView()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

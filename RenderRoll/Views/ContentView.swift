import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                RollsGridView()
            }
            .tabItem {
                Label("Rolls", systemImage: "square.grid.2x2.fill")
            }

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .preferredColorScheme(.dark)
    }
}

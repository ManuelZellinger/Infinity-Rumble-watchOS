import SwiftUI

struct WatchRootView: View {
    var body: some View {
        TabView {
            WatchArenaView()
                .tabItem { Label("Play", systemImage: "flame.fill") }
            WatchMenuView()
                .tabItem { Label("Menu", systemImage: "list.bullet") }
        }
    }
}

struct WatchMenuView: View {
    var body: some View {
        List {
            Text("Infinity Rumble")
                .font(.headline)
            Text("Crown = Zielen")
            Text("Tippen = Schießen")
            Text("Action Button = Quick Fire")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .navigationTitle("IR")
    }
}

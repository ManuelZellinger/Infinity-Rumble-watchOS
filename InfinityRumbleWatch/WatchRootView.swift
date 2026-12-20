import SwiftUI

struct WatchRootView: View {
    var body: some View {
        TabView {
            WatchPlayHub()
                .tabItem { Label("Play", systemImage: "flame.fill") }
            WatchStatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
            WatchHelpView()
                .tabItem { Label("Info", systemImage: "info.circle") }
        }
        .tabViewStyle(.verticalPage)
    }
}

struct WatchPlayHub: View {
    @AppStorage("watchMode") private var mode = "box"
    @State private var inMatch = false

    var body: some View {
        if inMatch {
            WatchArenaView(mode: mode) { inMatch = false }
        } else {
            List {
                Section("Modus") {
                    modeRow("box", "Box", "hand.raised.fill")
                    modeRow("block", "Schießen", "target")
                    modeRow("colorFight", "Farbe", "paintpalette.fill")
                }
                Button {
                    WKInterfaceDevice.current().play(.start)
                    inMatch = true
                } label: {
                    Label("Start", systemImage: "play.fill")
                }
                .listItemTint(.cyan)
            }
            .navigationTitle("Rumble")
        }
    }

    private func modeRow(_ id: String, _ title: String, _ icon: String) -> some View {
        Button {
            mode = id
            WKInterfaceDevice.current().play(.click)
        } label: {
            HStack {
                Label(title, systemImage: icon)
                Spacer()
                if mode == id { Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan) }
            }
        }
    }
}

struct WatchStatsView: View {
    @AppStorage("watchBuckets") private var buckets = 0
    @AppStorage("watchWins") private var wins = 0

    var body: some View {
        List {
            LabeledContent("Kübel", value: "\(buckets)")
            LabeledContent("Siege", value: "\(wins)")
            Text("Sync mit iPhone bei geöffneter App")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Stats")
    }
}

struct WatchHelpView: View {
    var body: some View {
        List {
            Text("Digital Crown = drehen / zielen")
            Text("Tap = Schuss / Schlag")
            Text("Action Button = Quick Fire")
            Text("Lange drücken = Schild (falls an)")
            Text("Volle 3D-Arena: Vision Pro")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Steuerung")
    }
}

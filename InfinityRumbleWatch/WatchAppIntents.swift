import AppIntents

/// Action Button / Shortcuts: quick fire signal (opens app / performs intent).
struct QuickFireIntent: AppIntent {
    static var title: LocalizedStringResource = "Quick Fire"
    static var description = IntentDescription("Fire in Infinity Rumble on Apple Watch.")

    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        WatchFireBridge.requestFire = true
        return .result()
    }
}

struct WatchShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QuickFireIntent(),
            phrases: [
                "Fire in \(.applicationName)",
                "Schießen in \(.applicationName)"
            ],
            shortTitle: "Fire",
            systemImageName: "flame.fill"
        )
    }
}

enum WatchFireBridge {
    static var requestFire = false
}

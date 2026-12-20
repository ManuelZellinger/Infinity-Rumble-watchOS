import WatchKit

enum WatchFX {
    static func shot() {
        let d = WKInterfaceDevice.current()
        d.play(.click)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) { d.play(.directionUp) }
    }

    static func hit() { WKInterfaceDevice.current().play(.notification) }
    static func win() { WKInterfaceDevice.current().play(.success) }
    static func lose() { WKInterfaceDevice.current().play(.failure) }
    static func select() { WKInterfaceDevice.current().play(.click) }
    static func start() { WKInterfaceDevice.current().play(.start) }
}

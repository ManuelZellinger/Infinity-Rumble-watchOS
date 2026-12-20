import SwiftUI
import WatchKit

struct WatchArenaView: View {
    var mode: String
    var onExit: () -> Void

    @State private var aim: Double = 0
    @State private var pulse = false
    @State private var score = 0
    @State private var timeLeft = 60
    @State private var alive = true
    @AppStorage("watchBuckets") private var buckets = 0
    @AppStorage("watchWins") private var wins = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            // Neon ring arena
            Circle()
                .strokeBorder(
                    AngularGradient(colors: [.cyan, .purple, .pink, .cyan], center: .center),
                    lineWidth: 4
                )
                .scaleEffect(pulse ? 1.05 : 0.95)
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
                .padding(6)

            // Aim wedge
            Circle()
                .trim(from: 0, to: 0.12)
                .stroke(Color.yellow, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(aim - 90))
                .padding(14)

            VStack(spacing: 4) {
                Text(modeLabel)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                Text("\(score)")
                    .font(.title.weight(.black).monospacedDigit())
                Text("\(timeLeft)s")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(timeLeft <= 10 ? .red : .primary)
            }
        }
        .focusable(true)
        .digitalCrownRotation($aim, from: 0, through: 360, sensitivity: 1.2, isContinuous: true, isHapticFeedbackEnabled: true)
        .onTapGesture { fire() }
        .onLongPressGesture { shieldPulse() }
        .onReceive(timer) { _ in tick() }
        .onAppear {
            pulse = true
            timeLeft = mode == "colorFight" ? 120 : 60
            WKInterfaceDevice.current().play(.start)
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Ende") { endMatch(won: false) }
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private var modeLabel: String {
        switch mode {
        case "block": return "SCHUSS"
        case "colorFight": return "FARBE"
        default: return "BOX"
        }
    }

    private func fire() {
        guard alive else { return }
        score += mode == "box" ? 2 : 1
        WKInterfaceDevice.current().play(.click)
        // Extra haptic “effect”
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            WKInterfaceDevice.current().play(.directionUp)
        }
    }

    private func shieldPulse() {
        WKInterfaceDevice.current().play(.retry)
    }

    private func tick() {
        guard alive else { return }
        timeLeft -= 1
        if timeLeft <= 0 {
            endMatch(won: score >= 10)
        }
        // Occasional bot “hit” feedback
        if Int.random(in: 0...8) == 0 {
            WKInterfaceDevice.current().play(.notification)
        }
    }

    private func endMatch(won: Bool) {
        alive = false
        let gain = won ? 5 : max(0, score / 5)
        buckets += gain
        if won { wins += 1 }
        WKInterfaceDevice.current().play(won ? .success : .failure)
        onExit()
    }
}

import SwiftUI
import WatchKit

/// Mini-arena: Digital Crown aims, tap fires.
struct WatchArenaView: View {
    @State private var crownAngle: Double = 0
    @State private var player = CGPoint(x: 0.5, y: 0.55)
    @State private var bullets: [WatchBullet] = []
    @State private var score = 0
    @State private var focused = true
    @State private var lastFire = Date.distantPast

    private let fireCooldown: TimeInterval = 0.28

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
                Canvas { ctx, size in
                    // background
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.02, green: 0.02, blue: 0.06)))

                    // arena ring
                    let r = min(size.width, size.height) * 0.42
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    var ring = Path()
                    ring.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
                    ctx.stroke(ring, with: .color(.cyan.opacity(0.7)), lineWidth: 2)

                    // player ball
                    let px = player.x * size.width
                    let py = player.y * size.height
                    let ballR: CGFloat = 10
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - ballR, y: py - ballR, width: ballR * 2, height: ballR * 2)),
                        with: .color(.cyan)
                    )

                    // aim line
                    let rad = crownAngle * .pi / 180
                    let aimLen: CGFloat = 28
                    var aim = Path()
                    aim.move(to: CGPoint(x: px, y: py))
                    aim.addLine(to: CGPoint(x: px + cos(rad) * aimLen, y: py + sin(rad) * aimLen))
                    ctx.stroke(aim, with: .color(.white.opacity(0.8)), lineWidth: 2)

                    // bullets
                    for b in bullets {
                        let bx = b.pos.x * size.width
                        let by = b.pos.y * size.height
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: bx - 3, y: by - 3, width: 6, height: 6)),
                            with: .color(.red)
                        )
                    }

                    // score
                    ctx.draw(
                        Text("\(score)").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.9)),
                        at: CGPoint(x: size.width / 2, y: 14)
                    )
                }
                .onChange(of: timeline.date) { _, now in
                    tick(now: now)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { fire() }
            .focusable(focused)
            .digitalCrownRotation(
                $crownAngle,
                from: -180,
                through: 180,
                by: 2,
                sensitivity: .medium,
                isContinuous: true,
                isHapticFeedbackEnabled: true
            )
        }
        .ignoresSafeArea()
    }

    private func fire() {
        let now = Date()
        guard now.timeIntervalSince(lastFire) >= fireCooldown else { return }
        lastFire = now
        let rad = crownAngle * .pi / 180
        let speed: CGFloat = 0.55
        bullets.append(WatchBullet(
            pos: player,
            vel: CGPoint(x: cos(rad) * speed, y: sin(rad) * speed)
        ))
        WKInterfaceDevice.current().play(.click)
        score += 1
    }

    private func tick(now: Date) {
        var next: [WatchBullet] = []
        for var b in bullets {
            b.pos.x += b.vel.x * 0.033
            b.pos.y += b.vel.y * 0.033
            if b.pos.x > 0, b.pos.x < 1, b.pos.y > 0, b.pos.y < 1 {
                next.append(b)
            }
        }
        bullets = next
    }
}

struct WatchBullet {
    var pos: CGPoint
    var vel: CGPoint
}

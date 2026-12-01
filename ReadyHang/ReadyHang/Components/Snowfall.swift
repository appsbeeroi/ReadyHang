import SwiftUI

struct SnowfallView: View {
    var count = 46
    var speed: Double = 1

    private struct Flake {
        let x: Double
        let size: Double
        let drift: Double
        let speed: Double
        let phase: Double
        let alpha: Double
    }

    private let flakes: [Flake]

    init(count: Int = 46, speed: Double = 1) {
        self.count = count
        self.speed = speed
        var generator = SeededGenerator(seed: UInt64(count * 7919))
        flakes = (0..<count).map { _ in
            Flake(
                x: Double.random(in: 0...1, using: &generator),
                size: Double.random(in: 1.6...4.6, using: &generator),
                drift: Double.random(in: 8...26, using: &generator),
                speed: Double.random(in: 0.035...0.09, using: &generator),
                phase: Double.random(in: 0...1, using: &generator),
                alpha: Double.random(in: 0.25...0.8, using: &generator)
            )
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate * speed
                for flake in flakes {
                    let progress = (flake.phase + time * flake.speed).truncatingRemainder(dividingBy: 1)
                    let y = progress * (size.height + 20) - 10
                    let x = flake.x * size.width + sin(time * 0.8 + flake.phase * 9) * flake.drift
                    let rect = CGRect(x: x, y: y, width: flake.size, height: flake.size)
                    context.opacity = flake.alpha
                    context.fill(Path(ellipseIn: rect), with: .color(.white))
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

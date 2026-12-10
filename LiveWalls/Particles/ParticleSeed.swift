import CoreGraphics

/// The fixed, random-but-reproducible properties of one particle. Motion at
/// a given moment is a pure function of (seed, time) — see `WeatherScene` —
/// so the exact same seeds array can drive both the live looping preview and
/// the frame-by-frame video export.
struct ParticleSeed {
    let x0: CGFloat
    let y0: CGFloat
    let speed: CGFloat
    let size: CGFloat
    let opacity: Double
    let swayAmount: CGFloat
    let swayFreq: CGFloat
    let phase: CGFloat

    static func generate(count: Int, effect: SceneEffect, seed: UInt64 = 1) -> [ParticleSeed] {
        var rng = SeededGenerator(seed: effect == .snow ? seed : seed &+ 1000)
        return (0..<count).map { _ in
            switch effect {
            case .snow:
                return ParticleSeed(
                    x0: CGFloat.random(in: 0...1, using: &rng),
                    y0: CGFloat.random(in: 0...1, using: &rng),
                    speed: CGFloat.random(in: 0.015...0.05, using: &rng),
                    size: CGFloat.random(in: 2...5, using: &rng),
                    opacity: Double.random(in: 0.4...0.95, using: &rng),
                    swayAmount: CGFloat.random(in: 0.01...0.035, using: &rng),
                    swayFreq: CGFloat.random(in: 0.3...0.9, using: &rng),
                    phase: CGFloat.random(in: 0...(2 * .pi), using: &rng)
                )
            case .rain:
                return ParticleSeed(
                    x0: CGFloat.random(in: 0...1, using: &rng),
                    y0: CGFloat.random(in: 0...1, using: &rng),
                    speed: CGFloat.random(in: 0.5...0.9, using: &rng),
                    size: CGFloat.random(in: 1...2, using: &rng),
                    opacity: Double.random(in: 0.3...0.75, using: &rng),
                    swayAmount: 0,
                    swayFreq: 0,
                    phase: 0
                )
            }
        }
    }
}

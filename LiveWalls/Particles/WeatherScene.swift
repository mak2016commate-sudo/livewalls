import SwiftUI

/// Pure drawing logic shared by the live preview (`WeatherParticlesView`,
/// driven by wall-clock time via `TimelineView`) and the offline frame
/// renderer used for video export (`WeatherStillFrame`, driven by an
/// explicit `time` value). Keeping this in one place means the exported
/// video always matches what the user saw in the preview.
enum WeatherScene {
    static func draw(effect: SceneEffect, seeds: [ParticleSeed], time: TimeInterval, size: CGSize, context: inout GraphicsContext) {
        for seed in seeds {
            drawParticle(seed: seed, effect: effect, time: time, size: size, context: &context)
        }
    }

    private static func drawParticle(seed: ParticleSeed, effect: SceneEffect, time: TimeInterval, size: CGSize, context: inout GraphicsContext) {
        // y cycles through roughly -0.1...1.1 so particles fade in above the
        // top edge and loop back after leaving the bottom edge.
        let rawCycle = (seed.y0 + CGFloat(time) * seed.speed).truncatingRemainder(dividingBy: 1.2)
        let cycle = rawCycle < 0 ? rawCycle + 1.2 : rawCycle
        let y = cycle - 0.1

        let sway: CGFloat = effect == .snow
            ? sin(CGFloat(time) * seed.swayFreq + seed.phase) * seed.swayAmount
            : 0
        var x = (seed.x0 + sway).truncatingRemainder(dividingBy: 1)
        if x < 0 { x += 1 }

        let point = CGPoint(x: x * size.width, y: y * size.height)

        switch effect {
        case .snow:
            let rect = CGRect(x: point.x - seed.size / 2, y: point.y - seed.size / 2, width: seed.size, height: seed.size)
            context.opacity = seed.opacity
            context.fill(Path(ellipseIn: rect), with: .color(.white))
        case .rain:
            let length = seed.size * 11
            var path = Path()
            path.move(to: point)
            path.addLine(to: CGPoint(x: point.x - length * 0.12, y: point.y + length))
            context.opacity = seed.opacity * 0.8
            context.stroke(path, with: .color(Color(white: 0.85)), lineWidth: max(1, seed.size * 0.6))
        }
    }
}

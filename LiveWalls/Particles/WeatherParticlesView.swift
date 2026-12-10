import SwiftUI

/// Live, continuously animating snow or rain, drawn with Canvas inside a
/// TimelineView so it stays smooth without any manually-managed timers or
/// mutable particle arrays (seeds are generated once and are otherwise
/// immutable — motion comes entirely from `WeatherScene.draw`'s time input).
struct WeatherParticlesView: View {
    let effect: SceneEffect
    let particleCount: Int
    private let seeds: [ParticleSeed]

    init(effect: SceneEffect, particleCount: Int = 140) {
        self.effect = effect
        self.particleCount = particleCount
        self.seeds = ParticleSeed.generate(count: particleCount, effect: effect)
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                WeatherScene.draw(
                    effect: effect,
                    seeds: seeds,
                    time: timeline.date.timeIntervalSinceReferenceDate,
                    size: size,
                    context: &context
                )
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

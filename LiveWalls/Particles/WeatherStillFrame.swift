import SwiftUI

/// A single, non-animated frame of a weather scene (background gradient +
/// particles) at an explicit point in time. `WallpaperExporter` renders a
/// sequence of these off-screen with `ImageRenderer` to build the exported
/// video, so the export matches the live preview frame for frame.
struct WeatherStillFrame: View {
    let effect: SceneEffect
    let seeds: [ParticleSeed]
    let time: TimeInterval
    let size: CGSize
    let topColor: Color
    let bottomColor: Color

    var body: some View {
        ZStack {
            LinearGradient(colors: [topColor, bottomColor], startPoint: .top, endPoint: .bottom)
            Canvas { context, canvasSize in
                WeatherScene.draw(effect: effect, seeds: seeds, time: time, size: canvasSize, context: &context)
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

import SwiftUI

enum WallpaperKind: Equatable {
    case staticImage
    case liveScene
}

/// A single wallpaper shown on the posterboard. Static wallpapers reference a
/// generated image in the asset catalog; live scenes are rendered procedurally
/// by `WeatherParticlesView` using `effect`. Identifiable is all `ForEach`
/// and `.sheet(item:)` need, so this deliberately doesn't conform to
/// Hashable (that would also require `Color` to be Hashable).
struct Wallpaper: Identifiable {
    let id: String
    let title: String
    let kind: WallpaperKind
    let imageName: String?
    let effect: SceneEffect?
    let topColor: Color
    let bottomColor: Color
}

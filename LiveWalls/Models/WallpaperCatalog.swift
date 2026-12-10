import SwiftUI

/// All wallpapers available on the posterboard. Everything here is original —
/// generated procedurally (see scripts/generate_wallpapers.py) or rendered
/// live in-app — nothing is sourced from the internet.
enum WallpaperCatalog {
    static let liveWallpapers: [Wallpaper] = [
        Wallpaper(
            id: "live-snow",
            title: "Снегопад",
            kind: .liveScene,
            imageName: nil,
            effect: .snow,
            topColor: Color(red: 0.03, green: 0.05, blue: 0.12),
            bottomColor: .black
        ),
        Wallpaper(
            id: "live-rain",
            title: "Дождь",
            kind: .liveScene,
            imageName: nil,
            effect: .rain,
            topColor: Color(red: 0.02, green: 0.03, blue: 0.08),
            bottomColor: .black
        ),
    ]

    static let staticWallpapers: [Wallpaper] = [
        Wallpaper(
            id: "aurora-violet",
            title: "Aurora Violet",
            kind: .staticImage,
            imageName: "wall_aurora_violet",
            effect: nil,
            topColor: Color(red: 0.02, green: 0.01, blue: 0.05),
            bottomColor: .black
        ),
        Wallpaper(
            id: "midnight-gold",
            title: "Midnight Gold",
            kind: .staticImage,
            imageName: "wall_midnight_gold",
            effect: nil,
            topColor: Color(red: 0.03, green: 0.02, blue: 0.02),
            bottomColor: .black
        ),
        Wallpaper(
            id: "neon-wave",
            title: "Neon Wave",
            kind: .staticImage,
            imageName: "wall_neon_wave",
            effect: nil,
            topColor: Color(red: 0.02, green: 0.03, blue: 0.08),
            bottomColor: .black
        ),
        Wallpaper(
            id: "galaxy-dust",
            title: "Galaxy Dust",
            kind: .staticImage,
            imageName: "wall_galaxy_dust",
            effect: nil,
            topColor: Color(red: 0.01, green: 0.0, blue: 0.09),
            bottomColor: .black
        ),
        Wallpaper(
            id: "mono-lines",
            title: "Mono Lines",
            kind: .staticImage,
            imageName: "wall_mono_lines",
            effect: nil,
            topColor: Color(white: 0.07),
            bottomColor: .black
        ),
        Wallpaper(
            id: "sunset-glass",
            title: "Sunset Glass",
            kind: .staticImage,
            imageName: "wall_sunset_glass",
            effect: nil,
            topColor: Color(red: 0.17, green: 0.06, blue: 0.33),
            bottomColor: Color(red: 0.98, green: 0.66, blue: 0.29)
        ),
        Wallpaper(
            id: "emerald-flow",
            title: "Emerald Flow",
            kind: .staticImage,
            imageName: "wall_emerald_flow",
            effect: nil,
            topColor: Color(red: 0.01, green: 0.1, blue: 0.07),
            bottomColor: .black
        ),
        Wallpaper(
            id: "ice-crystal",
            title: "Ice Crystal",
            kind: .staticImage,
            imageName: "wall_ice_crystal",
            effect: nil,
            topColor: Color(red: 0.04, green: 0.1, blue: 0.18),
            bottomColor: Color(red: 0.01, green: 0.02, blue: 0.05)
        ),
    ]

    static var all: [Wallpaper] { liveWallpapers + staticWallpapers }
}

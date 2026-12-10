import Foundation
import Combine

/// App-wide settings and the id of the wallpaper currently marked as
/// "applied" on the posterboard. Backed by plain UserDefaults reads/writes
/// (not @AppStorage) so changes reliably publish through Combine when
/// AppState is used as an ObservableObject.
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var defaultEffect: SceneEffect {
        didSet { UserDefaults.standard.set(defaultEffect.rawValue, forKey: Keys.defaultEffect) }
    }

    @Published var appliedWallpaperID: String? {
        didSet {
            if let id = appliedWallpaperID {
                UserDefaults.standard.set(id, forKey: Keys.appliedWallpaperID)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.appliedWallpaperID)
            }
        }
    }

    /// Multiplier applied to the base particle count of every scene (0.5...1.6).
    @Published var particleDensity: Double {
        didSet { UserDefaults.standard.set(particleDensity, forKey: Keys.particleDensity) }
    }

    private enum Keys {
        static let defaultEffect = "defaultEffect"
        static let appliedWallpaperID = "appliedWallpaperID"
        static let particleDensity = "particleDensity"
    }

    private init() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: Keys.defaultEffect), let effect = SceneEffect(rawValue: raw) {
            defaultEffect = effect
        } else {
            defaultEffect = .snow
        }
        appliedWallpaperID = defaults.string(forKey: Keys.appliedWallpaperID)
        let storedDensity = defaults.double(forKey: Keys.particleDensity)
        particleDensity = storedDensity == 0 ? 1.0 : storedDensity
    }

    func reset() {
        appliedWallpaperID = nil
    }

    func scaledCount(_ base: Int) -> Int {
        max(10, Int(Double(base) * particleDensity))
    }
}

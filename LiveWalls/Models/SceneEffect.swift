import Foundation

/// The two animated weather effects the app can render and export.
enum SceneEffect: String, CaseIterable, Identifiable, Codable, Hashable {
    case snow
    case rain

    var id: String { rawValue }

    var title: String {
        switch self {
        case .snow: return "Снег"
        case .rain: return "Дождь"
        }
    }
}

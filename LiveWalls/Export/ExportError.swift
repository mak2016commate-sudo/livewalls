import Foundation

enum ExportError: LocalizedError {
    case photoAccessDenied
    case renderFailed

    var errorDescription: String? {
        switch self {
        case .photoAccessDenied:
            return "Нет доступа к Фото. Разреши доступ в Настройках → LiveWalls → Фото."
        case .renderFailed:
            return "Не удалось подготовить изображение. Попробуй ещё раз."
        }
    }
}

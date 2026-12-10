import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            List {
                Section("Эффект по умолчанию") {
                    Picker("Эффект", selection: $appState.defaultEffect) {
                        ForEach(SceneEffect.allCases) { effect in
                            Text(effect.title).tag(effect)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text("Этот эффект идёт фоном на экране загрузки.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Плотность частиц") {
                    Slider(value: $appState.particleDensity, in: 0.5...1.6, step: 0.1)
                    Text("Текущая: \(Int(appState.particleDensity * 100))%")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Текущие обои") {
                    if let id = appState.appliedWallpaperID,
                       let wallpaper = WallpaperCatalog.all.first(where: { $0.id == id }) {
                        Text(wallpaper.title)
                    } else {
                        Text("Не выбраны")
                            .foregroundStyle(.secondary)
                    }
                    Button("Сбросить", role: .destructive) {
                        appState.reset()
                    }
                    .disabled(appState.appliedWallpaperID == nil)
                }

                Section("О приложении") {
                    LabeledContent("Версия", value: "1.0")
                    Text("Все обои созданы оригинально внутри приложения — ничего не скачивается из интернета.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Настройки")
        }
    }
}

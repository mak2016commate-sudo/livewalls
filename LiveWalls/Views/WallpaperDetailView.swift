import SwiftUI

struct WallpaperDetailView: View {
    let wallpaper: Wallpaper
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @StateObject private var exporter = WallpaperExporter()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [wallpaper.topColor, wallpaper.bottomColor], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                if let effect = wallpaper.effect {
                    WeatherParticlesView(effect: effect, particleCount: appState.scaledCount(160))
                        .ignoresSafeArea()
                } else if let name = wallpaper.imageName {
                    Image(name)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                }

                LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack {
                    Spacer()
                    VStack(spacing: 12) {
                        if let message = exporter.statusMessage {
                            Text(message)
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                        }
                        Button(action: apply) {
                            HStack {
                                if exporter.isWorking {
                                    ProgressView()
                                        .tint(.black)
                                } else {
                                    Text("Применить")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(.vertical, 14)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .foregroundStyle(.black)
                        .disabled(exporter.isWorking)
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle(wallpaper.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func apply() {
        exporter.apply(wallpaper: wallpaper) { success in
            if success {
                appState.appliedWallpaperID = wallpaper.id
            }
        }
    }
}

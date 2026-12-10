import SwiftUI

struct PosterboardView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selected: Wallpaper?

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(WallpaperCatalog.all) { wallpaper in
                        WallpaperTile(wallpaper: wallpaper, isApplied: appState.appliedWallpaperID == wallpaper.id)
                            .onTapGesture { selected = wallpaper }
                    }
                }
                .padding(16)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Постерборд")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        appState.reset()
                    } label: {
                        Label("Сбросить", systemImage: "arrow.counterclockwise")
                    }
                    .disabled(appState.appliedWallpaperID == nil)
                }
            }
            .sheet(item: $selected) { wallpaper in
                WallpaperDetailView(wallpaper: wallpaper)
            }
        }
    }
}

private struct WallpaperTile: View {
    @EnvironmentObject private var appState: AppState
    let wallpaper: Wallpaper
    let isApplied: Bool

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [wallpaper.topColor, wallpaper.bottomColor], startPoint: .top, endPoint: .bottom))
                .aspectRatio(0.62, contentMode: .fit)
                .overlay { thumbnailContent }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 2) {
                Text(wallpaper.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                if wallpaper.kind == .liveScene {
                    Label("Живые", systemImage: "waveform.path")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .padding(10)
        }
        .overlay(alignment: .topTrailing) {
            if isApplied {
                Image(systemName: "checkmark.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .green)
                    .padding(8)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var thumbnailContent: some View {
        switch wallpaper.kind {
        case .staticImage:
            if let name = wallpaper.imageName {
                Image(name)
                    .resizable()
                    .scaledToFill()
            }
        case .liveScene:
            if let effect = wallpaper.effect {
                WeatherParticlesView(effect: effect, particleCount: appState.scaledCount(36))
            }
        }
    }
}

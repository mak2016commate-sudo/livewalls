import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            PosterboardView()
                .tabItem { Label("Обои", systemImage: "square.grid.2x2.fill") }
            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
        }
        .tint(.white)
        .preferredColorScheme(.dark)
    }
}

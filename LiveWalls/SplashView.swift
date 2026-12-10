import SwiftUI

/// Launch animation: black background, falling snow or rain (whichever the
/// user picked as default in Settings) behind the app icon, then a fade into
/// the main posterboard.
struct SplashView: View {
    @EnvironmentObject private var appState: AppState
    @State private var isActive = false
    @State private var iconScale: CGFloat = 0.85
    @State private var iconOpacity: Double = 0

    var body: some View {
        if isActive {
            ContentView()
                .transition(.opacity)
        } else {
            ZStack {
                Color.black.ignoresSafeArea()
                WeatherParticlesView(effect: appState.defaultEffect, particleCount: appState.scaledCount(130))
                    .ignoresSafeArea()
                VStack(spacing: 14) {
                    Image("AppIconGlyph")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 84, height: 84)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: .white.opacity(0.25), radius: 18)
                    Text("LiveWalls")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .scaleEffect(iconScale)
                .opacity(iconOpacity)
            }
            .onAppear(perform: animateIn)
        }
    }

    private func animateIn() {
        withAnimation(.easeOut(duration: 0.6)) {
            iconScale = 1.0
            iconOpacity = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isActive = true
            }
        }
    }
}

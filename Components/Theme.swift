import SwiftUI

/// App-wide colors and the shared background.
enum Theme {
    static let emerald = Color(red: 0.10, green: 0.82, blue: 0.58)
    static let blue = Color(red: 0.25, green: 0.55, blue: 1.0)
    static let navy = Color(red: 0.03, green: 0.07, blue: 0.16)
    static let deepGreen = Color(red: 0.02, green: 0.16, blue: 0.13)
    static let amber = Color(red: 1.0, green: 0.72, blue: 0.20)
    static let danger = Color(red: 1.0, green: 0.36, blue: 0.40)

    static let accentGradient = LinearGradient(colors: [emerald, blue],
                                               startPoint: .leading, endPoint: .trailing)
}

/// Dark blue / emerald gradient in dark mode, soft tinted gradient in light mode.
struct AppBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: scheme == .dark
                    ? [Color.black, Theme.navy, Theme.deepGreen]
                    : [Color(red: 0.94, green: 0.97, blue: 1.0), Color(red: 0.88, green: 0.96, blue: 0.94)],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .fill(Theme.emerald.opacity(scheme == .dark ? 0.16 : 0.20))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -140, y: -280)
            Circle()
                .fill(Theme.blue.opacity(scheme == .dark ? 0.16 : 0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: 150, y: 300)
        }
        .ignoresSafeArea()
    }
}

import SwiftUI

/// Interactive particle welcome screen. Swipe left, right or up to continue to login.
struct SplashView: View {
    let onFinish: () -> Void

    @StateObject private var viewModel = SplashViewModel()
    @State private var pulse = false
    @State private var exitOffset: CGSize = .zero
    @State private var exitOpacity: Double = 1
    @State private var isLeaving = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(colors: [Color.black, Theme.navy, Theme.deepGreen],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        viewModel.field.prepare(size: size)
                        viewModel.field.step(now: timeline.date.timeIntervalSinceReferenceDate,
                                             touch: viewModel.touchPoint)
                        viewModel.field.draw(in: &context, touch: viewModel.touchPoint)
                    }
                }
                .ignoresSafeArea()

                overlay
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .gesture(dragGesture(in: geometry.size))
            .offset(exitOffset)
            .opacity(exitOpacity)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .onAppear { pulse = true }
    }

    // MARK: - Overlay

    private var overlay: some View {
        VStack(spacing: 0) {
            VStack(spacing: 14) {
                Image(systemName: "laptopcomputer.and.iphone")
                    .font(.system(size: 58, weight: .semibold))
                    .foregroundStyle(Theme.accentGradient)
                    .shadow(color: Theme.emerald.opacity(0.5), radius: 18)
                Text("IT Asset Tracker")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Office Equipment & Hardware Management")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 130)
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 10) {
                HStack(spacing: 26) {
                    Image(systemName: "chevron.left").offset(x: pulse ? -7 : 0)
                    Image(systemName: "chevron.up").offset(y: pulse ? -7 : 0)
                    Image(systemName: "chevron.right").offset(x: pulse ? 7 : 0)
                }
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.emerald)

                Text("Swipe any direction to Login")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.white.opacity(pulse ? 0.9 : 0.4))
            }
            .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
            .padding(.bottom, 70)
        }
    }

    // MARK: - Gesture

    private func dragGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                viewModel.touchPoint = value.location
            }
            .onEnded { value in
                viewModel.touchPoint = nil
                guard !isLeaving, let direction = viewModel.swipeDirection(for: value.translation) else { return }
                leave(direction, in: size)
            }
    }

    private func leave(_ direction: SwipeDirection, in size: CGSize) {
        isLeaving = true
        let target: CGSize
        switch direction {
        case .left: target = CGSize(width: -size.width, height: 0)
        case .right: target = CGSize(width: size.width, height: 0)
        case .up: target = CGSize(width: 0, height: -size.height)
        }
        withAnimation(.easeIn(duration: 0.35)) {
            exitOffset = target
            exitOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            onFinish()
        }
    }
}

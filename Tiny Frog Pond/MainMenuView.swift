import SwiftUI

struct MainMenuView: View {
    let highScore: Int
    @Binding var soundEnabled: Bool
    let play: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.76, green: 0.94, blue: 0.91),
                    Color(red: 0.55, green: 0.83, blue: 0.84)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            PondDecorations()

            VStack(spacing: 0) {
                Spacer(minLength: 24)

                Text("Tiny Frog Pond")
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.10, green: 0.31, blue: 0.31))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)

                Text("Tap the bugs before they escape!")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color(red: 0.17, green: 0.39, blue: 0.39))
                    .padding(.top, 8)

                MenuFrogView()
                    .frame(height: 240)
                    .padding(.vertical, 4)

                VStack(spacing: 14) {
                    Button(action: play) {
                        Label("Play", systemImage: "play.fill")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .foregroundStyle(.white)
                            .background(
                                Capsule()
                                    .fill(Color(red: 0.20, green: 0.62, blue: 0.39))
                                    .shadow(
                                        color: Color.black.opacity(0.14),
                                        radius: 10,
                                        y: 6
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Starts a new round")

                    HStack(spacing: 10) {
                        Label(
                            "Best \(highScore)",
                            systemImage: "trophy.fill"
                        )

                        Spacer()

                        Button {
                            soundEnabled.toggle()
                        } label: {
                            Label(
                                soundEnabled ? "Sound on" : "Sound off",
                                systemImage: soundEnabled
                                    ? "speaker.wave.2.fill"
                                    : "speaker.slash.fill"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(Color(red: 0.12, green: 0.36, blue: 0.34))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 13)
                    .background(.white.opacity(0.58), in: Capsule())
                }
                .frame(maxWidth: 360)
                .padding(.horizontal, 28)

                Spacer(minLength: 24)
            }
        }
    }
}

private struct PondDecorations: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(0..<8, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index.isMultiple(of: 2) ? 0.18 : 0.10))
                        .frame(
                            width: CGFloat(14 + (index % 3) * 8),
                            height: CGFloat(14 + (index % 3) * 8)
                        )
                        .position(
                            x: proxy.size.width * CGFloat((index * 31) % 91) / 100,
                            y: proxy.size.height * CGFloat(10 + (index * 17) % 76) / 100
                        )
                }

                HStack {
                    ReedCluster()
                    Spacer()
                    ReedCluster()
                        .scaleEffect(x: -1, y: 1)
                }
                .padding(.horizontal, -10)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .opacity(0.55)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

private struct ReedCluster: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: -4) {
            ForEach(0..<5, id: \.self) { index in
                Capsule()
                    .fill(Color(red: 0.20, green: 0.53, blue: 0.34))
                    .frame(width: 10, height: CGFloat(85 + index * 14))
                    .rotationEffect(.degrees(Double(index * 4 - 9)))
            }
        }
    }
}

private struct MenuFrogView: View {
    @State private var isFloating = false

    private let frogGreen = Color(red: 0.32, green: 0.71, blue: 0.38)
    private let frogLight = Color(red: 0.55, green: 0.83, blue: 0.46)
    private let frogDark = Color(red: 0.10, green: 0.32, blue: 0.23)

    var body: some View {
        ZStack {
            Ellipse()
                .stroke(.white.opacity(0.34), lineWidth: 3)
                .frame(width: 245, height: 62)
                .scaleEffect(isFloating ? 1.05 : 0.92)

            Ellipse()
                .fill(Color(red: 0.16, green: 0.56, blue: 0.32))
                .frame(width: 220, height: 65)
                .overlay {
                    Ellipse()
                        .stroke(
                            Color(red: 0.11, green: 0.43, blue: 0.25),
                            lineWidth: 2.5
                        )
                }
                .shadow(color: .black.opacity(0.12), radius: 8, y: 6)

            ZStack {
                HStack(spacing: 50) {
                    FrogLeg(color: frogGreen, outline: frogDark)
                    FrogLeg(color: frogGreen, outline: frogDark)
                }
                .offset(y: 30)

                Ellipse()
                    .fill(frogGreen)
                    .frame(width: 138, height: 100)
                    .overlay(alignment: .bottom) {
                        Ellipse()
                            .fill(frogLight)
                            .frame(width: 87, height: 65)
                            .offset(y: 2)
                    }
                    .overlay {
                        Ellipse()
                            .stroke(frogDark.opacity(0.35), lineWidth: 2.5)
                    }

                HStack(spacing: 26) {
                    FrogEye(outline: frogDark)
                    FrogEye(outline: frogDark)
                }
                .offset(y: -41)

                HStack(spacing: 76) {
                    FrogCheek()
                    FrogCheek()
                }
                .offset(y: -4)

                FrogSmile()
                    .stroke(
                        frogDark,
                        style: StrokeStyle(
                            lineWidth: 3,
                            lineCap: .round,
                            lineJoin: .round
                        )
                    )
                    .frame(width: 32, height: 11)
            }
            .offset(y: isFloating ? -41 : -35)
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.8)
                    .repeatForever(autoreverses: true)
            ) {
                isFloating = true
            }
        }
        .accessibilityHidden(true)
    }
}

private struct FrogLeg: View {
    let color: Color
    let outline: Color

    var body: some View {
        Ellipse()
            .fill(color)
            .frame(width: 63, height: 33)
            .overlay {
                Ellipse()
                    .stroke(outline.opacity(0.25), lineWidth: 2.5)
            }
    }
}

private struct FrogEye: View {
    let outline: Color

    var body: some View {
        Circle()
            .fill(.white)
            .frame(width: 45, height: 45)
            .overlay {
                Circle()
                    .stroke(outline.opacity(0.35), lineWidth: 2.5)
            }
            .overlay {
                Circle()
                    .fill(outline)
                    .frame(width: 21, height: 21)
                    .overlay(alignment: .topTrailing) {
                        Circle()
                            .fill(.white)
                            .frame(width: 7, height: 7)
                    }
            }
    }
}

private struct FrogCheek: View {
    var body: some View {
        Ellipse()
            .fill(Color(red: 0.98, green: 0.55, blue: 0.60).opacity(0.52))
            .frame(width: 22, height: 13)
    }
}

private struct FrogSmile: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.minY),
                control: CGPoint(x: rect.midX, y: rect.maxY)
            )
        }
    }
}

import SwiftUI

struct MainMenuView: View {
    let highScore: Int
    @Binding var soundEnabled: Bool
    @Binding var frogPalette: FrogPalette
    @ObservedObject var scoreboard: ScoreboardStore
    let play: () -> Void
    @State private var isShowingScoreboard = false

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

            ScrollView {
                VStack(spacing: 0) {
                    Text("Tiny Frog Pond")
                        .font(.system(size: 42, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(red: 0.10, green: 0.31, blue: 0.31))
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)

                    Text("Catch bugs. Dodge wasps. Survive!")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(Color(red: 0.17, green: 0.39, blue: 0.39))
                        .padding(.top, 6)

                    MenuFrogView(palette: frogPalette)
                        .frame(height: 190)
                        .padding(.top, 32)
                        .padding(.bottom, 24)

                    FrogPaletteSelector(selection: $frogPalette)
                        .padding(.bottom, 18)

                    VStack(spacing: 12) {
                        Button(action: play) {
                            Label("Play", systemImage: "play.fill")
                                .font(.system(.title3, design: .rounded, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .foregroundStyle(.white)
                                .background(
                                    Capsule()
                                        .fill(Color(red: 0.20, green: 0.62, blue: 0.39))
                                        .shadow(color: Color.black.opacity(0.14), radius: 10, y: 6)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Starts a new survival run")

                        HStack(spacing: 8) {
                            Button {
                                isShowingScoreboard = true
                            } label: {
                                Label("Top 10", systemImage: "trophy.fill")
                            }
                            .buttonStyle(.plain)

                            Text("Best \(highScore)")
                                .frame(maxWidth: .infinity)

                            Button {
                                soundEnabled.toggle()
                            } label: {
                                Image(systemName: soundEnabled
                                    ? "speaker.wave.2.fill"
                                    : "speaker.slash.fill")
                                    .frame(width: 26)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(soundEnabled ? "Sound on" : "Sound off")
                        }
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(Color(red: 0.12, green: 0.36, blue: 0.34))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 13)
                        .background(.white.opacity(0.58), in: Capsule())
                    }
                    .frame(maxWidth: 360)
                    .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(isPresented: $isShowingScoreboard) {
            ScoreboardView(scoreboard: scoreboard)
        }
    }
}

private struct FrogPaletteSelector: View {
    @Binding var selection: FrogPalette

    var body: some View {
        VStack(spacing: 9) {
            Text("Frog color · \(selection.name)")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Color(red: 0.12, green: 0.36, blue: 0.34))

            HStack(spacing: 14) {
                ForEach(FrogPalette.allCases) { palette in
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            selection = palette
                        }
                    } label: {
                        Circle()
                            .fill(palette.base.color)
                            .frame(width: 34, height: 34)
                            .overlay {
                                Circle()
                                    .fill(palette.light.color)
                                    .frame(width: 13, height: 13)
                                    .offset(x: -6, y: -6)
                            }
                            .overlay {
                                Circle()
                                    .stroke(.white, lineWidth: selection == palette ? 4 : 1.5)
                            }
                            .shadow(
                                color: selection == palette ? palette.dark.color.opacity(0.38) : .clear,
                                radius: 5
                            )
                            .scaleEffect(selection == palette ? 1.12 : 1)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(palette.name)
                    .accessibilityAddTraits(selection == palette ? .isSelected : [])
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 11)
        .background(.white.opacity(0.52), in: RoundedRectangle(cornerRadius: 22))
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
    let palette: FrogPalette
    @State private var isFloating = false

    private var frogGreen: Color { palette.base.color }
    private var frogLight: Color { palette.light.color }
    private var frogDark: Color { palette.dark.color }
    private var faceDark: Color { FrogPalette.classic.dark.color }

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
                    FrogEye(outline: faceDark)
                    FrogEye(outline: faceDark)
                }
                .offset(y: -41)

                HStack(spacing: 76) {
                    FrogCheek()
                    FrogCheek()
                }
                .offset(y: -4)

                FrogSmile()
                    .stroke(
                        faceDark,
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

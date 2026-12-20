import EggTimerCore
import SwiftUI

struct EggVisualView: View {
    let preset: EggPreset
    let phase: EggTimerPhase
    let progress: Double

    private var ringColor: Color {
        switch phase {
        case .cooking:
            return EggTheme.yolkAccent
        case .iceBath:
            return EggTheme.iceAccent
        }
    }

    private var yolkColor: Color {
        switch preset {
        case .soft:
            return Color(red: 0.94, green: 0.56, blue: 0.11)
        case .medium:
            return Color(red: 0.93, green: 0.67, blue: 0.16)
        case .hard:
            return Color(red: 0.95, green: 0.80, blue: 0.34)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(EggTheme.cardBorder, lineWidth: 10)

            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.15), value: progress)

            ZStack {
                EggShape()
                    .fill(Color.white)
                    .overlay(
                        EggShape()
                            .stroke(
                                phase == .iceBath ? EggTheme.iceAccent : EggTheme.cardBorder,
                                lineWidth: phase == .iceBath ? 3 : 2
                            )
                    )
                    .frame(width: 66, height: 84)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, y: 3)

                Circle()
                    .fill(yolkColor)
                    .frame(width: 32, height: 32)
                    .offset(y: 10)

                if preset == .soft {
                    Circle()
                        .fill(Color.white.opacity(0.45))
                        .frame(width: 8, height: 8)
                        .offset(x: -6, y: 5)
                }
            }
            .accessibilityHidden(true)
        }
        .frame(width: 184, height: 184)
    }
}

private struct EggShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height

        path.move(to: CGPoint(x: width * 0.5, y: 0))
        path.addCurve(
            to: CGPoint(x: width, y: height * 0.62),
            control1: CGPoint(x: width * 0.82, y: 0),
            control2: CGPoint(x: width, y: height * 0.34)
        )
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height),
            control1: CGPoint(x: width, y: height * 0.86),
            control2: CGPoint(x: width * 0.78, y: height)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: height * 0.62),
            control1: CGPoint(x: width * 0.22, y: height),
            control2: CGPoint(x: 0, y: height * 0.86)
        )
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: 0),
            control1: CGPoint(x: 0, y: height * 0.34),
            control2: CGPoint(x: width * 0.18, y: 0)
        )
        path.closeSubpath()
        return path
    }
}

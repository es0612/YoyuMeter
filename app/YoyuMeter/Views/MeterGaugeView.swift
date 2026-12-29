import SwiftUI

/// アイコンと同じ、半円の目盛りと針。画面のいちばん上の主役
struct MeterGaugeView: View {
    let percentage: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { proxy in
                let layout = GaugeLayout(size: proxy.size)
                ZStack {
                    ForEach(MeterGauge.bands, id: \.level) { band in
                        GaugeArc(start: band.start, end: band.end)
                            .stroke(color(for: band.level), style: StrokeStyle(lineWidth: layout.lineWidth, lineCap: .butt))
                    }
                    GaugeNeedle(position: MeterGauge.needle(percentage: percentage))
                        .fill(AppPalette.ink.color)
                        .animation(reduceMotion ? nil : .spring(duration: 0.6, bounce: 0.3), value: percentage)
                    label(.normal)
                        .position(layout.point(at: MeterGauge.bands[1].middle, radius: layout.radius + layout.lineWidth / 2 + 12))
                }
            }
            .aspectRatio(1 / GaugeLayout.heightRatio, contentMode: .fit)

            // 両端の帯の真下に名前を置く
            HStack(spacing: 0) {
                label(.low).frame(maxWidth: .infinity)
                Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                label(.ample).frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: 360)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("直近 \(MeterCalculator.windowDays) 日の余裕 \(percentage) パーセント。\(YoyuLevel.level(forPercentage: percentage).label)")
    }

    private func label(_ level: YoyuLevel) -> some View {
        Text(level.label)
            .font(.footnote.weight(.bold))
            .foregroundStyle(AppPalette.ink.color)
            .lineLimit(1)
            .fixedSize()
    }

    private func color(for level: YoyuLevel) -> Color {
        switch level {
        case .ample: AppPalette.coral.color
        case .normal: AppPalette.coralPale.color
        case .low: AppPalette.quiet.color
        }
    }
}

/// メーターの寸法。幅から全部を決める
private struct GaugeLayout {
    static let heightRatio: CGFloat = 0.56

    let radius: CGFloat
    let lineWidth: CGFloat
    let hub: CGFloat
    let center: CGPoint

    init(size: CGSize) {
        radius = size.width * 0.367
        lineWidth = size.width * 0.122
        hub = size.width * 0.045
        center = CGPoint(x: size.width / 2, y: size.height - hub)
    }

    /// 目盛りの位置（0〜1）の、画面の上の点
    func point(at position: Double, radius: CGFloat) -> CGPoint {
        let angle = Double.pi * (1 + position)
        return CGPoint(x: center.x + radius * CGFloat(cos(angle)), y: center.y + radius * CGFloat(sin(angle)))
    }
}

private struct GaugeArc: Shape {
    let start: Double
    let end: Double

    func path(in rect: CGRect) -> Path {
        let layout = GaugeLayout(size: rect.size)
        // 段の境目に、地の色のすき間を空ける
        let from = start > 0 ? start + 0.008 : start
        let to = end < 1 ? end - 0.008 : end
        return Path { path in
            path.addArc(
                center: layout.center,
                radius: layout.radius,
                startAngle: .degrees(180 * (1 + from)),
                endAngle: .degrees(180 * (1 + to)),
                clockwise: false
            )
        }
    }
}

private struct GaugeNeedle: Shape {
    var position: Double

    var animatableData: Double {
        get { position }
        set { position = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let layout = GaugeLayout(size: rect.size)
        let tip = layout.point(at: position, radius: layout.radius * 0.8)
        let side = layout.hub * 0.55
        return Path { path in
            path.move(to: tip)
            path.addLine(to: layout.point(at: position + 0.5, radius: side))
            path.addLine(to: layout.point(at: position - 0.5, radius: side))
            path.closeSubpath()
            path.addEllipse(in: CGRect(
                x: layout.center.x - layout.hub,
                y: layout.center.y - layout.hub,
                width: layout.hub * 2,
                height: layout.hub * 2
            ))
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 32) {
        MeterGaugeView(percentage: 0)
        MeterGaugeView(percentage: 43)
        MeterGaugeView(percentage: 100)
    }
    .padding()
    .background(AppPalette.page.color)
}
#endif

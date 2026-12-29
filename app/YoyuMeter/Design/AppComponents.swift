import SwiftUI

/// 余白と角丸。余白は 8 の倍数、角丸は札と画面の部品の 2 種と、両端の丸いボタン
enum AppMetrics {
    static let gap: CGFloat = 8
    static let section: CGFloat = 24
    static let cardRadius: CGFloat = 20
    /// iPad と横向きで、中身が広がりすぎないようにする幅
    static let maxContentWidth: CGFloat = 560
}

/// 画面でいちばん大事な 1 つに使うボタン
struct PrimaryButtonStyle: ButtonStyle {
    var fill: Tone = AppPalette.coral
    var text: Tone = AppPalette.onCoral
    /// まだ押せないときの地と文字。何をすれば押せるかが書いてあるので、薄くせずに読ませる
    var offFill: Tone = AppPalette.quiet
    var offText: Tone = AppPalette.ink

    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, style: self)
    }

    private struct Face: View {
        let configuration: Configuration
        let style: PrimaryButtonStyle
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.headline.weight(.black))
                .multilineTextAlignment(.center)
                .foregroundStyle((isEnabled ? style.text : style.offText).color)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background((isEnabled ? style.fill : style.offFill).color, in: Capsule())
                .opacity(configuration.isPressed ? 0.8 : 1)
                .scaleEffect(configuration.isPressed ? 0.98 : 1)
        }
    }
}

/// 丸が 1 つ付いた、押して付ける行（サイン・やめるもの）
struct CheckRow: View {
    let title: String
    var note: String = ""
    let isOn: Bool
    /// 丸を置く側。けさのサインは右（親指の側）、選ぶ一覧は左
    var circleOnLeading = false
    var card: Tone = AppPalette.card
    var cardOn: Tone = AppPalette.coralWash
    var text: Tone = AppPalette.ink
    var textOn: Tone = AppPalette.ink
    var circleOn: Tone = AppPalette.coral
    var markOn: Tone = AppPalette.onCoral

    var body: some View {
        HStack(spacing: 16) {
            if circleOnLeading { circle }
            Text(title)
                .font(.body.weight(.bold))
                .frame(maxWidth: .infinity, alignment: .leading)
            if !note.isEmpty {
                Text(note)
                    .font(.subheadline.weight(.medium))
            }
            if !circleOnLeading { circle }
        }
        .foregroundStyle((isOn ? textOn : text).color)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 60)
        .background((isOn ? cardOn : card).color, in: RoundedRectangle(cornerRadius: AppMetrics.cardRadius))
        .contentShape(RoundedRectangle(cornerRadius: AppMetrics.cardRadius))
    }

    private var circle: some View {
        ZStack {
            if isOn {
                Circle().fill(circleOn.color)
                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(markOn.color)
            } else {
                Circle().strokeBorder(AppPalette.outline.color, lineWidth: 2.5)
            }
        }
        .frame(width: 32, height: 32)
    }
}

extension View {
    /// 中身を真ん中に寄せ、左右の余白をそろえる
    func contentColumn() -> some View {
        frame(maxWidth: AppMetrics.maxContentWidth)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
    }

    /// `List`・`Form` の地を、アプリの地の色にする。iPad では、ほかの画面と同じ幅に寄せる
    func appListBackground() -> some View {
        scrollContentBackground(.hidden)
            .frame(maxWidth: AppMetrics.maxContentWidth + 40)
            .frame(maxWidth: .infinity)
            .background(AppPalette.page.color)
    }
}

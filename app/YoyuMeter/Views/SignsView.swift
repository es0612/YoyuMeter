import SwiftData
import SwiftUI

/// けさのサイン（#2）: 今日の各サインを 1 タップで付け外しし、直近 7 日のメーターと、できた日の丸を出す。
/// 計算は `MeterCalculator`（View の外の純粋な型）が行う。サインを足す・直す・消すのは「編集」の中（`SignEditorView`）。
struct SignsView: View {
    /// 今日の日付（呼ぶ側が読んで渡す）
    let today: Date
    /// ほかのタブへ移る
    let onSelectTab: (AppTab) -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Sign.sortOrder) private var signs: [Sign]
    @Query private var checks: [SignCheck]
    @Query private var quits: [QuitRecord]

    @State private var isEditing = false
    @State private var saveFailed = false
    /// サインを付けた回数（手ざわりを返すきっかけ）
    @State private var checkedCount = 0
    /// 小さい iPhone か横向き。メーターを小さくして、開いてすぐ「けさ、できた？」が見えるようにする
    @State private var isShort = false

    private let calendar = Calendar.current

    var body: some View {
        let days = MeterCalculator.days(checks: checks, today: today, calendar: calendar)
        let percentage = MeterCalculator.percentage(checks: checks, today: today, calendar: calendar)
        let trackingSince = signs.map(\.createdAt).min()

        NavigationStack {
            ScrollView {
                VStack(spacing: AppMetrics.section) {
                    meter(percentage: percentage, days: days)

                    // メーターが下がったことに、最初の画面で気づけるようにする（選ぶのは「やめる」のタブ）
                    if QuitWeekCalculator.needsChoice(
                        quits: quits,
                        checks: checks,
                        trackingSince: trackingSince,
                        today: today,
                        calendar: calendar
                    ) {
                        quitNotice
                    }

                    signRows

                    // 付け忘れたきのうの分（#22）。きのうの記録が 1 つも無いときだけ出す
                    if let yesterday = YesterdayCatchUp.dayToOffer(
                        checks: checks,
                        trackingSince: trackingSince,
                        today: today,
                        calendar: calendar
                    ) {
                        yesterdayRows(yesterday)
                    }

                    Button("今日のマイルールを見る") { onSelectTab(.rules) }
                        .font(.body.weight(.bold))
                        .foregroundStyle(AppPalette.accentText.color)
                        .frame(minHeight: 44)
                }
                .contentColumn()
                .padding(.bottom, AppMetrics.section)
            }
            .onGeometryChange(for: Bool.self) { $0.size.height < 620 } action: { isShort = $0 }
            .background(AppPalette.page.color)
            .navigationTitle("よゆうメーター")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("編集") { isEditing = true }
            }
            .sheet(isPresented: $isEditing) {
                SignEditorView()
            }
            .saveFailureAlert(isPresented: $saveFailed)
            .sensoryFeedback(.success, trigger: checkedCount)
        }
    }

    private func meter(percentage: Int, days: [MeterDay]) -> some View {
        VStack(spacing: isShort ? 12 : 16) {
            MeterGaugeView(percentage: percentage)
                .frame(maxWidth: isShort ? 248 : nil)

            VStack(spacing: 4) {
                Text("今日は「\(YoyuLevel.level(forPercentage: percentage).label)」")
                    .font(.largeTitle.weight(.black))
                    .foregroundStyle(AppPalette.ink.color)
                Text(MeterGauge.summary(doneDays: days.filter(\.isDone).count, percentage: percentage))
                    .font(.subheadline)
                    .foregroundStyle(AppPalette.inkSoft.color)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)

            HStack(spacing: AppMetrics.gap) {
                ForEach(days, id: \.day) { day in
                    dayCircle(day, isToday: day.day == days.last?.day)
                }
            }
            .frame(maxWidth: 400)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }

    private func dayCircle(_ day: MeterDay, isToday: Bool) -> some View {
        VStack(spacing: 4) {
            Circle()
                .fill(day.isDone ? AppPalette.coral.color : isToday ? Color.clear : AppPalette.quiet.color)
                .overlay {
                    if isToday { Circle().strokeBorder(AppPalette.ink.color, lineWidth: 3) }
                }
                .frame(maxWidth: 40)
            Text(isToday ? "きょう" : day.weekdayLabel)
                .font(.footnote.weight(.bold))
                .foregroundStyle(AppPalette.ink.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(isToday ? "きょう" : "\(day.weekdayLabel)曜日") \(day.isDone ? "できた" : "できていない")")
    }

    private var quitNotice: some View {
        Button {
            onSelectTab(.quit)
        } label: {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("サインができない日が続いています")
                        .font(.subheadline)
                        .foregroundStyle(AppPalette.onNightSoft.color)
                    Text("今週やめる 1 つを選ぶ")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AppPalette.onNight.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AppPalette.coral.color)
            }
            .multilineTextAlignment(.leading)
            .padding(16)
            .background(AppPalette.nightCard.color, in: RoundedRectangle(cornerRadius: AppMetrics.cardRadius))
        }
        .buttonStyle(.plain)
    }

    private var signRows: some View {
        rows(title: "けさ、できた？") {
            ForEach(signs) { sign in
                let checked = MeterCalculator.isChecked(signID: sign.id, on: today, in: checks, calendar: calendar)
                Button {
                    toggle(sign, on: today)
                } label: {
                    CheckRow(title: sign.name, isOn: checked)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(sign.name)
                .accessibilityValue(checked ? "できた" : "まだ")
            }
        }
    }

    private func yesterdayRows(_ yesterday: Date) -> some View {
        rows(title: "きのうの分を付ける", note: "きのうアプリを開き忘れた日に。できなかった日はそのままで") {
            ForEach(signs) { sign in
                Button {
                    toggle(sign, on: yesterday)
                } label: {
                    CheckRow(title: sign.name, isOn: false)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("きのうの \(sign.name) を付ける")
            }
        }
    }

    private func rows<Content: View>(title: String, note: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppMetrics.gap) {
            Text(title)
                .font(.title3.weight(.black))
                .foregroundStyle(AppPalette.ink.color)
                .accessibilityAddTraits(.isHeader)
            content()
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(AppPalette.inkSoft.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func toggle(_ sign: Sign, on day: Date) {
        let matching = checks.filter { $0.signID == sign.id && calendar.isDate($0.day, inSameDayAs: day) }
        let saved = Persist.perform(in: modelContext) {
            if matching.isEmpty {
                modelContext.insert(SignCheck(day: calendar.startOfDay(for: day), signID: sign.id))
            } else {
                for check in matching {
                    modelContext.delete(check)
                }
            }
        }
        if !saved {
            saveFailed = true
        } else if matching.isEmpty {
            checkedCount += 1
        }
    }
}

#if DEBUG
#Preview {
    SignsView(today: .now) { _ in }
        .modelContainer(for: [Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self], inMemory: true)
}
#endif

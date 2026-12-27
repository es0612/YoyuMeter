import Foundation
import Testing

/// アプリの .app にリソースが入っているかを守る。
/// Resources の工程が無いと、ビルドもテストも通るのに PrivacyInfo.xcprivacy やアイコンが入らない（RipiKin #14 で見つかった）。
struct BundleResourcesTests {
    @Test func privacyManifestIsInAppBundle() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    /// アイコン画像が Assets.car に入り、Info.plist がそれを指していることを見る（画像を入れたのは 2026-12-26）。
    @Test func appIconIsInAppBundle() throws {
        #expect(Bundle.main.url(forResource: "Assets", withExtension: "car") != nil)
        let icons = try #require(Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any])
        let primary = try #require(icons["CFBundlePrimaryIcon"] as? [String: Any])
        #expect(primary["CFBundleIconName"] as? String == "AppIcon")
    }

    /// 開発の言語が日本語でないと、日本語設定の端末でも「Edit」や日付など、システムが出す文字が英語になる（#16）。
    @Test func developmentLanguageIsJapanese() {
        #expect(Bundle.main.developmentLocalization == "ja")
    }

    /// 暗号化の申告を Info.plist に書いておくと、TestFlight でビルドごとに「輸出コンプライアンス」を答えずに配れる（2026-12-27）。
    @Test func declaresNoNonExemptEncryption() {
        #expect(Bundle.main.infoDictionary?["ITSAppUsesNonExemptEncryption"] as? Bool == false)
    }
}

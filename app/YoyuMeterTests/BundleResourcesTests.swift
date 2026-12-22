import Foundation
import Testing

/// アプリの .app にリソースが入っているかを守る。
/// Resources の工程が無いと、ビルドもテストも通るのに PrivacyInfo.xcprivacy やアイコンが入らない（RipiKin #14 で見つかった）。
/// アイコン画像を入れたら、Assets.car と Info.plist の CFBundleIcons もここで見る（画像が無いうちは Assets.car が作られない）。
struct BundleResourcesTests {
    @Test func privacyManifestIsInAppBundle() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

}

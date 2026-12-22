import Foundation
import Testing

/// アプリの .app にリソースが入っているかを守る。
/// Resources の工程が無いと、ビルドもテストも通るのに PrivacyInfo.xcprivacy やアイコンが入らない（RipiKin #14 で見つかった）。
struct BundleResourcesTests {
    @Test func privacyManifestIsInAppBundle() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    @Test func assetCatalogIsCompiledIntoAppBundle() throws {
        let resources = try #require(Bundle.main.resourceURL)
        #expect(FileManager.default.fileExists(atPath: resources.appendingPathComponent("Assets.car").path))
    }
}

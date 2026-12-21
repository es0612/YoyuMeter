import SwiftUI
import UIKit
import XCTest

/// 一時の確認用（リポには入れない）: SwiftUI の画面を本物のウィンドウに出して PNG を xcresult に添付する
@MainActor
enum SimSnapshot {
    static func capture(_ name: String, in testCase: XCTestCase, _ view: some View) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first!
        let window = UIWindow(windowScene: scene)
        window.frame = scene.coordinateSpace.bounds
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        for _ in 0..<15 { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        testCase.add(attachment)
        window.isHidden = true
    }
}

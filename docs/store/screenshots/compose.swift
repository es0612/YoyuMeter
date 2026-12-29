// ストア用の画像を作る: 無地の背景に一言を置き、その下に本物の画面を縮めて置く。画面の中身は描き変えない。
// 使い方（Mac、リポジトリの一番上で）: swift docs/store/screenshots/compose.swift
// 入力は raw/iphone と raw/ipad の 4 枚ずつ、出力は iphone（1320x2868）と ipad（2064x2752）の 4 枚ずつと、一覧の sheet-*.png。
import AppKit
import CoreText
import ImageIO
import UniformTypeIdentifiers

typealias RGB = (CGFloat, CGFloat, CGFloat)
struct Shot { let name: String; let lines: [String]; let background: RGB; let text: RGB }

struct Device { let name: String; let width: Int; let height: Int; let maxFont: CGFloat; let corner: CGFloat }

// 色はアプリの AppPalette と同じ（珊瑚・生成り・墨）
let coral: RGB = (1, 0.459, 0.345), sand: RGB = (0.89, 0.85, 0.77), ink: RGB = (0.141, 0.129, 0.118)
let shots = [
    Shot(name: "1-signs", lines: ["余裕の減りに、", "早めに気づく"], background: coral, text: ink),
    Shot(name: "2-setup", lines: ["余裕のサインは、", "自分で決める"], background: sand, text: ink),
    Shot(name: "3-quit", lines: ["今週やめるのは、", "1つだけ"], background: coral, text: ink),
    Shot(name: "4-rules", lines: ["余裕に合わせて、", "ルールを変える"], background: sand, text: ink),
]
let devices = [
    Device(name: "iphone", width: 1320, height: 2868, maxFont: 0.108, corner: 0.08),
    Device(name: "ipad", width: 2064, height: 2752, maxFont: 0.08, corner: 0.03),
]
let folder = URL(fileURLWithPath: "docs/store/screenshots")
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func color(_ c: RGB) -> CGColor { CGColor(colorSpace: sRGB, components: [c.0, c.1, c.2, 1])! }

func load(_ url: URL) -> CGImage {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fail("読めない: \(url.path)") }
    return image
}

func save(_ image: CGImage, _ url: URL) {
    guard let out = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fail("書けない: \(url.path)")
    }
    CGImageDestinationAddImage(out, image, nil)
    guard CGImageDestinationFinalize(out) else { fail("書けない: \(url.path)") }
}

/// 透明なし。ストアは透明のある PNG を受け付けない。
func canvas(_ width: Int, _ height: Int) -> CGContext {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: sRGB, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.interpolationQuality = .high
    return context
}

func compose(_ shot: Shot, screen: CGImage, device: Device) -> CGImage {
    let w = CGFloat(device.width), h = CGFloat(device.height)
    let context = canvas(device.width, device.height)
    context.setFillColor(color(shot.background))
    context.fill(CGRect(x: 0, y: 0, width: w, height: h))

    // 長い行があるときは、幅の 9 割に収まる大きさまで下げる
    let longest = shot.lines.map(\.count).max() ?? 1
    let fontSize = min(w * device.maxFont, w * 0.9 / CGFloat(longest)), lineHeight = fontSize * 1.28, top = h * 0.035
    let font = CTFontCreateWithName("HiraginoSans-W8" as CFString, fontSize, nil)
    guard CTFontCopyPostScriptName(font) as String == "HiraginoSans-W8" else { fail("ヒラギノ角ゴ W8 が無い") }
    for (i, text) in shot.lines.enumerated() {
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
            .font: font, .init(kCTForegroundColorAttributeName as String): color(shot.text),
        ]))
        let box = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        guard box.width < w * 0.92 else { fail("一言が幅に入らない: \(text)") }
        context.textPosition = CGPoint(x: (w - box.width) / 2 - box.minX, y: h - top - lineHeight * CGFloat(i) - fontSize)
        CTLineDraw(line, context)
    }

    let areaTop = top + lineHeight * 2 + h * 0.022, bottom = h * 0.03
    let scale = min((h - areaTop - bottom) / CGFloat(screen.height), w * 0.88 / CGFloat(screen.width))
    let size = CGSize(width: CGFloat(screen.width) * scale, height: CGFloat(screen.height) * scale)
    let frame = CGRect(x: (w - size.width) / 2, y: h - areaTop - size.height, width: size.width, height: size.height)
    context.addPath(CGPath(roundedRect: frame, cornerWidth: w * device.corner, cornerHeight: w * device.corner, transform: nil))
    context.clip()
    context.draw(screen, in: frame)
    return context.makeImage()!
}

for device in devices {
    let output = folder.appendingPathComponent(device.name)
    try! FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
    let images = shots.map { shot -> CGImage in
        let image = compose(shot, screen: load(folder.appendingPathComponent("raw/\(device.name)/\(shot.name).png")), device: device)
        save(image, output.appendingPathComponent("\(shot.name).png"))
        return image
    }
    let gap = 40, cellWidth = 600, cellHeight = cellWidth * device.height / device.width
    let sheet = canvas(gap + (cellWidth + gap) * images.count, cellHeight + gap * 2)
    sheet.setFillColor(color((0.95, 0.95, 0.95)))
    sheet.fill(CGRect(x: 0, y: 0, width: sheet.width, height: sheet.height))
    for (i, image) in images.enumerated() {
        sheet.draw(image, in: CGRect(x: gap + (cellWidth + gap) * i, y: gap, width: cellWidth, height: cellHeight))
    }
    save(sheet.makeImage()!, folder.appendingPathComponent("sheet-\(device.name).png"))
}

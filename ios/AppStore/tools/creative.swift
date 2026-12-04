import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Artwork per le nuove posizioni dell'App Store (iOS 27): intestazione della scheda e risultati di ricerca.
// usage: creative <header|search> <icon.png> <shotA.png> <shotB.png> <out.png> <testo>
//   header: 21:9, 3840×1646, area sicura 1646×661 a (1097, 493)
//   search:  3:2, 3840×2560, area sicura 2168×1030 a (836, 765)
// Coordinate delle aree sicure misurate dall'alto a sinistra, come nelle specifiche Apple.
let a = CommandLine.arguments
let kind = a[1], iconPath = a[2], shotAPath = a[3], shotBPath = a[4], output = a[5], text = a[6]
let isHeader = kind == "header"
let W = 3840, H = isHeader ? 1646 : 2560
let safe = isHeader ? CGRect(x: 1097, y: 493, width: 1646, height: 661) : CGRect(x: 836, y: 765, width: 2168, height: 1030)

func load(_ p: String) -> CGImage {
    CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil)!, 0, nil)!
}
let icon = load(iconPath), shotA = load(shotAPath), shotB = load(shotBPath)
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
// noneSkipLast: nessun canale alfa, come richiesto da Apple.
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.interpolationQuality = .high
func rgb(_ hex: Int, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}
// Da rettangolo "dall'alto" a coordinate CoreGraphics (origine in basso).
func flip(_ r: CGRect) -> CGRect { CGRect(x: r.minX, y: CGFloat(H) - r.maxY, width: r.width, height: r.height) }

// Sfondo: stesso rosa degli screenshot.
let grad = CGGradient(colorsSpace: cs, colors: [rgb(0xFDEBEC), rgb(0xF4BCC4)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: H), end: CGPoint(x: W, y: 0), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

// La rotella: un quadrante con 40 tacche, una per settimana, centrato nell'area sicura.
let c = CGPoint(x: safe.midX, y: CGFloat(H) - safe.midY)
for (r, lw, alpha) in [(CGFloat(isHeader ? 760 : 980), CGFloat(10), CGFloat(0.55)), (CGFloat(isHeader ? 1180 : 1500), CGFloat(6), CGFloat(0.35))] {
    ctx.setStrokeColor(rgb(0xFFFFFF, alpha)); ctx.setLineWidth(lw)
    ctx.strokeEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
}
let tickR = CGFloat(isHeader ? 760 : 980)
for i in 0..<40 {
    let ang = CGFloat(i) / 40 * 2 * .pi + .pi / 2
    let long = i % 4 == 0
    let len: CGFloat = long ? 70 : 36
    ctx.setStrokeColor(rgb(0xFFFFFF, long ? 0.7 : 0.5)); ctx.setLineWidth(long ? 10 : 6); ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: c.x + cos(ang) * (tickR + 24), y: c.y + sin(ang) * (tickR + 24)))
    ctx.addLine(to: CGPoint(x: c.x + cos(ang) * (tickR + 24 + len), y: c.y + sin(ang) * (tickR + 24 + len)))
    ctx.strokePath()
}
// Lancetta della rotella: segna 24 settimane, come lo screenshot.
let hand = CGFloat(24) / 40 * 2 * .pi
ctx.setStrokeColor(rgb(0xE0566B, 0.55)); ctx.setLineWidth(12)
ctx.addArc(center: c, radius: tickR, startAngle: .pi / 2, endAngle: .pi / 2 - hand, clockwise: true)
ctx.strokePath()

// iPhone: screenshot arrotondato con cornice bianca e ombra, ruotato attorno al centro.
func phone(_ img: CGImage, center: CGPoint, height h: CGFloat, angle deg: CGFloat) {
    let w = h * CGFloat(img.width) / CGFloat(img.height)
    let rect = CGRect(x: -w / 2, y: -h / 2, width: w, height: h)
    let radius = w * 0.12
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: CGFloat(H) - center.y)
    ctx.rotate(by: deg * .pi / 180)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -24), blur: 90, color: rgb(0x5A1F2A, 0.28))
    ctx.addPath(path); ctx.setFillColor(rgb(0xFFFFFF)); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState(); ctx.addPath(path); ctx.clip(); ctx.draw(img, in: rect); ctx.restoreGState()
    ctx.addPath(path); ctx.setStrokeColor(rgb(0xFFFFFF)); ctx.setLineWidth(w * 0.025); ctx.strokePath()
    ctx.restoreGState()
}

// Icona dell'app con la sua maschera arrotondata.
func drawIcon(_ r: CGRect) {
    let fr = flip(r)
    let path = CGPath(roundedRect: fr, cornerWidth: r.width * 0.2237, cornerHeight: r.width * 0.2237, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -16), blur: 60, color: rgb(0x5A1F2A, 0.25))
    ctx.addPath(path); ctx.setFillColor(rgb(0xFFFFFF)); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState(); ctx.addPath(path); ctx.clip(); ctx.draw(icon, in: fr); ctx.restoreGState()
}

// Testo in grassetto, allineato a sinistra e centrato in verticale nel rettangolo.
func drawText(_ s: String, in r: CGRect, size: CGFloat) {
    let base = CTFontCreateUIFontForLanguage(.system, size, nil)!
    let font = CTFontCreateCopyWithSymbolicTraits(base, size, nil, .traitBold, .traitBold) ?? base
    var align = CTTextAlignment.left
    var spacing: CGFloat = -size * 0.08
    let para = withUnsafeBytes(of: &align) { al in
        withUnsafeBytes(of: &spacing) { sp in
            CTParagraphStyleCreate([
                CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size, value: al.baseAddress!),
                CTParagraphStyleSetting(spec: .lineSpacingAdjustment, valueSize: MemoryLayout<CGFloat>.size, value: sp.baseAddress!),
            ], 2)
        }
    }
    let attrs: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): rgb(0x5A1F2A),
        NSAttributedString.Key(kCTParagraphStyleAttributeName as String): para,
    ]
    let fs = CTFramesetterCreateWithAttributedString(NSAttributedString(string: s, attributes: attrs))
    let sz = CTFramesetterSuggestFrameSizeWithConstraints(fs, CFRange(), nil, CGSize(width: r.width, height: .greatestFiniteMagnitude), nil)
    if sz.height > r.height { FileHandle.standardError.write("testo troppo lungo: \(s)\n".data(using: .utf8)!); exit(1) }
    let tr = CGRect(x: r.minX, y: r.minY + (r.height - sz.height) / 2, width: r.width, height: sz.height + 2)
    CTFrameDraw(CTFramesetterCreateFrame(fs, CFRange(), CGPath(rect: flip(tr), transform: nil), nil), ctx)
}

if isHeader {
    // Telefoni ai lati (zona decorativa, possono essere tagliati); icona e frase nell'area sicura.
    phone(shotA, center: CGPoint(x: 560, y: 980), height: 1560, angle: 8)
    phone(shotB, center: CGPoint(x: 3280, y: 980), height: 1560, angle: -8)
    let iconSide: CGFloat = 520
    drawIcon(CGRect(x: safe.minX, y: safe.midY - iconSide / 2, width: iconSide, height: iconSide))
    drawText(text, in: CGRect(x: safe.minX + iconSide + 110, y: safe.minY, width: safe.width - iconSide - 110, height: safe.height), size: 128)
} else {
    // Frase e icona a sinistra, due telefoni a destra.
    let iconSide: CGFloat = 300
    drawIcon(CGRect(x: safe.minX, y: safe.minY, width: iconSide, height: iconSide))
    drawText(text, in: CGRect(x: safe.minX, y: safe.minY + iconSide + 50, width: 1120, height: safe.height - iconSide - 50), size: 148)
    phone(shotB, center: CGPoint(x: 3020, y: 1180), height: 1380, angle: 9)
    phone(shotA, center: CGPoint(x: 2520, y: 1330), height: 1480, angle: -5)
}

let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: output) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
guard CGImageDestinationFinalize(dest) else { exit(1) }

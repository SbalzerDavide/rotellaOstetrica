import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// usage: frame <in.png> <out.png> <caption> <dark 0|1> <isPad 0|1>
let a = CommandLine.arguments
let input = a[1], output = a[2], caption = a[3], dark = a[4] == "1", isPad = a[5] == "1"
let src = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: input) as CFURL, nil)!, 0, nil)!
let W = src.width, H = src.height
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
func rgb(_ hex: Int) -> CGColor { CGColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255, blue: CGFloat(hex & 255)/255, alpha: 1) }

// Background gradient (top → bottom)
let colors = dark ? [rgb(0x3A2226), rgb(0x140D0F)] : [rgb(0xFCE4E6), rgb(0xF6C3C9)]
let grad = CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: H), end: CGPoint(x: 0, y: 0), options: [])

// Caption
let fontSize = CGFloat(W) * (isPad ? 0.052 : 0.075)
let base = CTFontCreateUIFontForLanguage(.system, fontSize, nil)!
let font = CTFontCreateCopyWithSymbolicTraits(base, fontSize, nil, .traitBold, .traitBold) ?? base
var align = CTTextAlignment.center
let para = withUnsafeBytes(of: &align) { p in
    CTParagraphStyleCreate([CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size, value: p.baseAddress!)], 1)
}
let attrs: [NSAttributedString.Key: Any] = [
    NSAttributedString.Key(kCTFontAttributeName as String): font,
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): dark ? rgb(0xFFFFFF) : rgb(0x5A1F2A),
    NSAttributedString.Key(kCTParagraphStyleAttributeName as String): para,
]
let str = NSAttributedString(string: caption, attributes: attrs)
let fs = CTFramesetterCreateWithAttributedString(str)
let margin = CGFloat(W) * 0.08
let topPad = CGFloat(H) * (isPad ? 0.05 : 0.065)
let textW = CGFloat(W) - 2 * margin
let size = CTFramesetterSuggestFrameSizeWithConstraints(fs, CFRange(), nil, CGSize(width: textW, height: .greatestFiniteMagnitude), nil)
let textRect = CGRect(x: margin, y: CGFloat(H) - topPad - size.height, width: textW, height: size.height + 2)
CTFrameDraw(CTFramesetterCreateFrame(fs, CFRange(), CGPath(rect: textRect, transform: nil), nil), ctx)

// Screenshot, scaled, rounded, with shadow; bottom may bleed off the canvas.
let scale: CGFloat = isPad ? 0.80 : 0.80
let sw = CGFloat(W) * scale, sh = CGFloat(H) * scale
let gap = CGFloat(H) * 0.035
let sy = textRect.minY - gap - sh
let rect = CGRect(x: (CGFloat(W) - sw) / 2, y: sy, width: sw, height: sh)
let radius = sw * (isPad ? 0.035 : 0.12)
let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -CGFloat(W) * 0.01), blur: CGFloat(W) * 0.04, color: CGColor(gray: 0, alpha: dark ? 0.6 : 0.25))
ctx.addPath(path); ctx.setFillColor(rgb(0x000000)); ctx.fillPath()
ctx.restoreGState()
ctx.saveGState()
ctx.addPath(path); ctx.clip()
ctx.interpolationQuality = .high
ctx.draw(src, in: rect)
ctx.restoreGState()
// Thin bezel
ctx.addPath(path); ctx.setStrokeColor(dark ? rgb(0x4A4A4E) : rgb(0xFFFFFF)); ctx.setLineWidth(CGFloat(W) * 0.006); ctx.strokePath()

let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: output) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
_ = CGImageDestinationFinalize(dest)

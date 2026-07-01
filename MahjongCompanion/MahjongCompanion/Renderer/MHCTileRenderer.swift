//
//  MHCTileRenderer.swift
//  MahjongCompanion
//
//  Draws realistic Mahjong tiles programmatically as UIImages — no asset files.
//  Each tile has a beveled ivory body and engraved (embossed) faces:
//   • Characters  → Chinese numeral on top + red 萬 below
//   • Dots        → layered 3D bead "coins" (1-dot is an ornate ring coin)
//   • Bamboos     → segmented bamboo sticks with nodes (1-bamboo is a bird)
//   • Winds/Dragons → engraved CJK glyphs in their traditional colors
//  Cached by (code, size, style) so collection views stay smooth.
//

import UIKit

final class MHCTileRenderer {

    static let shared = MHCTileRenderer()
    private init() {}

    private let cache = NSCache<NSString, UIImage>()

    func image(for code: String, size: CGSize, dark: Bool) -> UIImage {
        let key = "\(code)_\(Int(size.width))x\(Int(size.height))_\(dark ? 1 : 0)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        let img = render(code: code, size: size, dark: dark)
        cache.setObject(img, forKey: key)
        return img
    }

    func clearCache() { cache.removeAllObjects() }

    // MARK: Render

    private func render(code: String, size: CGSize, dark: Bool) -> UIImage {
        let tile = MHCTileData.tile(for: code)
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size)
            let face = drawTileBody(in: rect, cg: cg, dark: dark)
            guard let tile = tile else {
                drawEngravedText("?", in: face, cg: cg,
                                 color: dark ? .white : .black, weight: .bold, fontFraction: 0.5, dark: dark)
                return
            }
            drawFace(for: tile, in: face, cg: cg, dark: dark)
        }
    }

    // MARK: Tile body (beveled ivory / slate)

    /// Draws the tile body + bevel and returns the inner engraving face rect.
    @discardableResult
    private func drawTileBody(in rect: CGRect, cg: CGContext, dark: Bool) -> CGRect {
        let inset = rect.width * 0.045
        let outer = rect.insetBy(dx: inset, dy: inset)
        let radius = rect.width * 0.18

        // Soft drop shadow under the tile.
        cg.saveGState()
        let bodyPath = UIBezierPath(roundedRect: outer, cornerRadius: radius)
        cg.setShadow(offset: CGSize(width: 0, height: rect.height * 0.012),
                     blur: rect.width * 0.06,
                     color: UIColor.black.withAlphaComponent(dark ? 0.55 : 0.28).cgColor)
        (dark ? UIColor(white: 0.20, alpha: 1) : UIColor(red: 0.86, green: 0.83, blue: 0.74, alpha: 1)).setFill()
        bodyPath.fill()
        cg.restoreGState()

        // Body gradient — warm ivory top to slightly deeper bottom (slate in dark).
        cg.saveGState()
        bodyPath.addClip()
        let topColor: UIColor
        let bottomColor: UIColor
        if dark {
            topColor = UIColor(red: 0.26, green: 0.27, blue: 0.31, alpha: 1)
            bottomColor = UIColor(red: 0.16, green: 0.17, blue: 0.20, alpha: 1)
        } else {
            topColor = UIColor(red: 0.995, green: 0.985, blue: 0.95, alpha: 1)
            bottomColor = UIColor(red: 0.93, green: 0.91, blue: 0.83, alpha: 1)
        }
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: [topColor.cgColor, bottomColor.cgColor] as CFArray,
                                 locations: [0, 1]) {
            cg.drawLinearGradient(grad,
                                  start: CGPoint(x: outer.midX, y: outer.minY),
                                  end: CGPoint(x: outer.midX, y: outer.maxY), options: [])
        }
        cg.restoreGState()

        // Top-left highlight rim + bottom-right shadow rim => 3D thickness.
        cg.saveGState()
        bodyPath.addClip()
        let rim = rect.width * 0.05
        // highlight
        let hl = UIBezierPath(roundedRect: outer.insetBy(dx: rim * 0.5, dy: rim * 0.5),
                              cornerRadius: radius * 0.8)
        hl.lineWidth = rim
        (dark ? UIColor.white.withAlphaComponent(0.10) : UIColor.white.withAlphaComponent(0.85)).setStroke()
        hl.stroke()
        cg.restoreGState()

        // Outer crisp border.
        cg.saveGState()
        (dark ? UIColor(white: 0.42, alpha: 1) : UIColor(red: 0.70, green: 0.66, blue: 0.55, alpha: 1)).setStroke()
        bodyPath.lineWidth = max(0.75, rect.width * 0.012)
        bodyPath.stroke()
        cg.restoreGState()

        // Engraving face — a slightly recessed inner panel.
        let faceInset = rect.width * 0.10
        let face = outer.insetBy(dx: faceInset, dy: faceInset)
        cg.saveGState()
        let facePath = UIBezierPath(roundedRect: face, cornerRadius: radius * 0.6)
        // subtle inner shadow at top edge to read as "recessed"
        facePath.addClip()
        (dark ? UIColor.black.withAlphaComponent(0.18) : UIColor(white: 0, alpha: 0.05)).setFill()
        facePath.fill()
        cg.restoreGState()

        return face
    }

    // MARK: Face dispatch

    private func drawFace(for tile: MHCTile, in rect: CGRect, cg: CGContext, dark: Bool) {
        switch tile.suit {
        case .characters:
            let numeralColor = dark ? UIColor(red: 0.45, green: 0.72, blue: 0.50, alpha: 1)
                                    : UIColor(red: 0.10, green: 0.45, blue: 0.25, alpha: 1)
            let wanColor = MHCTileRenderer.dragonRed(dark: dark)
            let topRect = CGRect(x: rect.minX, y: rect.minY + rect.height * 0.02,
                                 width: rect.width, height: rect.height * 0.46)
            let botRect = CGRect(x: rect.minX, y: rect.midY - rect.height * 0.02,
                                 width: rect.width, height: rect.height * 0.5)
            drawEngravedText(MHCChineseNumeral.numeral(tile.value), in: topRect, cg: cg,
                             color: numeralColor, weight: .bold, fontFraction: 0.78, dark: dark)
            drawEngravedText("萬", in: botRect, cg: cg,
                             color: wanColor, weight: .heavy, fontFraction: 0.82, dark: dark)

        case .dots:
            drawDots(count: tile.value, in: rect, cg: cg, dark: dark)

        case .bamboos:
            if tile.value == 1 {
                drawBambooBird(in: rect, cg: cg, dark: dark)
            } else {
                drawBamboos(count: tile.value, in: rect, cg: cg, dark: dark)
            }

        case .winds:
            let color = dark ? UIColor(white: 0.95, alpha: 1) : UIColor(red: 0.12, green: 0.13, blue: 0.18, alpha: 1)
            drawEngravedText(tile.shortLabel, in: rect, cg: cg,
                             color: color, weight: .heavy, fontFraction: 0.62, dark: dark)

        case .dragons:
            let color = MHCTileRenderer.dragonColor(tile.code, dark: dark)
            if tile.code == "G_W" {
                drawWhiteDragon(in: rect, cg: cg, color: color)
            } else {
                drawEngravedText(tile.shortLabel, in: rect, cg: cg,
                                 color: color, weight: .heavy, fontFraction: 0.64, dark: dark)
            }
        }
    }

    // MARK: Dots (circles / coins)

    private func drawDots(count: Int, in rect: CGRect, cg: CGContext, dark: Bool) {
        if count == 1 {
            // Ornate single coin centered.
            let d = min(rect.width, rect.height) * 0.52
            let center = CGPoint(x: rect.midX, y: rect.midY)
            drawCoinBead(center: center, diameter: d, cg: cg, dark: dark, ornate: true, index: 0)
            return
        }
        let area = rect.insetBy(dx: rect.width * 0.16, dy: rect.height * 0.12)
        let points = MHCTileRenderer.gridPoints(count: count, in: area)
        let d = rect.width * (count >= 7 ? 0.21 : count >= 4 ? 0.24 : 0.28)
        for (i, p) in points.enumerated() {
            drawCoinBead(center: p, diameter: d, cg: cg, dark: dark, ornate: false, index: i)
        }
    }

    /// A layered, slightly 3D bead. Colors cycle through the classic blue/green/red dot palette.
    private func drawCoinBead(center: CGPoint, diameter: CGFloat, cg: CGContext,
                              dark: Bool, ornate: Bool, index: Int) {
        let palette = MHCTileRenderer.dotPalette(dark: dark)
        let base = palette[index % palette.count]
        let r = diameter / 2

        // Drop shadow.
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: diameter * 0.06),
                     blur: diameter * 0.12,
                     color: UIColor.black.withAlphaComponent(dark ? 0.5 : 0.28).cgColor)
        let outer = UIBezierPath(ovalIn: CGRect(x: center.x - r, y: center.y - r, width: diameter, height: diameter))
        base.setFill()
        outer.fill()
        cg.restoreGState()

        // Radial shading for sphere look.
        cg.saveGState()
        outer.addClip()
        let light = base.lighter(by: 0.45)
        let darkEdge = base.darker(by: 0.30)
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: [light.cgColor, base.cgColor, darkEdge.cgColor] as CFArray,
                                 locations: [0, 0.55, 1]) {
            cg.drawRadialGradient(grad,
                                  startCenter: CGPoint(x: center.x - r * 0.3, y: center.y - r * 0.3),
                                  startRadius: 0,
                                  endCenter: center, endRadius: r,
                                  options: [])
        }
        cg.restoreGState()

        // Inner ring + center hole — gives the "coin/dot" feel.
        let ring = UIBezierPath(ovalIn: CGRect(x: center.x - r * 0.62, y: center.y - r * 0.62,
                                               width: diameter * 0.62, height: diameter * 0.62))
        ring.lineWidth = max(0.75, diameter * 0.05)
        UIColor.white.withAlphaComponent(0.55).setStroke()
        ring.stroke()

        if ornate {
            // Extra concentric ring for the grand 1-dot coin.
            let ring2 = UIBezierPath(ovalIn: CGRect(x: center.x - r * 0.85, y: center.y - r * 0.85,
                                                    width: diameter * 0.85, height: diameter * 0.85))
            ring2.lineWidth = max(0.75, diameter * 0.04)
            base.darker(by: 0.25).setStroke()
            ring2.stroke()

            let petals = 8
            for k in 0..<petals {
                let angle = CGFloat(k) / CGFloat(petals) * .pi * 2
                let pr = r * 0.42
                let pt = CGPoint(x: center.x + cos(angle) * pr, y: center.y + sin(angle) * pr)
                let dot = UIBezierPath(ovalIn: CGRect(x: pt.x - diameter * 0.05, y: pt.y - diameter * 0.05,
                                                      width: diameter * 0.10, height: diameter * 0.10))
                MHCTileRenderer.dragonRed(dark: dark).setFill()
                dot.fill()
            }
        }

        let center0 = UIBezierPath(ovalIn: CGRect(x: center.x - r * 0.16, y: center.y - r * 0.16,
                                                  width: diameter * 0.16, height: diameter * 0.16))
        UIColor.white.withAlphaComponent(0.7).setFill()
        center0.fill()

        // Top-left specular highlight.
        let hl = UIBezierPath(ovalIn: CGRect(x: center.x - r * 0.55, y: center.y - r * 0.62,
                                             width: diameter * 0.3, height: diameter * 0.22))
        UIColor.white.withAlphaComponent(0.55).setFill()
        hl.fill()
    }

    // MARK: Bamboo sticks

    private func drawBamboos(count: Int, in rect: CGRect, cg: CGContext, dark: Bool) {
        let area = rect.insetBy(dx: rect.width * 0.2, dy: rect.height * 0.1)
        let points = MHCTileRenderer.gridPoints(count: count, in: area)
        let stickW = rect.width * 0.085
        let stickH = rect.height * (count >= 7 ? 0.20 : count >= 4 ? 0.24 : 0.28)

        for (i, p) in points.enumerated() {
            // Center stick of odd counts gets a red accent (traditional).
            let isCenterRed = (count % 2 == 1) && i == count / 2 && count >= 3
            let green = dark ? UIColor(red: 0.36, green: 0.78, blue: 0.46, alpha: 1)
                             : UIColor(red: 0.13, green: 0.55, blue: 0.27, alpha: 1)
            let color = isCenterRed ? MHCTileRenderer.dragonRed(dark: dark) : green
            drawBambooStick(center: p, width: stickW, height: stickH, color: color, cg: cg)
        }
    }

    private func drawBambooStick(center: CGPoint, width: CGFloat, height: CGFloat,
                                 color: UIColor, cg: CGContext) {
        let rect = CGRect(x: center.x - width / 2, y: center.y - height / 2, width: width, height: height)

        // Shadow + body.
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: height * 0.04),
                     blur: width * 0.4, color: UIColor.black.withAlphaComponent(0.25).cgColor)
        let body = UIBezierPath(roundedRect: rect, cornerRadius: width * 0.5)
        color.setFill()
        body.fill()
        cg.restoreGState()

        // Vertical sheen.
        cg.saveGState()
        body.addClip()
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: [color.lighter(by: 0.4).cgColor, color.cgColor, color.darker(by: 0.25).cgColor] as CFArray,
                                 locations: [0, 0.4, 1]) {
            cg.drawLinearGradient(grad,
                                  start: CGPoint(x: rect.minX, y: rect.midY),
                                  end: CGPoint(x: rect.maxX, y: rect.midY), options: [])
        }
        cg.restoreGState()

        // Two bamboo node rings.
        let darkLine = color.darker(by: 0.4)
        darkLine.setStroke()
        for fy in [0.36, 0.64] {
            let y = rect.minY + rect.height * CGFloat(fy)
            let node = UIBezierPath()
            node.move(to: CGPoint(x: rect.minX, y: y))
            node.addLine(to: CGPoint(x: rect.maxX, y: y))
            node.lineWidth = max(0.6, width * 0.16)
            node.stroke()
        }

        // End caps to suggest cut segments.
        color.darker(by: 0.3).setStroke()
        let topCap = UIBezierPath(ovalIn: CGRect(x: rect.minX, y: rect.minY - width * 0.1,
                                                 width: width, height: width * 0.5))
        topCap.lineWidth = max(0.5, width * 0.12)
        topCap.stroke()
    }

    /// The famous 1-Bamboo bird (sparrow / peacock), stylised but recognisable.
    private func drawBambooBird(in rect: CGRect, cg: CGContext, dark: Bool) {
        let green = dark ? UIColor(red: 0.40, green: 0.80, blue: 0.50, alpha: 1)
                         : UIColor(red: 0.12, green: 0.52, blue: 0.28, alpha: 1)
        let red = MHCTileRenderer.dragonRed(dark: dark)
        let blue = dark ? UIColor(red: 0.45, green: 0.70, blue: 0.98, alpha: 1)
                        : UIColor(red: 0.14, green: 0.40, blue: 0.78, alpha: 1)

        let cx = rect.midX
        let w = rect.width, h = rect.height

        // Body (teardrop) — green, pointing down-left.
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: h * 0.01),
                     blur: w * 0.05, color: UIColor.black.withAlphaComponent(0.3).cgColor)
        let body = UIBezierPath()
        body.move(to: CGPoint(x: cx, y: rect.minY + h * 0.30))
        body.addCurve(to: CGPoint(x: cx + w * 0.16, y: rect.minY + h * 0.62),
                      controlPoint1: CGPoint(x: cx + w * 0.18, y: rect.minY + h * 0.34),
                      controlPoint2: CGPoint(x: cx + w * 0.20, y: rect.minY + h * 0.5))
        body.addCurve(to: CGPoint(x: cx, y: rect.minY + h * 0.74),
                      controlPoint1: CGPoint(x: cx + w * 0.12, y: rect.minY + h * 0.70),
                      controlPoint2: CGPoint(x: cx + w * 0.06, y: rect.minY + h * 0.74))
        body.addCurve(to: CGPoint(x: cx - w * 0.16, y: rect.minY + h * 0.62),
                      controlPoint1: CGPoint(x: cx - w * 0.06, y: rect.minY + h * 0.74),
                      controlPoint2: CGPoint(x: cx - w * 0.12, y: rect.minY + h * 0.70))
        body.addCurve(to: CGPoint(x: cx, y: rect.minY + h * 0.30),
                      controlPoint1: CGPoint(x: cx - w * 0.20, y: rect.minY + h * 0.5),
                      controlPoint2: CGPoint(x: cx - w * 0.18, y: rect.minY + h * 0.34))
        green.setFill()
        body.fill()
        cg.restoreGState()

        // Wing accent.
        let wing = UIBezierPath()
        wing.move(to: CGPoint(x: cx, y: rect.minY + h * 0.38))
        wing.addQuadCurve(to: CGPoint(x: cx + w * 0.10, y: rect.minY + h * 0.60),
                          controlPoint: CGPoint(x: cx + w * 0.16, y: rect.minY + h * 0.46))
        wing.addQuadCurve(to: CGPoint(x: cx, y: rect.minY + h * 0.5),
                          controlPoint: CGPoint(x: cx + w * 0.04, y: rect.minY + h * 0.58))
        green.darker(by: 0.3).setFill()
        wing.fill()

        // Head.
        let headR = w * 0.10
        let head = UIBezierPath(ovalIn: CGRect(x: cx - headR, y: rect.minY + h * 0.16,
                                               width: headR * 2, height: headR * 2))
        red.setFill()
        head.fill()

        // Eye.
        let eye = UIBezierPath(ovalIn: CGRect(x: cx - headR * 0.3, y: rect.minY + h * 0.20,
                                              width: headR * 0.5, height: headR * 0.5))
        UIColor.white.setFill(); eye.fill()

        // Beak.
        let beak = UIBezierPath()
        beak.move(to: CGPoint(x: cx, y: rect.minY + h * 0.12))
        beak.addLine(to: CGPoint(x: cx - w * 0.05, y: rect.minY + h * 0.06))
        beak.addLine(to: CGPoint(x: cx + w * 0.03, y: rect.minY + h * 0.10))
        beak.close()
        UIColor(red: 0.95, green: 0.7, blue: 0.2, alpha: 1).setFill()
        beak.fill()

        // Tail feathers (blue + red) splaying down.
        for (i, c) in [blue, green, red].enumerated() {
            let offset = CGFloat(i - 1) * w * 0.07
            let tail = UIBezierPath()
            tail.move(to: CGPoint(x: cx, y: rect.minY + h * 0.70))
            tail.addQuadCurve(to: CGPoint(x: cx + offset, y: rect.minY + h * 0.94),
                              controlPoint: CGPoint(x: cx + offset * 1.4, y: rect.minY + h * 0.82))
            tail.lineWidth = w * 0.05
            tail.lineCapStyle = .round
            c.setStroke()
            tail.stroke()
        }

        // Perch (small green base).
        let perch = UIBezierPath(roundedRect: CGRect(x: cx - w * 0.18, y: rect.minY + h * 0.90,
                                                     width: w * 0.36, height: h * 0.05),
                                 cornerRadius: h * 0.025)
        green.darker(by: 0.2).setFill()
        perch.fill()
    }

    // MARK: White dragon (engraved blue frame)

    private func drawWhiteDragon(in rect: CGRect, cg: CGContext, color: UIColor) {
        let frame = rect.insetBy(dx: rect.width * 0.16, dy: rect.height * 0.14)
        let path = UIBezierPath(roundedRect: frame, cornerRadius: rect.width * 0.06)
        path.lineWidth = max(1.5, rect.width * 0.06)
        color.setStroke()
        path.stroke()
        // Inner corner ticks for a decorative frame.
        let inset = rect.width * 0.04
        let inner = UIBezierPath(roundedRect: frame.insetBy(dx: inset, dy: inset),
                                 cornerRadius: rect.width * 0.04)
        inner.lineWidth = max(0.75, rect.width * 0.02)
        color.withAlphaComponent(0.6).setStroke()
        inner.stroke()
    }

    // MARK: Engraved text

    private func drawEngravedText(_ text: String, in rect: CGRect, cg: CGContext,
                                  color: UIColor, weight: UIFont.Weight,
                                  fontFraction: CGFloat, dark: Bool) {
        let fontSize = rect.height * fontFraction
        let font = UIFont.systemFont(ofSize: fontSize, weight: weight)
        let style = NSMutableParagraphStyle()
        style.alignment = .center

        let measure: [NSAttributedString.Key: Any] = [.font: font, .paragraphStyle: style]
        let bounding = (text as NSString).boundingRect(
            with: CGSize(width: rect.width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin], attributes: measure, context: nil)
        let y = rect.midY - bounding.height / 2
        let drawRect = CGRect(x: rect.minX, y: y, width: rect.width, height: bounding.height)

        // Emboss: light copy offset down-right (light mode) or up (dark) then main color.
        let highlight = dark ? UIColor.black.withAlphaComponent(0.35) : UIColor.white.withAlphaComponent(0.9)
        let dy = max(0.5, rect.height * 0.012)
        (text as NSString).draw(in: drawRect.offsetBy(dx: dy, dy: dy),
                                withAttributes: [.font: font, .paragraphStyle: style, .foregroundColor: highlight])
        (text as NSString).draw(in: drawRect,
                                withAttributes: [.font: font, .paragraphStyle: style, .foregroundColor: color])
    }

    // MARK: Palettes

    static func dotPalette(dark: Bool) -> [UIColor] {
        if dark {
            return [
                UIColor(red: 0.45, green: 0.70, blue: 0.98, alpha: 1),
                UIColor(red: 0.40, green: 0.80, blue: 0.55, alpha: 1),
                UIColor(red: 0.95, green: 0.45, blue: 0.45, alpha: 1)
            ]
        }
        return [
            UIColor(red: 0.16, green: 0.45, blue: 0.80, alpha: 1),
            UIColor(red: 0.13, green: 0.55, blue: 0.30, alpha: 1),
            UIColor(red: 0.82, green: 0.22, blue: 0.20, alpha: 1)
        ]
    }

    static func dragonRed(dark: Bool) -> UIColor {
        dark ? UIColor(red: 0.95, green: 0.40, blue: 0.40, alpha: 1)
             : UIColor(red: 0.78, green: 0.14, blue: 0.14, alpha: 1)
    }

    static func suitColor(_ suit: MHCTileSuit, dark: Bool) -> UIColor {
        switch suit {
        case .characters: return dragonRed(dark: dark)
        case .dots:       return dotPalette(dark: dark)[0]
        case .bamboos:    return dark ? UIColor(red: 0.40, green: 0.80, blue: 0.50, alpha: 1) : UIColor(red: 0.13, green: 0.55, blue: 0.27, alpha: 1)
        case .winds:      return dark ? UIColor(white: 0.92, alpha: 1) : UIColor(white: 0.15, alpha: 1)
        case .dragons:    return dark ? UIColor(white: 0.92, alpha: 1) : UIColor(white: 0.15, alpha: 1)
        }
    }

    static func dragonColor(_ code: String, dark: Bool) -> UIColor {
        switch code {
        case "G_R": return dragonRed(dark: dark)
        case "G_G": return dark ? UIColor(red: 0.35, green: 0.82, blue: 0.50, alpha: 1) : UIColor(red: 0.10, green: 0.55, blue: 0.25, alpha: 1)
        default:    return dark ? UIColor(red: 0.50, green: 0.72, blue: 0.98, alpha: 1) : UIColor(red: 0.16, green: 0.42, blue: 0.78, alpha: 1)
        }
    }

    // MARK: Pip layout

    /// Returns evenly distributed points for 1...9 pips inside a rect.
    static func gridPoints(count: Int, in rect: CGRect) -> [CGPoint] {
        guard count > 0 else { return [] }
        func p(_ cx: CGFloat, _ cy: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * cx, y: rect.minY + rect.height * cy)
        }
        switch count {
        case 1: return [p(0.5, 0.5)]
        case 2: return [p(0.5, 0.22), p(0.5, 0.78)]
        case 3: return [p(0.22, 0.18), p(0.5, 0.5), p(0.78, 0.82)]
        case 4: return [p(0.28, 0.24), p(0.72, 0.24), p(0.28, 0.76), p(0.72, 0.76)]
        case 5: return [p(0.24, 0.2), p(0.76, 0.2), p(0.5, 0.5), p(0.24, 0.8), p(0.76, 0.8)]
        case 6: return [p(0.28, 0.2), p(0.72, 0.2), p(0.28, 0.5), p(0.72, 0.5), p(0.28, 0.8), p(0.72, 0.8)]
        case 7: return [p(0.5, 0.14), p(0.28, 0.4), p(0.72, 0.4), p(0.5, 0.4), p(0.28, 0.74), p(0.72, 0.74), p(0.5, 0.74)]
        case 8: return [p(0.28, 0.16), p(0.72, 0.16), p(0.28, 0.39), p(0.72, 0.39), p(0.28, 0.61), p(0.72, 0.61), p(0.28, 0.84), p(0.72, 0.84)]
        default: // 9
            var pts: [CGPoint] = []
            for row in 0..<3 { for col in 0..<3 {
                pts.append(p(0.26 + CGFloat(col) * 0.24, 0.2 + CGFloat(row) * 0.3))
            } }
            return pts
        }
    }
}

// MARK: - Color helpers

extension UIColor {
    func lighter(by amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else { return self }
        return UIColor(red: min(r + amount, 1), green: min(g + amount, 1),
                       blue: min(b + amount, 1), alpha: a)
    }
    func darker(by amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else { return self }
        return UIColor(red: max(r - amount, 0), green: max(g - amount, 0),
                       blue: max(b - amount, 0), alpha: a)
    }
}

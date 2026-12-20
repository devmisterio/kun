import AppKit

enum IndicatorStyle: String, CaseIterable {
    case bar, square, menuBar

    var title: String {
        switch self {
        case .bar: text("Köşede ince çubuk", "Thin bar in the corner")
        case .square: text("Altta klasik kare", "Classic square at the bottom")
        case .menuBar: text("Yalnız menü çubuğunda", "Only in the menu bar")
        }
    }

    static var selected: IndicatorStyle {
        get { UserDefaults.standard.string(forKey: "indicatorStyle").flatMap(IndicatorStyle.init) ?? .bar }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "indicatorStyle") }
    }
}

/// Parlaklık tuşuna basınca değeri kısa süre gösterir.
final class Indicator {
    private let statusItem: NSStatusItem
    private let menuBarTitle: String
    private let panel: NSPanel
    private var hideTimer: Timer?

    init(statusItem: NSStatusItem) {
        self.statusItem = statusItem
        menuBarTitle = statusItem.button?.title ?? ""
        panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
    }

    func show(percent: Int, name: String, on screen: NSScreen) {
        hideTimer?.invalidate()
        let style = IndicatorStyle.selected
        if style == .menuBar {
            panel.orderOut(nil)
            statusItem.button?.title = "☀︎ " + Language.percent(percent)
        } else {
            statusItem.button?.title = menuBarTitle
            let view = IndicatorView(style: style, percent: percent, name: name)
            panel.setFrame(Self.frame(for: style, size: view.frame.size, on: screen), display: false)
            panel.contentView = view
            panel.alphaValue = 1
            panel.orderFrontRegardless()
        }
        let timer = Timer(timeInterval: 1.5, repeats: false) { [weak self] _ in self?.hide() }
        RunLoop.main.add(timer, forMode: .common)
        hideTimer = timer
    }

    private func hide() {
        hideTimer = nil
        statusItem.button?.title = menuBarTitle
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.25
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            if let self, self.hideTimer == nil { self.panel.orderOut(nil) }  // solarken yeniden basıldıysa açık kalsın
        })
    }

    static func frame(for style: IndicatorStyle, size: NSSize, on screen: NSScreen) -> NSRect {
        let origin = style == .square
            ? NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.minY + 140)
            : NSPoint(x: screen.visibleFrame.maxX - size.width - 12, y: screen.visibleFrame.maxY - size.height - 10)
        return NSRect(origin: origin, size: size)
    }
}

/// Göstergenin çizimi: ince çubuk ya da klasik kare.
final class IndicatorView: NSView {
    private let style: IndicatorStyle
    private let percent: Int
    private let name: String

    init(style: IndicatorStyle, percent: Int, name: String) {
        self.style = style
        self.percent = percent
        self.name = name
        super.init(frame: NSRect(origin: .zero, size: style == .square ? NSSize(width: 200, height: 200) : NSSize(width: 300, height: 68)))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    override func draw(_ dirtyRect: NSRect) {
        let radius: CGFloat = style == .square ? 26 : 20
        fill(bounds, radius: radius, NSColor(srgbRed: 0.086, green: 0.106, blue: 0.16, alpha: 0.88))
        style == .square ? drawSquare() : drawBar()
    }

    private func drawBar() {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byTruncatingTail
        name.draw(in: NSRect(x: 18, y: 40, width: 264, height: 17), withAttributes: [
            .font: NSFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor(white: 1, alpha: 0.75), .paragraphStyle: paragraph])
        drawSun(center: NSPoint(x: 27, y: 24), size: 15, color: .white)
        let track = NSRect(x: 46, y: 21, width: 186, height: 6)
        fill(track, radius: 3, NSColor(white: 1, alpha: 0.25))
        if percent > 0 {
            fill(NSRect(x: track.minX, y: track.minY, width: max(6, track.width * CGFloat(percent) / 100), height: 6), radius: 3, .white)
        }
        let label = NSAttributedString(string: Language.percent(percent), attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 14, weight: .semibold), .foregroundColor: NSColor.white])
        label.draw(at: NSPoint(x: 284 - label.size().width, y: 24 - label.size().height / 2))
    }

    private func drawSquare() {
        drawSun(center: NSPoint(x: 100, y: 116), size: 78, color: NSColor(srgbRed: 1, green: 0.76, blue: 0.3, alpha: 1))
        let lit = Int((Double(percent) * 16 / 100).rounded())
        for index in 0..<16 {
            fill(NSRect(x: 20 + CGFloat(index) * 10, y: 28, width: 8, height: 10), radius: 1, NSColor(white: 1, alpha: index < lit ? 1 : 0.2))
        }
    }

    private func drawSun(center: NSPoint, size: CGFloat, color: NSColor) {
        let configuration = NSImage.SymbolConfiguration(pointSize: size, weight: .medium).applying(.init(paletteColors: [color]))
        guard let sun = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)?.withSymbolConfiguration(configuration) else { return }
        sun.draw(in: NSRect(x: center.x - sun.size.width / 2, y: center.y - sun.size.height / 2, width: sun.size.width, height: sun.size.height))
    }

    private func fill(_ rect: NSRect, radius: CGFloat, _ color: NSColor) {
        color.setFill()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
    }
}

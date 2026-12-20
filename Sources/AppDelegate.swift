import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()
    private let queue = DispatchQueue(label: "kun.brightness", qos: .userInitiated)
    private var rows: [MonitorRow] = []
    private var listDisplays = Display.online

    private lazy var indicator = Indicator(statusItem: statusItem)
    private lazy var keys = BrightnessKeys { [weak self] up in self?.keyPressed(up: up) }
    private lazy var settings = SettingsWindow(
        onStyleChange: { [weak self] in self?.previewIndicator() },
        onPermission: { [weak self] in self?.keys.startIfAllowed() })
    private var lastRefresh = Date.distantPast
    private var isRefreshing = false
    private var waitingPresses: [(row: MonitorRow, up: Bool)] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.title = "𐰚𐰇𐰤"  // kün, Eski Türkçe: güneş, gün
        statusItem.button?.font = .systemFont(ofSize: 15)
        statusItem.button?.toolTip = text("Kün: monitör parlaklığı", "Kün: monitor brightness")
        statusItem.button?.setAccessibilityLabel(text("Kün, monitör parlaklığı", "Kün, monitor brightness"))

        menu.delegate = self
        menu.addItem(.sectionHeader(title: "Kün  𐰚𐰇𐰤"))
        menu.addItem(.separator())
        menu.addItem(withTitle: text("Ayarlar…", "Settings…"), action: #selector(openSettings), keyEquivalent: ",").target = self
        menu.addItem(withTitle: text("Çık", "Quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        menuNeedsUpdate(menu)
        refresh()
        keys.startIfAllowed()
    }

    /// Satırları o anda bağlı ekranlara uydurur.
    func menuNeedsUpdate(_ menu: NSMenu) {
        let displays = listDisplays()
        guard displays != rows.map(\.display) else { return }
        let old = rows
        old.forEach { menu.removeItem($0.item) }
        rows = displays.map { display in
            old.first { $0.display == display } ?? MonitorRow(display: display, queue: queue)
        }
        for (index, row) in rows.enumerated() { menu.insertItem(row.item, at: index + 1) }  // 0: başlık
    }

    func menuWillOpen(_ menu: NSMenu) {
        keys.startIfAllowed()
        refresh()
    }

    /// Değerleri ekranlardan okur; monitörün kendi düğmesiyle yapılan değişiklik de böyle görünür.
    private func refresh() {
        let rows = self.rows
        rows.forEach { $0.menuOpened() }
        isRefreshing = true
        queue.async {
            let controls = Display.controls(for: rows.map(\.display))
            for row in rows {
                let control = controls[row.display.id]
                let percent = control?.readPercent()
                DispatchQueue.main.async { row.update(control: control, percent: percent) }
            }
            DispatchQueue.main.async { self.refreshFinished() }
        }
    }

    private func refreshFinished() {
        isRefreshing = false
        lastRefresh = Date()
        let presses = waitingPresses
        waitingPresses = []
        presses.forEach { step($0.row, up: $0.up) }
    }

    /// Farenin bulunduğu ekranı bir basamak değiştirir. Bir süredir okunmadıysa önce monitördeki değeri okur.
    func keyPressed(up: Bool) {
        menuNeedsUpdate(menu)
        guard let id = NSScreen.underMouse?.displayID, let row = rows.first(where: { $0.display.id == id }) else { return }
        if !isRefreshing, Date().timeIntervalSince(lastRefresh) < 10 {
            step(row, up: up)
        } else {
            waitingPresses.append((row, up))
            if !isRefreshing { refresh() }
        }
    }

    private func step(_ row: MonitorRow, up: Bool) {
        guard let percent = row.step(up: up) else { return }
        lastRefresh = Date()
        if let screen = NSScreen.screens.first(where: { $0.displayID == row.display.id }) {
            indicator.show(percent: percent, name: row.display.name, on: screen)
        }
    }

    private func previewIndicator() {
        guard let screen = settings.screen ?? NSScreen.main else { return }
        let row = rows.first { $0.display.id == screen.displayID }
        indicator.show(percent: row?.percent ?? 70, name: row?.display.name ?? screen.localizedName, on: screen)
    }

    @objc private func openSettings() { settings.open() }
}

extension NSScreen {
    var displayID: CGDirectDisplayID? {
        deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }

    static var underMouse: NSScreen? {
        screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
    }
}

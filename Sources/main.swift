import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()
    private let queue = DispatchQueue(label: "kun.brightness", qos: .userInitiated)
    private var rows: [MonitorRow] = []
    private var listDisplays = Display.online

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.title = "𐰚𐰇𐰤"  // kün, Eski Türkçe: güneş, gün
        statusItem.button?.font = .systemFont(ofSize: 15)
        statusItem.button?.toolTip = "Kün: monitör parlaklığı"
        statusItem.button?.setAccessibilityLabel("Kün, monitör parlaklığı")

        menu.delegate = self
        menu.addItem(.sectionHeader(title: "Kün  𐰚𐰇𐰤"))
        menu.addItem(.separator())
        menu.addItem(withTitle: "Çık", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        menuNeedsUpdate(menu)
        refresh()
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
        refresh()
    }

    /// Değerleri ekranlardan okur; monitörün kendi düğmesiyle yapılan değişiklik de böyle görünür.
    private func refresh() {
        let rows = self.rows
        rows.forEach { $0.menuOpened() }
        queue.async {
            let controls = Display.controls(for: rows.map(\.display))
            for row in rows {
                let control = controls[row.display.id]
                let percent = control?.readPercent()
                DispatchQueue.main.async { row.update(control: control, percent: percent) }
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

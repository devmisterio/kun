import AppKit

/// Bir ekranın menü satırı ve yazma sırası. Yalnız ana iş parçacığında kullanılır.
final class MonitorRow {
    private static let noAnswer = text("Monitör yanıt vermiyor", "The monitor is not responding")

    let display: Display
    let item = NSMenuItem()

    private let view: BrightnessView
    private let queue: DispatchQueue
    private var control: BrightnessControl?
    private(set) var percent: Int?
    private var pendingPercent: Int?
    private var isWriting = false
    private var changedSinceOpen = false

    init(display: Display, queue: DispatchQueue) {
        self.display = display
        self.queue = queue
        view = BrightnessView(name: display.name)
        item.view = view
        view.onChange = { [weak self] percent in self?.set(percent) }
    }

    func menuOpened() {
        changedSinceOpen = false
    }

    /// Monitörden okunan değeri gösterir; kullanıcı o arada kaydırdıysa onun değerine dokunmaz.
    func update(control: BrightnessControl?, percent: Int?) {
        self.control = control
        guard !changedSinceOpen else { return }
        self.percent = percent
        if let percent {
            view.show(.percent(percent))
        } else {
            view.show(.message(control == nil ? text("Bu bağlantıdan ayarlanamıyor", "Can't be set on this connection") : Self.noAnswer))
        }
    }

    /// Parlaklık tuşuyla bir basamak değiştirir ve yeni değeri verir.
    /// Ayarlanamayan ekranda ve parlaklığını zaten macOS'un ayarladığı ekranda `nil`.
    func step(up: Bool) -> Int? {
        guard control is DDCControl, let percent else { return nil }
        let next = BrightnessKeys.nextLevel(from: percent, up: up)
        view.show(.percent(next))
        if next != percent { set(next) }
        return next
    }

    /// Kaydırırken ara değerleri atlar, en son değeri her zaman yazar.
    private func set(_ percent: Int) {
        changedSinceOpen = true
        self.percent = percent
        pendingPercent = percent
        writeNext()
    }

    private func writeNext() {
        guard !isWriting, let control, let percent = pendingPercent else { return }
        pendingPercent = nil
        isWriting = true
        queue.async {
            let written = control.write(percent: percent)
            DispatchQueue.main.async {
                self.isWriting = false
                if !written { self.view.show(.message(Self.noAnswer)) }
                self.writeNext()
            }
        }
    }
}

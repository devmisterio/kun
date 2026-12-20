import AppKit

/// O anda bağlı bir ekran.
struct Display: Equatable {
    let id: CGDirectDisplayID
    let name: String
    let edid: EDID

    /// Bağlı bütün ekranlar, masaüstündeki yerleşime göre soldan sağa.
    static func online() -> [Display] {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(UInt32(ids.count), &ids, &count) == .success else { return [] }

        var names: [CGDirectDisplayID: String] = [:]
        for screen in NSScreen.screens {
            if let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID {
                names[id] = screen.localizedName
            }
        }
        return ids.prefix(Int(count))
            .sorted { CGDisplayBounds($0).minX < CGDisplayBounds($1).minX }
            .map { id in
                Display(id: id,
                        name: names[id] ?? (CGDisplayIsBuiltin(id) != 0 ? "MacBook ekranı" : "Harici monitör"),
                        edid: EDID(vendor: CGDisplayVendorNumber(id), model: CGDisplayModelNumber(id), serial: CGDisplaySerialNumber(id)))
            }
    }

    /// Her ekran için parlaklık yolunu bulur. Sonuçta olmayan ekran ayarlanamıyor demektir.
    static func controls(for displays: [Display]) -> [CGDirectDisplayID: BrightnessControl] {
        var controls: [CGDirectDisplayID: BrightnessControl] = [:]
        for display in displays {
            if let system = SystemControl(id: display.id) { controls[display.id] = system }
        }
        let services = DDC.services()
        let external = displays.filter { controls[$0.id] == nil }
        for (id, index) in match(external, with: services.map(\.edid)) {
            controls[id] = DDCControl(service: services[index].service)
        }
        return controls
    }

    /// Ekranları EDID listesindeki sıralarla eşleştirir. Aynı model iki monitörü önce seri numarası ayırır.
    static func match(_ displays: [Display], with edids: [EDID?]) -> [CGDirectDisplayID: Int] {
        var result: [CGDirectDisplayID: Int] = [:]
        var free = Array(edids.indices)
        func pair(_ same: (EDID, EDID) -> Bool) {
            for display in displays where result[display.id] == nil {
                guard let position = free.firstIndex(where: { edids[$0].map { same($0, display.edid) } ?? false }) else { continue }
                result[display.id] = free.remove(at: position)
            }
        }
        pair { $0 == $1 }
        pair { $0.vendor == $1.vendor && $0.model == $1.model }

        // EDID okunamadıysa yalnız tek olasılık kaldığında eşleştir.
        let left = displays.filter { result[$0.id] == nil }
        if left.count == 1, free.count == 1, edids[free[0]] == nil { result[left[0].id] = free[0] }
        return result
    }
}

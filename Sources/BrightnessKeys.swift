import AppKit

/// Klavyedeki parlaklık tuşlarını dinler. Yalnız medya tuşu olaylarını ister; harf ve rakam tuşları buraya gelmez.
/// macOS bunun için Giriş İzleme izni ister.
final class BrightnessKeys {
    static let levels = (0...16).map { Int((Double($0) * 6.25).rounded()) }  // macOS gibi 16 basamak

    static var isAllowed: Bool { CGPreflightListenEventAccess() }

    private var tap: CFMachPort?
    private let onPress: (_ up: Bool) -> Void

    init(onPress: @escaping (_ up: Bool) -> Void) { self.onPress = onPress }

    /// İzin varsa dinlemeye başlar; zaten dinliyorsa bir şey yapmaz.
    func startIfAllowed() {
        guard tap == nil, Self.isAllowed else { return }
        tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .tailAppendEventTap, options: .listenOnly,
            eventsOfInterest: 1 << NSEvent.EventType.systemDefined.rawValue,
            callback: { _, type, event, context in
                let keys = Unmanaged<BrightnessKeys>.fromOpaque(context!).takeUnretainedValue()
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    if let tap = keys.tap { CGEvent.tapEnable(tap: tap, enable: true) }
                } else if let event = NSEvent(cgEvent: event), let up = BrightnessKeys.direction(of: event) {
                    keys.onPress(up)
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque())
        guard let tap else { return }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
    }

    /// Parlaklık artırda `true`, azaltta `false`; başka tuşta ve tuş bırakılınca `nil`. Basılı tutma tekrarları da sayılır.
    static func direction(of event: NSEvent) -> Bool? {
        guard event.type == .systemDefined, event.subtype.rawValue == 8,  // NX_SUBTYPE_AUX_CONTROL_BUTTONS
              (event.data1 >> 8) & 0xFF == 0xA else { return nil }        // NX_KEYDOWN
        switch (event.data1 >> 16) & 0xFFFF {
        case 2: return true    // NX_KEYTYPE_BRIGHTNESS_UP
        case 3: return false   // NX_KEYTYPE_BRIGHTNESS_DOWN
        default: return nil
        }
    }

    static func nextLevel(from percent: Int, up: Bool) -> Int {
        up ? levels.first { $0 > percent } ?? 100 : levels.last { $0 < percent } ?? 0
    }
}

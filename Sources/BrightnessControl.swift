import CoreGraphics
import Foundation

/// Bir ekranın parlaklığını okuyup yazmanın yolu. Yalnız arka plan kuyruğunda çağrılır.
protocol BrightnessControl {
    func readPercent() -> Int?
    func write(percent: Int) -> Bool
}

/// Harici monitörler: DDC/CI.
final class DDCControl: BrightnessControl {
    private let service: CFTypeRef
    private var maxValue = 100

    init(service: CFTypeRef) { self.service = service }

    func readPercent() -> Int? {
        guard let reading = DDC.read(service) else { return nil }
        maxValue = reading.max
        return Int((Double(reading.current) * 100 / Double(reading.max)).rounded())
    }

    func write(percent: Int) -> Bool {
        DDC.write(Int((Double(percent) * Double(maxValue) / 100).rounded()), to: service)
    }
}

/// MacBook'un kendi ekranı ve Apple monitörleri: macOS'un (belgelenmemiş) DisplayServices işlevleri.
struct SystemControl: BrightnessControl {
    private typealias CanChange = @convention(c) (CGDirectDisplayID) -> Bool
    private typealias Get = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias Set = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private static let library = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_LAZY)
    private static func function<T>(_ name: String, _ type: T.Type) -> T? {
        guard let library, let symbol = dlsym(library, name) else { return nil }
        return unsafeBitCast(symbol, to: type)
    }
    private static let canChange = function("DisplayServicesCanChangeBrightness", CanChange.self)
    private static let get = function("DisplayServicesGetBrightness", Get.self)
    private static let set = function("DisplayServicesSetBrightness", Set.self)

    private let id: CGDirectDisplayID

    /// macOS bu ekranın parlaklığını kendisi ayarlayamıyorsa `nil`.
    init?(id: CGDirectDisplayID) {
        guard let canChange = Self.canChange, canChange(id) else { return nil }
        self.id = id
    }

    func readPercent() -> Int? {
        var value: Float = 0
        guard let get = Self.get, get(id, &value) == 0 else { return nil }
        return Int((min(max(value, 0), 1) * 100).rounded())
    }

    func write(percent: Int) -> Bool {
        guard let set = Self.set else { return false }
        return set(id, Float(percent) / 100) == 0
    }
}

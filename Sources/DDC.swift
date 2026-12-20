import Foundation
import IOKit

/// Monitörün kendini tanıttığı EDID verisinden, ekranla eşleştirmeye yarayan kısım.
struct EDID: Equatable {
    let vendor: UInt32
    let model: UInt32
    let serial: UInt32
}

extension EDID {
    init?(_ data: Data) {
        let b = [UInt8](data)
        guard b.count >= 16 else { return nil }
        vendor = UInt32(b[8]) << 8 | UInt32(b[9])
        model = UInt32(b[10]) | UInt32(b[11]) << 8
        serial = UInt32(b[12]) | UInt32(b[13]) << 8 | UInt32(b[14]) << 16 | UInt32(b[15]) << 24
    }
}

/// Harici monitörlerin parlaklığını DDC/CI ile okur ve yazar (VCP kodu 0x10).
/// Çağrılar bekleme içerir; ana iş parçacığında kullanma.
enum DDC {
    struct Brightness {
        let current: Int
        let max: Int
    }

    private static let chip: UInt32 = 0x37
    private static let host: UInt32 = 0x51
    private static let code: UInt8 = 0x10
    private static let pause: useconds_t = 50_000  // DDC/CI'nin istediği en az bekleme

    /// Bağlı bütün harici monitörlerin bağlantıları.
    static func services() -> [(service: CFTypeRef, edid: EDID?)] {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("DCPAVServiceProxy"), &iterator) == KERN_SUCCESS
        else { return [] }
        defer { IOObjectRelease(iterator) }

        var found: [(service: CFTypeRef, edid: EDID?)] = []
        while case let entry = IOIteratorNext(iterator), entry != 0 {
            defer { IOObjectRelease(entry) }
            let location = IORegistryEntryCreateCFProperty(entry, "Location" as CFString, nil, 0)?
                .takeRetainedValue() as? String
            guard location == "External", let service = IOAVServiceCreateWithService(nil, entry) else { continue }
            var data: CFData?
            let copied = IOAVServiceCopyEDID(service, &data) == kIOReturnSuccess
            found.append((service, copied ? data.flatMap { EDID($0 as Data) } : nil))
        }
        return found
    }

    static func read(_ service: CFTypeRef) -> Brightness? {
        for _ in 0..<5 {
            var request: [UInt8] = [0x82, 0x01, code, 0]
            request[3] = request[0..<3].reduce(0x6E, ^)
            let sent = IOAVServiceWriteI2C(service, chip, host, &request, UInt32(request.count))
            usleep(pause)
            guard sent == kIOReturnSuccess else { continue }

            var reply = [UInt8](repeating: 0, count: 11)
            guard IOAVServiceReadI2C(service, chip, host, &reply, UInt32(reply.count)) == kIOReturnSuccess,
                  reply[0..<10].reduce(0x50, ^) == reply[10],
                  reply[2] == 0x02, reply[3] == 0, reply[4] == code
            else { continue }

            let max = Int(reply[6]) << 8 | Int(reply[7])
            let current = Int(reply[8]) << 8 | Int(reply[9])
            if max > 0 { return Brightness(current: min(current, max), max: max) }
        }
        return nil
    }

    static func write(_ value: Int, to service: CFTypeRef) -> Bool {
        let raw = UInt16(clamping: value)
        var packet: [UInt8] = [0x84, 0x03, code, UInt8(raw >> 8), UInt8(raw & 0xFF), 0]
        packet[5] = packet[0..<5].reduce(0x6E ^ 0x51, ^)
        for _ in 0..<3 {
            let sent = IOAVServiceWriteI2C(service, chip, host, &packet, UInt32(packet.count))
            usleep(pause)
            if sent == kIOReturnSuccess { return true }
        }
        return false
    }
}

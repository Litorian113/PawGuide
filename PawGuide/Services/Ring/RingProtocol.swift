import Foundation

/// Port of the ring's v4 BLE protocol (verified against the vendor's
/// Python SDK `ring_sound.py` 0.3.4 / firmware V2.000.0001.0015).
///
/// Packet layout (11-byte header, big-endian):
///   magic 0x3F | version u16 | command u16 | body_length u32 | body_crc u16 | body
enum RingProtocol {

    static let magic: UInt8 = 0x3F
    static let version: UInt16 = 4
    static let headerLength = 11
    static let maxBodyLength = 5120

    // Commands used by the app.
    enum Command: UInt16 {
        case systemInfoRequest = 0x0101
        case systemInfoResponse = 0x0102
        case timeSyncRequest = 0x0401     // ring -> app
        case timeSyncResponse = 0x0402    // app -> ring
        case audioCountRequest = 0x0501
        case audioCountResponse = 0x0502
        case audioDataFrame = 0x0505      // ring -> app (auto after save)
        case gestureEvent = 0x0702
        case keyDoublePress = 0x0703
        case keySinglePress = 0x0704
    }

    struct Packet {
        let command: UInt16
        let body: Data
    }

    /// Exact port of the SDK's crc16_compute (initial 0xFFFF).
    static func crc16(_ data: Data, initial: UInt16 = 0xFFFF) -> UInt16 {
        var crc = initial
        for byte in data {
            crc = (crc >> 8) | (crc << 8)
            crc ^= UInt16(byte)
            crc ^= (crc & 0xFF) >> 4
            crc ^= (crc << 8) << 4
            crc ^= ((crc & 0xFF) << 4) << 1
        }
        return crc
    }

    /// Build a complete packet ready to write to the RX characteristic.
    static func encode(command: UInt16, body: Data = Data()) -> Data {
        var out = Data(capacity: headerLength + body.count)
        out.append(magic)
        out.appendBigEndian(version)
        out.appendBigEndian(command)
        out.appendBigEndian(UInt32(body.count))
        out.appendBigEndian(body.isEmpty ? 0 : crc16(body))
        out.append(body)
        return out
    }
}

/// Reassembles BLE notification chunks into complete protocol packets.
/// One notification may contain a partial packet or several packets.
final class RingPacketStream {

    private var buffer = Data()

    /// Feed raw BLE bytes; returns every complete packet found.
    func feed(_ chunk: Data) -> [RingProtocol.Packet] {
        buffer.append(chunk)
        var packets: [RingProtocol.Packet] = []

        while true {
            // Resync: drop noise before the magic byte.
            if let start = buffer.firstIndex(of: RingProtocol.magic) {
                if start > buffer.startIndex {
                    buffer.removeSubrange(buffer.startIndex..<start)
                }
            } else {
                buffer.removeAll(keepingCapacity: true)
                break
            }

            guard buffer.count >= RingProtocol.headerLength else { break }

            let version = buffer.readBigEndianU16(at: 1)
            let command = buffer.readBigEndianU16(at: 3)
            let bodyLength = Int(buffer.readBigEndianU32(at: 5))
            let bodyCRC = buffer.readBigEndianU16(at: 9)

            // Header sanity check — if invalid, skip this magic byte and resync.
            guard version <= RingProtocol.version,
                  bodyLength <= RingProtocol.maxBodyLength else {
                buffer.removeFirst()
                continue
            }

            let total = RingProtocol.headerLength + bodyLength
            guard buffer.count >= total else { break } // wait for more chunks

            let body = buffer.subdata(
                in: buffer.index(buffer.startIndex, offsetBy: RingProtocol.headerLength)
                    ..< buffer.index(buffer.startIndex, offsetBy: total)
            )
            buffer.removeFirst(total)

            if body.isEmpty || RingProtocol.crc16(body) == bodyCRC {
                packets.append(.init(command: command, body: body))
            }
            // On CRC mismatch the packet is dropped; stream stays in sync.
        }
        return packets
    }

    func reset() { buffer.removeAll(keepingCapacity: true) }
}

// MARK: - Big-endian helpers

extension Data {
    mutating func appendBigEndian(_ value: UInt16) {
        append(UInt8(value >> 8)); append(UInt8(value & 0xFF))
    }
    mutating func appendBigEndian(_ value: UInt32) {
        append(UInt8((value >> 24) & 0xFF)); append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 8) & 0xFF)); append(UInt8(value & 0xFF))
    }
    /// Offsets are relative to the data's start, independent of slice indices.
    func readBigEndianU16(at offset: Int) -> UInt16 {
        let i = index(startIndex, offsetBy: offset)
        return (UInt16(self[i]) << 8) | UInt16(self[index(after: i)])
    }
    func readBigEndianU32(at offset: Int) -> UInt32 {
        let i = index(startIndex, offsetBy: offset)
        return (UInt32(self[i]) << 24)
            | (UInt32(self[index(i, offsetBy: 1)]) << 16)
            | (UInt32(self[index(i, offsetBy: 2)]) << 8)
            | UInt32(self[index(i, offsetBy: 3)])
    }
    func readLittleEndianU16(at offset: Int) -> UInt16 {
        let i = index(startIndex, offsetBy: offset)
        return UInt16(self[i]) | (UInt16(self[index(after: i)]) << 8)
    }
}

import Foundation

/// Decodes the ring's raw recordings.
///
/// Format on the wire (same as the vendor SDK saves as `.bin`):
///   [u16 little-endian payload length][speex payload] ... repeated
/// Speex Wideband, 16 kHz, mono, 320 samples (20 ms) per frame.
enum SpeexDecoderError: LocalizedError {
    case emptyClip
    case decoderInitFailed
    case noFramesDecoded

    var errorDescription: String? {
        switch self {
        case .emptyClip: return "Leere Aufnahme empfangen."
        case .decoderInitFailed: return "Speex-Decoder konnte nicht starten."
        case .noFramesDecoded: return "Aufnahme konnte nicht dekodiert werden."
        }
    }
}

enum SpeexDecoder {

    static let sampleRate = 16_000
    private static let maxPacketBytes = 540 // device/SDK protection limit

    /// Raw ring clip -> 16-bit mono PCM samples.
    static func decodeClipToPCM(_ raw: Data) throws -> Data {
        guard !raw.isEmpty else { throw SpeexDecoderError.emptyClip }

        guard let mode = speex_lib_get_mode(Int32(SPEEX_MODEID_WB)),
              let state = speex_decoder_init(mode) else {
            throw SpeexDecoderError.decoderInitFailed
        }
        defer { speex_decoder_destroy(state) }

        var enhancement: spx_int32_t = 1
        _ = withUnsafeMutablePointer(to: &enhancement) {
            speex_decoder_ctl(state, Int32(SPEEX_SET_ENH), $0)
        }
        var frameSize: spx_int32_t = 0
        _ = withUnsafeMutablePointer(to: &frameSize) {
            speex_decoder_ctl(state, Int32(SPEEX_GET_FRAME_SIZE), $0)
        }
        guard frameSize > 0 else { throw SpeexDecoderError.decoderInitFailed }

        var bits = SpeexBits()
        speex_bits_init(&bits)
        defer { speex_bits_destroy(&bits) }

        var pcm = Data()
        var frame = [Int16](repeating: 0, count: Int(frameSize))
        var offset = 0

        while offset + 2 <= raw.count {
            let length = Int(raw.readLittleEndianU16(at: offset))
            offset += 2
            guard length > 0, length <= maxPacketBytes, offset + length <= raw.count else {
                break // trailing garbage / truncated frame — stop cleanly
            }
            let payload = raw.subdata(
                in: raw.index(raw.startIndex, offsetBy: offset)
                    ..< raw.index(raw.startIndex, offsetBy: offset + length)
            )
            offset += length

            payload.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
                let pointer = UnsafeMutableRawPointer(mutating: buffer.baseAddress!)
                    .assumingMemoryBound(to: CChar.self)
                speex_bits_read_from(&bits, pointer, spx_int32_t(length))
            }

            let result = frame.withUnsafeMutableBufferPointer { out in
                speex_decode_int(state, &bits, out.baseAddress)
            }
            if result == 0 {
                frame.withUnsafeBufferPointer { out in
                    pcm.append(UnsafeRawBufferPointer(out).bindMemory(to: UInt8.self))
                }
            }
        }

        guard !pcm.isEmpty else { throw SpeexDecoderError.noFramesDecoded }
        return pcm
    }

    /// PCM -> standard 44-byte-header WAV.
    static func wavData(fromPCM pcm: Data) -> Data {
        let channels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = UInt32(sampleRate * Int(channels) * Int(bitsPerSample) / 8)
        let blockAlign = UInt16(channels * bitsPerSample / 8)

        var wav = Data()
        wav.append(contentsOf: Array("RIFF".utf8))
        wav.appendLittleEndian(UInt32(36 + pcm.count))
        wav.append(contentsOf: Array("WAVE".utf8))
        wav.append(contentsOf: Array("fmt ".utf8))
        wav.appendLittleEndian(UInt32(16))
        wav.appendLittleEndian(UInt16(1)) // PCM
        wav.appendLittleEndian(channels)
        wav.appendLittleEndian(UInt32(sampleRate))
        wav.appendLittleEndian(byteRate)
        wav.appendLittleEndian(blockAlign)
        wav.appendLittleEndian(bitsPerSample)
        wav.append(contentsOf: Array("data".utf8))
        wav.appendLittleEndian(UInt32(pcm.count))
        wav.append(pcm)
        return wav
    }

    /// Convenience: raw ring clip -> temporary .wav file URL (for speech recognition).
    static func writeTemporaryWav(from raw: Data) throws -> URL {
        let pcm = try decodeClipToPCM(raw)
        let wav = wavData(fromPCM: pcm)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ring-clip-\(UUID().uuidString).wav")
        try wav.write(to: url)
        return url
    }

    /// Estimated clip duration in seconds (~1100 raw bytes per second).
    static func estimatedSeconds(rawByteCount: Int) -> Double {
        Double(rawByteCount) / 1100.0
    }
}

private extension Data {
    mutating func appendLittleEndian(_ value: UInt16) {
        append(UInt8(value & 0xFF)); append(UInt8(value >> 8))
    }
    mutating func appendLittleEndian(_ value: UInt32) {
        append(UInt8(value & 0xFF)); append(UInt8((value >> 8) & 0xFF))
        append(UInt8((value >> 16) & 0xFF)); append(UInt8((value >> 24) & 0xFF))
    }
}

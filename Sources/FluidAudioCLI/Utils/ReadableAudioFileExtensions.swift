#if os(macOS)
import AudioToolbox
import Foundation

enum ReadableAudioFileExtensions {
    static func discover() throws -> [String] {
        let property = kAudioFileGlobalInfo_ReadableTypes
        var byteCount: UInt32 = 0
        try check(AudioFileGetGlobalInfoSize(property, 0, nil, &byteCount))

        let typeStride = MemoryLayout<AudioFileTypeID>.stride
        guard byteCount > 0 else { return [] }
        var fileTypes = [AudioFileTypeID](repeating: 0, count: Int(byteCount) / typeStride)
        try check(AudioFileGetGlobalInfo(property, 0, nil, &byteCount, &fileTypes))

        var extensions: Set<String> = []
        for var fileType in fileTypes.prefix(Int(byteCount) / typeStride) {
            var result: Unmanaged<CFArray>?
            var resultSize = UInt32(MemoryLayout.size(ofValue: result))
            try check(
                AudioFileGetGlobalInfo(
                    kAudioFileGlobalInfo_ExtensionsForType, UInt32(typeStride), &fileType, &resultSize, &result))
            let fileExtensions = result?.takeRetainedValue() as? [String] ?? []
            extensions.formUnion(fileExtensions.map { $0.lowercased() })
        }
        return extensions.sorted()
    }

    private static func check(_ status: OSStatus) throws {
        guard status == noErr else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}
#endif

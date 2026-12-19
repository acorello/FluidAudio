#if os(macOS)
import XCTest

@testable import FluidAudioCLI

final class ReadableAudioFileExtensionsTests: XCTestCase {
    func testDiscoversSortedUniqueReadableExtensions() throws {
        let extensions = try ReadableAudioFileExtensions.discover()

        XCTAssertTrue(extensions.contains("mp3"))
        XCTAssertTrue(extensions.contains("wav"))
        XCTAssertEqual(extensions, Set(extensions).sorted())
    }
}
#endif

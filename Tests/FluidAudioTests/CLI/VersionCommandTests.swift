#if os(macOS)
import XCTest

@testable import FluidAudioCLI

final class VersionCommandTests: XCTestCase {
    func testTaggedBuildReportsSourceRepositoryAndRelease() {
        let output = VersionCommand.output(info: [
            "FluidAudioSourceRepository": "https://github.com/FluidInference/FluidAudio.git",
            "FluidAudioSourceCommit": "0123456789abcdef",
            "FluidAudioSourceTag": "v0.18.7",
            "FluidAudioSourceDirty": false,
        ])

        XCTAssertEqual(
            output,
            """
            FluidAudio CLI (acorello customization)
            Version: v0.18.7
            Source repository: https://github.com/FluidInference/FluidAudio.git
            Commit: 0123456789abcdef
            """)
    }

    func testUntaggedDirtyBuildReportsForkAndBaseCommit() {
        let output = VersionCommand.output(info: [
            "FluidAudioSourceRepository": "git@github.com:example/FluidAudio.git",
            "FluidAudioSourceCommit": "0123456789abcdef",
            "FluidAudioSourceDirty": true,
        ])

        XCTAssertEqual(
            output,
            """
            FluidAudio CLI (acorello customization)
            Version: untagged
            Source repository: git@github.com:example/FluidAudio.git
            Commit: 0123456789abcdef (dirty)
            """)
    }

    func testMissingMetadataDoesNotClaimUpstreamAsBuildOrigin() {
        XCTAssertEqual(
            VersionCommand.output(info: [:]),
            """
            FluidAudio CLI (acorello customization)
            Version: unknown (build metadata not recorded)
            Upstream repository: https://github.com/FluidInference/FluidAudio
            """)
    }
}
#endif

#if os(macOS)
import XCTest

@testable import FluidAudio
@testable import FluidAudioCLI

final class Nemotron35TranscribeCommandTests: XCTestCase {
    func testFormatsTimestampedTurnsWithSpeakerNumbersInFirstAppearanceOrder() {
        let turns = [
            turn("Hello there.", at: 1.24, speaker: 5),
            turn("Good morning.", at: 62.72, speaker: 0),
            turn("Welcome back.", at: 65, speaker: 5),
        ]

        XCTAssertEqual(
            Nemotron35TranscribeCommand.formattedTranscript(turns),
            "[00:01] Speaker 1: Hello there.\n[01:02] Speaker 2: Good morning.\n[01:05] Speaker 1: Welcome back.\n"
        )
    }

    func testOmitsSpeakerLabelForUnattributedTurn() {
        XCTAssertEqual(
            Nemotron35TranscribeCommand.formattedTranscript([turn("Hello.", at: 0, speaker: nil)]),
            "[00:00] Hello.\n"
        )
    }

    func testEmptyTranscriptHasNoBlankLine() {
        XCTAssertEqual(Nemotron35TranscribeCommand.formattedTranscript([]), "")
    }

    private func turn(_ text: String, at start: Double, speaker: Int?) -> NemotronTranscribeLiteResult.Turn {
        .init(speaker: speaker, start: start, words: [.init(text: text, start: start, speaker: speaker)])
    }
}
#endif

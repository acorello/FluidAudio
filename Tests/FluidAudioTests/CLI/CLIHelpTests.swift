#if os(macOS)
import Foundation
import XCTest

final class CLIHelpTests: XCTestCase {
    func testOverviewGroupsCommandsAndOmitsBenchmarks() throws {
        let result = try runCLI(["help"])

        XCTAssertEqual(result.status, 0)
        XCTAssertTrue(result.output.contains("Transcription (transcribe):"))
        XCTAssertTrue(result.output.contains("Speech synthesis (tts):"))
        XCTAssertTrue(result.commands.contains("nemotron35-transcribe"))
        XCTAssertTrue(result.commands.contains("tts"))
        XCTAssertFalse(result.commands.contains("asr-benchmark"))
        XCTAssertFalse(result.output.contains("Benchmarks and evaluation"))
    }

    func testAllIncludesBenchmarksAndRegularCommands() throws {
        let result = try runCLI(["help", "--task=all"])

        XCTAssertEqual(result.status, 0)
        XCTAssertTrue(result.commands.contains("transcribe"))
        XCTAssertTrue(result.commands.contains("asr-benchmark"))
        XCTAssertTrue(result.commands.contains("nemotron-multilingual-multi-stream-bench"))
    }

    func testTaskFilterShowsOnlyCommandsInThatTask() throws {
        let synthesis = try runCLI(["help", "--task=tts"])
        let transcription = try runCLI(["help", "--task", "transcribe"])
        let evaluation = try runCLI(["help", "--task=benchmark"])

        XCTAssertEqual(synthesis.status, 0)
        XCTAssertEqual(synthesis.commands, ["tts", "luxtts-g2p-dump"])
        XCTAssertEqual(transcription.status, 0)
        XCTAssertTrue(transcription.commands.contains("nemotron35-transcribe"))
        XCTAssertFalse(transcription.commands.contains("tts"))
        XCTAssertEqual(evaluation.status, 0)
        XCTAssertTrue(evaluation.commands.contains("tts-benchmark"))
        XCTAssertFalse(evaluation.commands.contains("transcribe"))
    }

    func testHelpMarksCommandsWithoutVisibleStandaloneUsage() throws {
        let all = try runCLI(["help", "--task=all"])
        let datasets = try runCLI(["help", "--task=datasets"])

        XCTAssertEqual(all.status, 0)
        XCTAssertEqual(datasets.status, 0)
        let markedCommands = all.output.split(separator: "\n")
            .filter { $0.hasPrefix("  ") && $0.hasSuffix("[no --help]") }
            .compactMap { $0.split(separator: " ").first }
        XCTAssertTrue(markedCommands.contains("download"))
        XCTAssertTrue(markedCommands.contains("cohere-transcribe"))
        XCTAssertTrue(markedCommands.contains("unified-benchmark"))
        XCTAssertFalse(markedCommands.contains("transcribe"))
        XCTAssertFalse(markedCommands.contains("tts"))
        XCTAssertTrue(datasets.output.contains("Download evaluation datasets [no --help]"))
        XCTAssertTrue(datasets.output.contains("<command> --help' unless marked [no --help]"))
    }

    func testInvalidHelpArgumentsFail() throws {
        for arguments in [["--task=unknown"], ["--task"], ["--task=tts", "extra"]] {
            let result = try runCLI(["help"] + arguments)
            XCTAssertEqual(result.status, 1, "\(arguments)")
            XCTAssertTrue(result.output.isEmpty, "\(arguments)")
        }
    }

    func testTopLevelHelpFlagIsRemovedButSubcommandHelpStillWorks() throws {
        let topLevel = try runCLI(["--help"])
        let subcommand = try runCLI(["transcribe", "--help"], captureStandardError: true)

        XCTAssertEqual(topLevel.status, 1)
        XCTAssertTrue(topLevel.output.isEmpty)
        XCTAssertEqual(subcommand.status, 0)
        XCTAssertTrue(subcommand.output.contains("--list-formats"))
    }

    private struct Result {
        let status: Int32
        let output: String

        var commands: [String] {
            output.split(separator: "\n").filter { $0.hasPrefix("  ") }
                .compactMap { $0.split(separator: " ").first.map(String.init) }
        }
    }

    private func runCLI(_ arguments: [String], captureStandardError: Bool = false) throws -> Result {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = Bundle(for: Self.self).bundleURL.deletingLastPathComponent()
            .appendingPathComponent("fluidaudiocli")
        process.arguments = arguments
        process.standardOutput = captureStandardError ? FileHandle.nullDevice : pipe
        process.standardError = captureStandardError ? pipe : FileHandle.nullDevice
        try process.run()
        let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        process.waitUntilExit()
        return Result(status: process.terminationStatus, output: output)
    }
}
#endif

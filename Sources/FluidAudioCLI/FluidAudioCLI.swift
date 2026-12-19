#if os(macOS)
import AVFoundation
import FluidAudio
import Foundation
#if canImport(MachTaskSelfWrapper)
import MachTaskSelfWrapper
#endif

// Using @main instead of main.swift for Swift 6 compatibility.
// This provides an explicit async context and clear isolation semantics.
@main
struct FluidAudioCLI {
    static let cliLogger = AppLogger(category: "Main")

    static func main() async {
        let arguments = CommandLine.arguments
        let executable = URL(fileURLWithPath: arguments[0]).lastPathComponent

        guard arguments.count > 1 else {
            print(CLIHelp.render(scope: .overview, executable: executable))
            exitWithPeakMemory(1)
        }

        let command = arguments[1]
        let options = Array(arguments.dropFirst(2))
        switch command {
        case "--version", "version":
            print(VersionCommand.output(info: Bundle.main.infoDictionary ?? [:]))
        case "help", "-h":
            CLIHelp.run(arguments: options, executable: executable)
        default:
            guard let entry = CLICommandCatalogue.commands.first(where: { $0.name == command }) else {
                fputs("Unknown command: \(command)\nRun '\(executable) help' to list commands.\n", stderr)
                exit(1)
            }

            await SystemInfo.logOnce(using: cliLogger)
            defer { logPeakMemoryUsage() }
            await entry.run(options)
        }
    }

    static func fetchPeakMemoryUsageBytes() -> UInt64? {
        var info = task_vm_info_data_t()
        var count =
            mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size)
            / mach_msg_type_number_t(MemoryLayout<natural_t>.size)

        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(
                    get_current_task_port(),
                    task_flavor_t(TASK_VM_INFO),
                    $0,
                    &count)
            }
        }

        guard result == KERN_SUCCESS else {
            return nil
        }

        return info.resident_size_peak
    }

    static func logPeakMemoryUsage() {
        guard let peakBytes = fetchPeakMemoryUsageBytes() else {
            cliLogger.error("Unable to determine peak memory usage")
            return
        }

        let peakGigabytes = Double(peakBytes) / 1024.0 / 1024.0 / 1024.0
        let formatted = String(format: "%.3f", peakGigabytes)
        cliLogger.info(
            "Peak memory usage (process-wide): \(formatted) GB"
        )
    }

    static func exitWithPeakMemory(_ code: Int32) -> Never {
        logPeakMemoryUsage()
        exit(code)
    }
}
#else
#error("FluidAudioCLI is only supported on macOS")
#endif

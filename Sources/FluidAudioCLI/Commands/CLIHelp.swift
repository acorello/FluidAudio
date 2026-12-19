#if os(macOS)
import Foundation

enum CLIHelp {
    enum Scope {
        case overview
        case all
        case task(CLICommandCatalogue.Task)

        init?(arguments: [String]) {
            guard let first = arguments.first else {
                self = .overview
                return
            }

            let selection: String
            if arguments.count == 1, first.hasPrefix("--task=") {
                selection = String(first.dropFirst("--task=".count))
            } else if arguments.count == 2, first == "--task" {
                selection = arguments[1]
            } else {
                return nil
            }

            if selection == "all" {
                self = .all
            } else if let task = CLICommandCatalogue.Task(rawValue: selection) {
                self = .task(task)
            } else {
                return nil
            }
        }

        var tasks: [CLICommandCatalogue.Task] {
            switch self {
            case .overview: CLICommandCatalogue.Task.allCases.filter { $0 != .benchmark }
            case .all: CLICommandCatalogue.Task.allCases
            case .task(let task): [task]
            }
        }
    }

    static func run(arguments: [String], executable: String) {
        guard let scope = Scope(arguments: arguments) else {
            let tasks = (CLICommandCatalogue.Task.allCases.map(\.rawValue) + ["all"]).joined(separator: ", ")
            fputs("Usage: \(executable) help [--task=<task>]\nTasks: \(tasks)\n", stderr)
            exit(1)
        }
        print(render(scope: scope, executable: executable))
    }

    static func render(scope: Scope, executable: String) -> String {
        var sections = [
            """
            FluidAudio CLI
            Usage: \(executable) <command> [options]
            """
        ]
        for task in scope.tasks {
            let commands = CLICommandCatalogue.commands.filter { $0.task == task }
            let width = commands.map { $0.name.count }.max() ?? 0
            let rows = commands.map { command in
                let name = command.name.padding(toLength: width, withPad: " ", startingAt: 0)
                let helpMarker = command.supportsStandaloneHelp ? "" : " [no --help]"
                return "  \(name)  \(command.summary)\(helpMarker)"
            }
            sections.append((["\(task.heading) (\(task.rawValue)):"] + rows).joined(separator: "\n"))
        }
        switch scope {
        case .task:
            break
        case .overview, .all:
            sections.append(
                """
                General:
                  version           Show version and source repository
                  help              List commands by task
                  help --task=all   List all commands, including benchmarks
                  help --task=tts   List commands for one task (here, speech synthesis)
                """
            )
        }
        sections.append("For task command options, run '\(executable) <command> --help' unless marked [no --help].")
        return sections.joined(separator: "\n\n")
    }
}
#endif

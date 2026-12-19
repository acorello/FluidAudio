#if os(macOS)
enum VersionCommand {
    static func output(info: [String: Any]) -> String {
        let title = "FluidAudio CLI (acorello customization)"
        guard let repository = info["FluidAudioSourceRepository"] as? String, !repository.isEmpty,
            let commit = info["FluidAudioSourceCommit"] as? String, !commit.isEmpty,
            let dirty = info["FluidAudioSourceDirty"] as? Bool
        else {
            return """
                \(title)
                Version: unknown (build metadata not recorded)
                Upstream repository: https://github.com/FluidInference/FluidAudio
                """
        }

        let version = info["FluidAudioSourceTag"] as? String ?? "untagged"
        return """
            \(title)
            Version: \(version)
            Source repository: \(repository)
            Commit: \(commit)\(dirty ? " (dirty)" : "")
            """
    }
}
#endif

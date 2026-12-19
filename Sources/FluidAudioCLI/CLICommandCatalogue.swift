#if os(macOS)
enum CLICommandCatalogue {
    enum Task: String, CaseIterable, Sendable {
        case transcribe
        case tts
        case diarize
        case vad
        case enhance
        case datasets
        case benchmark

        var heading: String {
            switch self {
            case .transcribe: "Transcription"
            case .tts: "Speech synthesis"
            case .diarize: "Speaker diarisation"
            case .vad: "Voice activity detection"
            case .enhance: "Audio enhancement"
            case .datasets: "Datasets"
            case .benchmark: "Benchmarks and evaluation"
            }
        }
    }

    struct Command: Sendable {
        let task: Task
        let name: String
        let summary: String
        /// Whether a standalone `--help` prints usage to the terminal in release builds.
        let supportsStandaloneHelp: Bool
        let run: @Sendable ([String]) async -> Void

        init(
            task: Task, name: String, summary: String, supportsStandaloneHelp: Bool = true,
            run: @escaping @Sendable ([String]) async -> Void
        ) {
            self.task = task
            self.name = name
            self.summary = summary
            self.supportsStandaloneHelp = supportsStandaloneHelp
            self.run = run
        }
    }

    static let commands: [Command] = {
        let common: [Command] = [
            Command(task: .transcribe, name: "transcribe", summary: "Transcribe audio in batch or streaming mode") {
                arguments in
                await TranscribeCommand.run(arguments: arguments)
            },
            Command(
                task: .transcribe, name: "multi-stream", summary: "Transcribe multiple files in parallel",
                supportsStandaloneHelp: false
            ) {
                arguments in
                await MultiStreamCommand.run(arguments: arguments)
            },
            Command(
                task: .transcribe, name: "nemotron35-transcribe",
                summary: "Transcribe meetings with word timings and speaker labels"
            ) { arguments in
                await Nemotron35TranscribeCommand.run(arguments: arguments)
            },
            Command(task: .transcribe, name: "nemotron-transcribe", summary: "Transcribe with streaming Nemotron") {
                arguments in
                await NemotronTranscribe.run(arguments: arguments)
            },
            Command(
                task: .transcribe, name: "nemotron-multilingual-transcribe",
                summary: "Transcribe with multilingual Nemotron"
            ) { arguments in
                await NemotronMultilingualTranscribe.run(arguments: arguments)
            },
            Command(
                task: .transcribe, name: "parakeet-eou", summary: "Transcribe with Parakeet end-of-utterance detection",
                supportsStandaloneHelp: false
            ) { arguments in
                await ParakeetEouCommand.main(arguments)
            },
            Command(
                task: .transcribe, name: "cohere-transcribe", summary: "Transcribe with Cohere",
                supportsStandaloneHelp: false
            ) { arguments in
                await CohereTranscribeCommand.run(arguments: arguments)
            },
            Command(task: .transcribe, name: "canary-transcribe", summary: "Transcribe with Canary") { arguments in
                await CanaryTranscribeCommand.run(arguments: arguments)
            },
            Command(task: .transcribe, name: "sensevoice-transcribe", summary: "Transcribe with SenseVoice") {
                arguments in
                await SenseVoiceTranscribeCommand.run(arguments: arguments)
            },
            Command(task: .transcribe, name: "paraformer-transcribe", summary: "Transcribe with Paraformer") {
                arguments in
                await ParaformerTranscribeCommand.run(arguments: arguments)
            },
            Command(task: .tts, name: "tts", summary: "Synthesise speech from text") { arguments in
                await TTS.run(arguments: arguments)
            },
            Command(task: .tts, name: "luxtts-g2p-dump", summary: "Inspect LuxTTS pronunciation tokens") { arguments in
                await LuxTtsG2pDumpCommand.run(arguments: arguments)
            },
            Command(task: .diarize, name: "process", summary: "Identify who spoke when in an audio file") { arguments in
                await ProcessCommand.run(arguments: arguments)
            },
            Command(task: .diarize, name: "sortformer", summary: "Detect speaker turns with streaming Sortformer") {
                arguments in
                await SortformerCommand.run(arguments: arguments)
            },
            Command(task: .diarize, name: "nemotron3-diarize", summary: "Detect speaker turns with Nemotron 3") {
                arguments in
                await Nemotron3DiarizeCommand.runDiarize(arguments: arguments)
            },
            Command(task: .diarize, name: "nemotron3-batch", summary: "Diarise multiple files with Nemotron 3") {
                arguments in
                await Nemotron3DiarizeCommand.runBatch(arguments: arguments)
            },
            Command(
                task: .diarize, name: "lseend", summary: "Detect speaker turns with LS-EEND",
                supportsStandaloneHelp: false
            ) { arguments in
                await LSEENDCommand.run(arguments: arguments)
            },
            Command(task: .diarize, name: "campplus-embed", summary: "Extract or compare speaker embeddings") {
                arguments in
                await CampPlusEmbedCommand.run(arguments: arguments)
            },
            Command(task: .vad, name: "vad-analyze", summary: "Inspect voice activity and streaming events") {
                arguments in
                await VadAnalyzeCommand.run(arguments: arguments)
            },
            Command(task: .vad, name: "fsmn-vad-segment", summary: "Detect speech segments with FSMN-VAD") {
                arguments in
                await FsmnVadSegmentCommand.run(arguments: arguments)
            },
            Command(task: .enhance, name: "enhance", summary: "Reduce noise and echo in an audio recording") {
                arguments in
                await EnhanceCommand.run(arguments: arguments)
            },
            Command(
                task: .datasets, name: "download", summary: "Download evaluation datasets",
                supportsStandaloneHelp: false
            ) { arguments in
                await DownloadCommand.run(arguments: arguments)
            },
            Command(
                task: .datasets, name: "minimax-corpus", summary: "Fetch the MiniMax multilingual TTS corpus",
                supportsStandaloneHelp: false
            ) {
                arguments in
                await MinimaxCorpusCommand.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "asr-benchmark", summary: "Benchmark ASR on LibriSpeech") { arguments in
                await ASRBenchmark.runASRBenchmark(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "unified-benchmark", summary: "Benchmark unified ASR",
                supportsStandaloneHelp: false
            ) { arguments in
                await UnifiedBenchmark.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "fleurs-benchmark", summary: "Benchmark multilingual ASR on FLEURS",
                supportsStandaloneHelp: false
            ) {
                arguments in
                await FLEURSBenchmark.runCLI(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "ctc-earnings-benchmark",
                summary: "Benchmark CTC keyword spotting on Earnings22"
            ) { arguments in
                await CtcEarningsBenchmark.runCLI(arguments: arguments)
            },
            Command(task: .benchmark, name: "emission-delay-benchmark", summary: "Compare TDT and CTC emission delay") {
                arguments in
                await EmissionDelayBenchmark.runCLI(arguments: arguments)
            },
            Command(task: .benchmark, name: "nemotron-benchmark", summary: "Benchmark streaming Nemotron") {
                arguments in
                await NemotronBenchmark.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "nemotron-multilingual-benchmark", summary: "Benchmark multilingual Nemotron",
                supportsStandaloneHelp: false
            ) { arguments in
                await NemotronMultilingualFleursBenchmark.runCLI(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "nemotron-multilingual-multi-stream-bench",
                summary: "Benchmark parallel multilingual Nemotron streams"
            ) { arguments in
                await NemotronMultilingualMultiStreamBench.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "nemotron-vocab-benchmark",
                summary: "Benchmark Nemotron vocabulary boosting on Earnings22"
            ) { arguments in
                await NemotronVocabBenchmark.runCLI(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "cohere-benchmark", summary: "Benchmark Cohere on FLEURS",
                supportsStandaloneHelp: false
            ) { arguments in
                await CohereBenchmark.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "canary-earnings-benchmark",
                summary: "Benchmark Canary vocabulary biasing on Earnings22"
            ) { arguments in
                await CanaryEarningsBenchmark.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "sensevoice-benchmark", summary: "Benchmark SenseVoice") { arguments in
                await SenseVoiceBenchmark.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "ja-benchmark", summary: "Benchmark Japanese ASR on JSUT or Common Voice",
                supportsStandaloneHelp: false
            ) {
                arguments in
                await JapaneseAsrBenchmark.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "tts-benchmark", summary: "Benchmark speech synthesis speed and quality",
                supportsStandaloneHelp: false
            ) {
                arguments in
                await TtsBenchmarkCommand.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "tts-asr-verify", summary: "Evaluate synthesised speech with ASR") {
                arguments in
                await TTSAsrVerifyCommand.run(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "g2p-benchmark",
                summary: "Benchmark multilingual grapheme-to-phoneme conversion"
            ) { arguments in
                await G2PBenchmark.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "diarization-benchmark", summary: "Benchmark speaker diarisation") {
                arguments in
                await StreamDiarizationBenchmark.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "sortformer-benchmark", summary: "Benchmark Sortformer on AMI") {
                arguments in
                await SortformerBenchmark.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "nemotron3-benchmark", summary: "Benchmark Nemotron 3 speaker diarisation")
            { arguments in
                await Nemotron3DiarizeCommand.runBenchmark(arguments: arguments)
            },
            Command(task: .benchmark, name: "lseend-benchmark", summary: "Benchmark LS-EEND on AMI") { arguments in
                await LSEENDBenchmark.run(arguments: arguments)
            },
            Command(task: .benchmark, name: "vad-benchmark", summary: "Benchmark voice activity detection") {
                arguments in
                await VadBenchmark.runVadBenchmark(arguments: arguments)
            },
            Command(
                task: .benchmark, name: "enhance-benchmark",
                summary: "Benchmark echo and noise reduction on AEC-Challenge"
            ) { arguments in
                await EnhanceBenchmarkCommand.run(arguments: arguments)
            },
        ]
        #if arch(arm64)
        let supportsLFM3Help = if #available(macOS 15, *) { true } else { false }
        return common + [
            Command(
                task: .transcribe, name: "lfm3-audio",
                summary: "Transcribe, converse live, or synthesise speech with LFM3-Audio",
                supportsStandaloneHelp: supportsLFM3Help
            ) { arguments in
                await LFM3AudioCommand.run(arguments: arguments)
            }
        ]
        #else
        return common
        #endif
    }()
}
#endif

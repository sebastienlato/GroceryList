import AVFoundation
import Combine
import Foundation
import Speech

@MainActor
final class SpeechRecognizerService: ObservableObject {
    enum State: Equatable {
        case idle
        case requestingPermission
        case listening
        case processing
        case unavailable(String)
        case failed(String)

        var statusText: String {
            switch self {
            case .idle:
                return "Ready to speak"
            case .requestingPermission:
                return "Checking access"
            case .listening:
                return "Listening"
            case .processing:
                return "Transcribing"
            case .unavailable:
                return "Voice unavailable"
            case .failed:
                return "Voice needs attention"
            }
        }

        var message: String? {
            switch self {
            case .idle, .listening, .processing:
                return nil
            case .requestingPermission:
                return "You'll be asked for microphone and speech access the first time you use voice input."
            case .unavailable(let message), .failed(let message):
                return message
            }
        }
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var recognizedText = ""
    @Published private(set) var recognizedVoiceChunks: [String] = []

    private let audioEngine = AVAudioEngine()
    private let speechRecognizer = SFSpeechRecognizer(locale: .current)
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let liveChunkPauseThreshold: TimeInterval = 1.0
    private let protectedTwoWordItems: Set<String> = [
        "ice cream",
        "olive oil",
        "paper towels",
        "peanut butter"
    ]
    private var committedChunkWords: [[String]] = []
    private var lastTranscriptWords: [String] = []
    private var lastTranscriptUpdateAt: Date?

    var isListening: Bool {
        if case .listening = state {
            return true
        }

        return false
    }

    func toggleListening() async {
        if isListening {
            stopListening()
            HapticFeedback.selectionChanged()
        } else {
            HapticFeedback.lightImpact()
            await startListening()
        }
    }

    func startListening() async {
        guard let speechRecognizer else {
            state = .unavailable("Voice input isn't available for your current language.")
            return
        }

        guard speechRecognizer.isAvailable else {
            state = .unavailable("Voice input is temporarily unavailable. Try again in a moment.")
            return
        }

        state = .requestingPermission

        let permissions = await requestPermissions()
        guard permissions.speechAuthorized else {
            state = .failed("Speech recognition is off. You can still type items.")
            return
        }

        guard permissions.microphoneAuthorized else {
            state = .failed("Microphone access is off. You can still type items.")
            return
        }

        do {
            resetRecognitionSession(clearText: true)

            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
                self?.recognitionRequest?.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()

            recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }

                    if let result {
                        self.recognizedText = result.bestTranscription.formattedString
                        self.processLiveChunking(for: self.recognizedText, at: Date())

                        if result.isFinal {
                            self.finishRecognition()
                            return
                        }
                    }

                    if error != nil {
                        self.finishRecognition(
                            failureMessage: self.recognizedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? "Couldn't understand that. Try again or type the item instead."
                                : nil
                        )
                    }
                }
            }

            state = .listening
        } catch {
            finishRecognition(failureMessage: "Voice input couldn't start right now. You can still type the item.")
        }
    }

    func stopListening() {
        guard isListening else { return }

        audioEngine.stop()
        recognitionRequest?.endAudio()
        state = .processing
    }

    func resetStatusIfNeeded() {
        if case .failed = state {
            state = .idle
        }

        if case .unavailable = state {
            state = .idle
        }
    }

    func cancel() {
        recognitionTask?.cancel()
        finishRecognition()
    }

    private func finishRecognition(failureMessage: String? = nil) {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()

        recognitionRequest = nil
        recognitionTask = nil

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        let trimmedText = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let failureMessage {
            state = .failed(failureMessage)
        } else if trimmedText.isEmpty {
            state = .failed("No speech was detected. Try again or type the item.")
        } else {
            state = .idle
        }
    }

    private func resetRecognitionSession(clearText: Bool) {
        if clearText {
            recognizedText = ""
            recognizedVoiceChunks = []
        }

        recognitionTask?.cancel()
        recognitionTask = nil

        recognitionRequest = nil
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        committedChunkWords = []
        lastTranscriptWords = []
        lastTranscriptUpdateAt = nil
    }

    private func requestPermissions() async -> (speechAuthorized: Bool, microphoneAuthorized: Bool) {
        async let speechAuthorized = requestSpeechRecognitionPermission()
        async let microphoneAuthorized = requestMicrophonePermission()

        return await (speechAuthorized, microphoneAuthorized)
    }

    private func requestSpeechRecognitionPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            if #available(iOS 17, *) {
                AVAudioApplication.requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            } else {
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
        }
    }

    private func processLiveChunking(for transcript: String, at timestamp: Date) {
        let currentWords = tokenize(transcript)
        guard !currentWords.isEmpty else {
            recognizedVoiceChunks = []
            return
        }

        let updateGap = lastTranscriptUpdateAt.map { timestamp.timeIntervalSince($0) } ?? 0

        if !lastTranscriptWords.isEmpty, currentWords != lastTranscriptWords {
            let previousRemainder = remainingWords(in: lastTranscriptWords)
            let currentRemainder = remainingWords(in: currentWords)

            if shouldCommitBoundary(
                previousRemainder: previousRemainder,
                currentRemainder: currentRemainder,
                updateGap: updateGap
            ) {
                appendCommittedChunk(previousRemainder)
            }
        }

        lastTranscriptWords = currentWords
        lastTranscriptUpdateAt = timestamp
        publishRecognizedChunks(from: currentWords)
    }

    private func shouldCommitBoundary(
        previousRemainder: [String],
        currentRemainder: [String],
        updateGap: TimeInterval
    ) -> Bool {
        guard updateGap >= liveChunkPauseThreshold else { return false }
        guard !previousRemainder.isEmpty, !currentRemainder.isEmpty else { return false }
        guard currentRemainder.starts(with: previousRemainder) else { return false }

        let appendedWords = Array(currentRemainder.dropFirst(previousRemainder.count))
        guard let firstAppendedWord = appendedWords.first else { return false }

        let boundaryPair = "\(previousRemainder.last?.lowercased() ?? "") \(firstAppendedWord.lowercased())"
        if protectedTwoWordItems.contains(boundaryPair) {
            return false
        }

        return true
    }

    private func appendCommittedChunk(_ words: [String]) {
        let sanitizedWords = words.map { sanitizeWord($0) }.filter { !$0.isEmpty }
        guard !sanitizedWords.isEmpty else { return }

        committedChunkWords.append(sanitizedWords)
    }

    private func publishRecognizedChunks(from transcriptWords: [String]) {
        let remaining = remainingWords(in: transcriptWords)
        var chunks = committedChunkWords.map(joinWords)

        if !remaining.isEmpty {
            chunks.append(joinWords(remaining))
        }

        recognizedVoiceChunks = chunks.filter { !$0.isEmpty }
    }

    private func remainingWords(in transcriptWords: [String]) -> [String] {
        let committedWordCount = committedChunkWords.reduce(into: 0) { count, chunk in
            count += chunk.count
        }

        guard committedWordCount < transcriptWords.count else { return [] }
        return Array(transcriptWords.dropFirst(committedWordCount))
    }

    private func tokenize(_ transcript: String) -> [String] {
        transcript
            .split(whereSeparator: \.isWhitespace)
            .map { sanitizeWord(String($0)) }
            .filter { !$0.isEmpty }
    }

    private func sanitizeWord(_ word: String) -> String {
        word.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }

    private func joinWords(_ words: [String]) -> String {
        words.joined(separator: " ")
    }
}

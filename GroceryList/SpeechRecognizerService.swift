import AVFoundation
import Combine
import Foundation
import Speech
import os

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
            case .idle: "Ready to speak"
            case .requestingPermission: "Checking access"
            case .listening: "Listening"
            case .processing: "Transcribing"
            case .unavailable: "Voice unavailable"
            case .failed: "Voice input stopped"
            }
        }

        var message: String? {
            switch self {
            case .idle, .listening, .processing: nil
            case .requestingPermission: "Allow speech recognition and microphone access to dictate your list."
            case .unavailable(let message), .failed(let message): message
            }
        }
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var recognizedText = ""
    @Published private(set) var recognizedVoiceChunks: [String] = []
    @Published private(set) var canOpenSettings = false

    private lazy var recognizer = SFSpeechRecognizer(locale: .current)
    private var sessionID: UUID?
    private var audioEngine: AVAudioEngine?
    private var audioInput: SpeechAudioInput?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var interruptionObserver: AnyCancellable?
    private var timeout: Task<Void, Never>?
    private var phrases = SpeechPhrases()

    var isListening: Bool { state == .listening }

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
        guard sessionID == nil, !Task.isCancelled else { return }
        canOpenSettings = false
        recognizedText = ""
        recognizedVoiceChunks = []
        phrases = SpeechPhrases()

        guard let recognizer else {
            state = .unavailable("Voice input isn’t available for your language. You can still type items.")
            return
        }

        let id = UUID()
        sessionID = id
        state = .requestingPermission
        let authorization = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { @Sendable status in
                continuation.resume(returning: status)
            }
        }
        guard isCurrent(id) else { return }
        guard authorization == .authorized else {
            canOpenSettings = authorization == .denied
            finish(.unavailable(canOpenSettings
                ? "Turn on Speech Recognition in Settings or type your items."
                : "Speech recognition is restricted on this device. You can still type items."))
            return
        }

        guard recognizer.isAvailable else {
            finish(.unavailable("Speech recognition is unavailable. Try again later or type your items."))
            return
        }
        let hasMicrophoneAccess = await AVAudioApplication.requestRecordPermission()
        guard isCurrent(id) else { return }
        guard hasMicrophoneAccess else {
            canOpenSettings = true
            finish(.unavailable("Turn on Microphone in Settings or type your items."))
            return
        }

        let active = await SpeechAudioSession.shared.activate(for: id)
        guard isCurrent(id) else { return }
        guard active else {
            finish(.failed("Couldn’t start the microphone. Try again or type your items."))
            return
        }

        do {
            try record(with: recognizer, id: id)
        } catch {
            finish(.failed("Couldn’t start the microphone. Try again or type your items."))
        }
    }

    // Permissions and audio activation can outlive the editor or the recording.
    private func isCurrent(_ id: UUID) -> Bool {
        guard sessionID == id else { return false }
        if Task.isCancelled {
            cancel()
            return false
        }
        return true
    }

    private func record(with recognizer: SFSpeechRecognizer, id: UUID) throws {
        let engine = AVAudioEngine()
        audioEngine = engine
        let node = engine.inputNode
        let format = node.outputFormat(forBus: 0)
        guard AVAudioSession.sharedInstance().isInputAvailable, format.sampleRate > 0, format.channelCount > 0 else {
            finish(.unavailable("No microphone is available. Try again or type your items."))
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        request.shouldReportPartialResults = true
        request.taskHint = .dictation
        request.addsPunctuation = true
        recognitionTask = recognizer.recognitionTask(with: request) { @Sendable [weak self] result, error in
            let text = result?.bestTranscription.formattedString ?? ""
            let pauses = result.flatMap { SpeechPhrases.pauses(in: $0.bestTranscription) }
            let finished = result?.isFinal == true || error != nil
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == id else { return }
                if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.recognizedVoiceChunks = self.phrases.update(text, pauses: pauses)
                    self.recognizedText = text
                }
                if finished {
                    self.finishTranscription()
                }
            }
        }

        let input = SpeechAudioInput(request)
        if #available(iOS 27, *) {
            try node.installAudioTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                input.append(AVAudioPCMBuffer(copying: buffer))
            }
        } else {
            node.installTap(onBus: 0, bufferSize: 1024, format: format) { @Sendable buffer, _ in
                input.append(buffer)
            }
        }
        audioInput = input
        engine.prepare()
        try engine.start()
        state = .listening
        observeInterruptions(engine: engine, id: id)
        scheduleTimeout(after: .seconds(55))
    }

    private func observeInterruptions(engine: AVAudioEngine, id: UUID) {
        let interruption: Notification.Name
        if #available(iOS 27, *) {
            interruption = AVAudioSession.didBecomeInactiveNotification
        } else {
            interruption = AVAudioSession.interruptionNotification
        }
        let center = NotificationCenter.default
        interruptionObserver = center.publisher(for: interruption)
            .merge(with: center.publisher(for: .AVAudioEngineConfigurationChange, object: engine))
            .sink { @Sendable [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self, self.sessionID == id, self.isListening else { return }
                    self.finish(.failed("Recording was interrupted. Review your items or try again."))
                }
            }
    }

    func stopListening() {
        guard isListening else { return }
        state = .processing
        stopRecording()
        scheduleTimeout(after: .seconds(4))
    }

    private func scheduleTimeout(after duration: Duration) {
        timeout?.cancel()
        timeout = Task { [weak self] in
            do {
                try await Task.sleep(for: duration)
            } catch {
                return
            }
            guard let self, !Task.isCancelled else { return }
            if isListening {
                stopListening()
            } else {
                finishTranscription()
            }
        }
    }

    private func stopRecording() {
        interruptionObserver = nil
        audioEngine?.stop()
        if let audioInput {
            audioEngine?.inputNode.removeTap(onBus: 0)
            audioInput.end()
        }
        audioInput = nil
        audioEngine = nil
        if let sessionID { SpeechAudioSession.shared.deactivate(for: sessionID) }
    }

    private func finishTranscription() {
        finish(recognizedText.isEmpty
            ? .failed("Didn’t catch that. Try speaking again or type your items.")
            : .idle)
    }

    private func finish(_ nextState: State) {
        timeout?.cancel()
        timeout = nil
        stopRecording()
        sessionID = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        state = nextState
    }

    func cancel() {
        canOpenSettings = false
        finish(.idle)
    }

    func resetStatusIfNeeded() {
        if sessionID == nil {
            canOpenSettings = false
            state = .idle
        }
    }
}

// The tap runs off the main actor and may still be delivering a buffer when recording ends.
private nonisolated struct SpeechAudioInput: Sendable {
    private let request: OSAllocatedUnfairLock<SFSpeechAudioBufferRecognitionRequest?>

    init(_ request: SFSpeechAudioBufferRecognitionRequest) {
        self.request = OSAllocatedUnfairLock(uncheckedState: request)
    }

    func append(_ buffer: AVAudioPCMBuffer) {
        request.withLockUnchecked { $0?.append(buffer) }
    }

    func end() {
        request.withLock {
            $0?.endAudio()
            $0 = nil
        }
    }
}

nonisolated struct SpeechPhrases {
    private var previousWords: [String] = []
    private var lastChange: ContinuousClock.Instant?
    private var boundaries: Set<Int> = []

    // Segment timings may arrive only with the final transcription.
    static func pauses(in transcription: SFTranscription) -> Set<Int>? {
        let segments = transcription.segments
        guard let last = segments.last, last.timestamp > 0,
              segments.dropLast().contains(where: { $0.duration > 0 }) else { return nil }
        let text = transcription.formattedString
        return Set(zip(segments, segments.dropFirst()).compactMap { prior, next in
            guard prior.duration > 0, next.timestamp - prior.timestamp - prior.duration >= 0.8,
                  let range = Range(next.substringRange, in: text) else { return nil }
            return text[..<range.lowerBound].split(whereSeparator: \.isWhitespace).count
        })
    }

    mutating func update(_ text: String, pauses: Set<Int>?, at now: ContinuousClock.Instant = .now) -> [String] {
        let words = text.split(whereSeparator: \.isWhitespace)
        let keys = words.map { $0.trimmingCharacters(in: .punctuationCharacters).lowercased() }
        if let pauses {
            boundaries = pauses
        } else if previousWords != keys {
            let common = zip(previousWords, keys).prefix(while: ==).count
            boundaries = boundaries.filter { $0 <= common && $0 < keys.count }
            if common > 0, common == previousWords.count, let lastChange, now - lastChange >= .seconds(1) {
                boundaries.insert(common)
            }
        }
        if previousWords != keys {
            previousWords = keys
            lastChange = now
        }

        // Always rebuild from the latest text. Speech may correct an earlier word or its punctuation.
        var chunks: [String] = []
        var start = 0
        for index in words.indices where index > 0 && boundaries.contains(index) {
            chunks.append(words[start..<index].joined(separator: " "))
            start = index
        }
        if start < words.count {
            chunks.append(words[start...].joined(separator: " "))
        }
        return chunks
    }
}

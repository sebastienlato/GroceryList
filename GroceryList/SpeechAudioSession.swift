import AVFoundation
import Foundation

@MainActor
final class SpeechAudioSession {
    static let shared = SpeechAudioSession { try await changeActivation($0) }

    private let setActive: (Bool) async throws -> Bool
    private var recording: (id: UUID, activation: Task<Bool, Never>)?
    private var deactivation: Task<Void, Never>?

    init(setActive: @escaping (Bool) async throws -> Bool) {
        self.setActive = setActive
    }

    // AVAudioSession is shared even when the user closes and reopens the editor.
    func activate(for id: UUID) async -> Bool {
        guard recording == nil else { return false }
        let activation = Task { [deactivation] in
            await deactivation?.value
            guard recording?.id == id else { return false }
            return (try? await setActive(true)) == true
        }
        recording = (id, activation)
        let active = await activation.value
        guard recording?.id == id else { return false }
        if !active { recording = nil }
        return active
    }

    func deactivate(for id: UUID) {
        guard let current = recording, current.id == id else { return }
        recording = nil
        deactivation = Task { [setActive] in
            guard await current.activation.value else { return }
            _ = try? await setActive(false)
        }
    }

    // iOS 26 has only blocking calls. Keep those and category setup off the main actor.
    @concurrent
    private static func changeActivation(_ active: Bool) async throws -> Bool {
        let session = AVAudioSession.sharedInstance()
        if active { try session.setCategory(.record, mode: .measurement) }
        if #available(iOS 27, *) {
            if active { return try await session.activate(options: []) }
            return try await session.deactivate(options: .notifyOthersOnDeactivation)
        }
        try session.setActive(active, options: active ? [] : .notifyOthersOnDeactivation)
        return true
    }
}

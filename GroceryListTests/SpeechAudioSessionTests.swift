import Foundation
import Testing
@testable import GroceryList

@MainActor
struct SpeechAudioSessionTests {
    #if targetEnvironment(simulator)
    @Test func restartsTheSystemSessionWithoutRecordingAudio() async throws {
        for _ in 0..<4 {
            let id = UUID()
            let active = await SpeechAudioSession.shared.activate(for: id)
            try #require(active)
            SpeechAudioSession.shared.deactivate(for: id)
        }
    }
    #endif

    @Test func cancellationDuringStartupReleasesTheMicBeforeRestart() async {
        let (started, startSignal) = AsyncStream<Void>.makeStream()
        let (resume, resumeSignal) = AsyncStream<Void>.makeStream()
        var calls: [Bool] = []
        let session = SpeechAudioSession { active in
            calls.append(active)
            if calls.count == 1 {
                startSignal.finish()
                for await _ in resume {}
            }
            return true
        }

        let firstID = UUID()
        let first = Task { await session.activate(for: firstID) }
        for await _ in started {}
        session.deactivate(for: firstID)
        session.deactivate(for: firstID)
        resumeSignal.finish()

        let nextID = UUID()
        let restarted = await session.activate(for: nextID)
        let stale = await first.value
        #expect(!stale)
        #expect(restarted)
        #expect(calls == [true, false, true])
        session.deactivate(for: nextID)
    }

    @Test func lateStopCannotInterruptAnotherRecording() async {
        var calls: [Bool] = []
        let session = SpeechAudioSession { active in
            calls.append(active)
            await Task.yield()
            return true
        }
        let first = UUID()
        let next = UUID()
        #expect(await session.activate(for: first))
        session.deactivate(for: first)
        #expect(await session.activate(for: next))
        session.deactivate(for: first)
        #expect(await !session.activate(for: UUID()))
        #expect(calls == [true, false, true])
        session.deactivate(for: next)
    }

    @Test func failedActivationAllowsRetry() async {
        var calls: [Bool] = []
        let session = SpeechAudioSession { active in
            calls.append(active)
            return calls.count > 1
        }
        let retry = UUID()
        #expect(await !session.activate(for: UUID()))
        #expect(await session.activate(for: retry))
        #expect(calls == [true, true])
        session.deactivate(for: retry)
    }
}

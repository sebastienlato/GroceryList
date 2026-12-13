import Testing
@testable import GroceryList

struct SpeechPhrasesTests {
    @Test func usesPauseBetweenUpdatesUntilTimingIsAvailable() {
        var phrases = SpeechPhrases()
        let start = ContinuousClock.now
        _ = phrases.update("Olive", pauses: nil, at: start)
        let first = phrases.update("Olive oil", pauses: nil, at: start + .milliseconds(300))
        let second = phrases.update("Olive oil, milk", pauses: nil, at: start + .seconds(2))
        let final = phrases.update("Olive oil, milk.", pauses: [], at: start + .seconds(3))

        #expect(first == ["Olive oil"])
        #expect(second == ["Olive oil,", "milk"])
        #expect(final == ["Olive oil, milk."])
    }

    @Test func removesStaleBreaksWhenSpeechRevisesEarlierWords() {
        var phrases = SpeechPhrases()
        _ = phrases.update("Green beans cream", pauses: [1, 2])
        let revised = phrases.update("Green tea", pauses: nil)
        let corrected = phrases.update("Greek yogurt", pauses: nil)
        let cleared = phrases.update("", pauses: nil)

        #expect(revised == ["Green", "tea"])
        #expect(corrected == ["Greek yogurt"])
        #expect(cleared.isEmpty)
    }

    @Test func rebuildsFromFinalWordsWithPunctuationAndAccents() {
        var phrases = SpeechPhrases()
        _ = phrases.update("lait épice pains", pauses: nil)
        let final = phrases.update("Lait, épices pain et café.", pauses: [1, 2])

        #expect(final == ["Lait,", "épices", "pain et café."])
    }
}

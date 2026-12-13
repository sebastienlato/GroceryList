import Testing
@testable import GroceryList

@MainActor
struct GroceryItemParserTests {
    private func parseVoiceCandidates(from text: String, liveChunks: [String]) -> [String] {
        GroceryItemParser.parseCandidates(from: GroceryItemParser.voiceText(from: text, liveChunks: liveChunks))
    }

    @Test(arguments: [
        ("Milk, eggs AND bread\npears & figs; rice", ["Milk", "eggs", "bread", "pears", "figs", "rice"]),
        ("Lait, œufs et pain.", ["Lait", "œufs", "pain"]),
        ("Apples, bananas, and oranges!", ["Apples", "bananas", "oranges"]),
        ("  Milk. Eggs.  Bread? ", ["Milk", "Eggs", "Bread"]),
        ("Milk, milk, milk", ["Milk", "milk", "milk"]),
        (" , ;\n... && and ", []),
        ("mac and cheese and half & half, carrots", ["mac and cheese", "half & half", "carrots"]),
        ("2.5 kg rice, 1,5 L water, milk 2%", ["2.5 kg rice", "1,5 L water", "milk 2%"]),
        ("M&M's, Dr. Pepper, apples&pears", ["M&M's", "Dr. Pepper", "apples", "pears"])
    ])
    func separatesItems(_ text: String, expected: [String]) {
        #expect(GroceryItemParser.parseCandidates(from: text) == expected)
    }

    @Test func combinesPausesAndDelimiters() {
        let names = parseVoiceCandidates(
            from: "Milk, bread eggs and coffee.",
            liveChunks: ["Milk, bread", "eggs and coffee."]
        )
        #expect(names == ["Milk", "bread", "eggs", "coffee"])
    }

    @Test func respectsCommonPhrasesAcrossPauses() {
        let names = parseVoiceCandidates(
            from: "olive oil, mac and cheese ice cream.",
            liveChunks: ["olive", "oil,", "mac", "and", "cheese", "ice", "cream."]
        )
        #expect(names == ["olive oil", "mac and cheese", "ice cream"])
    }

    @Test func ignoresSupersededVoiceChunks() {
        let names = parseVoiceCandidates(from: "Green beans", liveChunks: ["Cream", "beans"])
        #expect(names == ["Green beans"])
        #expect(parseVoiceCandidates(from: "", liveChunks: ["Cream", "beans"]).isEmpty)
    }

    @Test func normalizesNamesWithoutLosingCaseOrQuantity() {
        #expect(GroceryItemNormalizer.normalizeAll(["  oat  milk  ", "  ", "2% milk", "iGA\tcoffee"]) ==
            ["Oat milk", "2% milk", "IGA coffee"])
    }
}

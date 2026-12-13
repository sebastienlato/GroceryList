import Foundation

enum GroceryItemParser {
    private static let conjunctions: Set<String> = ["and", "&", "et"]
    private static let joinedPhrases: Set<String> = [
        "mac cheese", "macaroni cheese", "half half", "sweet sour", "salt vinegar", "fish chips"
    ]
    private static let pausePhrases: Set<String> = [
        "ice cream", "olive oil", "paper towels", "peanut butter", "orange juice", "ground beef",
        "oat milk", "almond milk", "greek yogurt", "cream cheese", "soy sauce", "toilet paper"
    ]

    static func parseCandidates(from text: String) -> [String] {
        // Keep decimal commas, decimal points, abbreviations and brand names like M&M's intact.
        let entries = text
            .replacingOccurrences(
                of: #"(?i)(?<!\d),|,(?!\d)|[;!?•]+|(?<!\bDr)(?<!\bMr)(?<!\bSt)\.+(?=\s|$)"#,
                with: "\n", options: .regularExpression
            )
            .replacingOccurrences(
                of: #"&{2,}|(?<=\p{L}\p{L})&(?=\p{L}\p{L})|(?<=\s)&|&(?=\s)"#,
                with: " & ", options: .regularExpression
            )

        return entries.split(whereSeparator: \.isNewline).flatMap { line in
            let words = line.split(whereSeparator: \.isWhitespace)
            let groups = words.indices.split { index in
                guard conjunctions.contains(words[index].lowercased()) else { return false }
                guard index > 0, index + 1 < words.count else { return true }

                let pair = "\(words[index - 1]) \(words[index + 1])".lowercased()
                return !joinedPhrases.contains(pair)
            }
            return groups.map { words[$0].joined(separator: " ") }
        }
    }

    static func voiceText(from text: String, liveChunks: [String]) -> String {
        let chunks = liveChunks.map { $0.split(whereSeparator: \.isWhitespace) }.filter { !$0.isEmpty }

        // Partial transcripts can be revised. Never substitute outdated words for the latest text.
        guard chunks.count > 1, chunks.joined().elementsEqual(text.split(whereSeparator: \.isWhitespace)) else {
            return text
        }

        var combined = chunks[0].joined(separator: " ")
        for (previous, chunk) in zip(chunks, chunks.dropFirst()) {
            guard let previousWord = previous.last?.lowercased(), let first = chunk.first?.lowercased() else {
                continue
            }
            let nextWord = first.trimmingCharacters(in: .punctuationCharacters)
            let keepTogether = previousWord.last.map { ",.;!?".contains($0) } == true
                || conjunctions.contains(previousWord)
                || conjunctions.contains(first)
                || pausePhrases.contains("\(previousWord) \(nextWord)")
            combined += keepTogether ? " " : ", "
            combined += chunk.joined(separator: " ")
        }
        return combined
    }
}

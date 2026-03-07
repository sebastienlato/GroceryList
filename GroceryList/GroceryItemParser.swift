import Foundation

enum GroceryItemParser {
    static func parseCandidates(from text: String) -> [String] {
        let normalized = text
            .replacingOccurrences(of: "\n", with: ",")
            .replacingOccurrences(of: "&", with: ",")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalized.isEmpty else { return [] }

        let commaSeparated = splitCommaSeparatedItems(from: normalized)
        if commaSeparated.count > 1 {
            return commaSeparated
        }

        let andSeparated = splitOnConjunctions(from: normalized)
        if andSeparated.count > 1 {
            return andSeparated
        }

        return [normalized]
    }

    static func parseVoiceCandidates(
        from text: String,
        liveChunks: [String]
    ) -> [String] {
        let textBased = parseCandidates(from: text)
        guard textBased.count == 1 else {
            return textBased
        }

        let sanitizedChunks = liveChunks
            .map { sanitize($0) }
            .filter { !$0.isEmpty }

        if sanitizedChunks.count > 1 {
            return sanitizedChunks
        }

        return textBased
    }

    private static func splitCommaSeparatedItems(from text: String) -> [String] {
        text
            .split(separator: ",")
            .map { sanitize(String($0)) }
            .filter { !$0.isEmpty }
    }

    private static func splitOnConjunctions(from text: String) -> [String] {
        let normalized = text.replacingOccurrences(
            of: #"\s+(?:and)\s+"#,
            with: ",",
            options: .regularExpression
        )

        return splitCommaSeparatedItems(from: normalized)
    }

    private static func sanitize(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }
}

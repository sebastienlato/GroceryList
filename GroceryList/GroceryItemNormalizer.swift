import Foundation

enum GroceryItemNormalizer {
    static func normalize(_ value: String) -> String {
        let collapsedWhitespace = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)

        guard let firstCharacter = collapsedWhitespace.first else {
            return ""
        }

        return String(firstCharacter).uppercased() + collapsedWhitespace.dropFirst()
    }

    static func normalizeAll(_ values: [String]) -> [String] {
        values
            .map { normalize($0) }
            .filter { !$0.isEmpty }
    }
}

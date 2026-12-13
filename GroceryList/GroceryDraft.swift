import Foundation

struct GroceryDraft {
    var text = "" {
        didSet {
            var remainder = text
            var first: [String] = []
            if let joined, text.hasPrefix(joined + ", ") {
                first = [joined]
                remainder.removeFirst(joined.count + 2)
            } else {
                joined = nil
            }
            suggestions = GroceryItemNormalizer.normalizeAll(first + GroceryItemParser.parseCandidates(from: remainder))
            if suggestions.count < 2 { keepTogether = false }
        }
    }
    var keepTogether = false
    private(set) var suggestions: [String] = []
    private var joined: String?

    var names: [String] {
        keepTogether ? [GroceryItemNormalizer.normalize(text)] : suggestions
    }

    mutating func appendVoice(_ transcript: String, chunks: [String]) {
        let spoken = GroceryItemParser.voiceText(from: transcript, liveChunks: chunks)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".,!?")))
        guard !spoken.isEmpty else { return }
        var existing = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if keepTogether {
            existing = GroceryItemNormalizer.normalize(existing)
            joined = existing
            keepTogether = false
        }
        text = existing.isEmpty ? spoken : existing + ", " + spoken
    }

    mutating func remove(at index: Int) {
        var remaining = names
        guard remaining.indices.contains(index) else { return }
        remaining.remove(at: index)
        if index == 0 { joined = nil }
        if remaining.count == 1 && remaining.first == joined {
            text = remaining[0]
            keepTogether = true
        } else {
            text = remaining.joined(separator: ", ")
        }
    }
}

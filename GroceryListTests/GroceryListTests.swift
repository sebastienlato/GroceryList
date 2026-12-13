import Foundation
import SwiftData
import Testing
@testable import GroceryList

@MainActor
struct GroceryListTests {
    @Test func repeatedVoiceAndTyping() {
        var draft = GroceryDraft()
        draft.text = "2% milk"
        draft.appendVoice("eggs oat milk", chunks: ["eggs", "oat milk"])
        draft.appendVoice("", chunks: [])
        draft.appendVoice("Carrots and carrots.", chunks: [])
        #expect(draft.names == ["2% milk", "Eggs", "Oat milk", "Carrots", "Carrots"])
        draft.remove(at: 4)
        #expect(draft.names == ["2% milk", "Eggs", "Oat milk", "Carrots"])
    }

    @Test func manualOverride() {
        var draft = GroceryDraft()
        draft.text = "bread and butter"
        #expect(draft.names.count == 2)
        draft.keepTogether = true
        #expect(draft.names == ["Bread and butter"])
        draft.text = "  "
        #expect(draft.names.isEmpty)
        #expect(!draft.keepTogether)
    }

    @Test func reopensAnExistingList() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let location = directory.appending(path: "default.store")
        let schema = Schema([GroceryItem.self])
        let original = ModelConfiguration(schema: schema, url: location)
        do {
            let store = try ModelContainer(for: schema, configurations: [original])
            store.mainContext.insert(GroceryItem(name: "Oats", isCompleted: true))
            try store.mainContext.save()
        }
        let reopened = try ModelContainer(for: GroceryItem.self, configurations: ModelConfiguration(url: location))
        let items = try reopened.mainContext.fetch(FetchDescriptor<GroceryItem>())
        #expect(items.count == 1)
        #expect(items.first?.name == "Oats")
        #expect(items.first?.isCompleted == true)
    }

    @Test func savesChangesBetweenContexts() throws {
        let store = try ModelContainer(for: GroceryItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let first = ModelContext(store)
        try GroceryListActions.add(["oat milk", "   ", "eggs"], to: first)
        let descriptor = FetchDescriptor<GroceryItem>(sortBy: [SortDescriptor(\.createdAt)])
        let fetched = try first.fetch(descriptor)
        #expect(fetched.map(\.name) == ["Oat milk", "Eggs"])
        let item = try #require(fetched.first)
        try GroceryListActions.save(in: first) {
            item.name = "Whole milk"
            item.isCompleted = true
        }

        let second = ModelContext(store)
        let reloaded = try second.fetch(descriptor)
        #expect(GroceryListActions.shareText(for: reloaded) == "Grocery List\n\nTo buy\n• Eggs\n\nIn cart\n• Whole milk")
        try GroceryListActions.save(in: second) { reloaded.forEach { second.delete($0) } }
        #expect(try ModelContext(store).fetchCount(descriptor) == 0)
    }

    @Test func preservesJoinedNameAcrossRecordings() {
        var draft = GroceryDraft()
        draft.appendVoice("bread and butter pickles.", chunks: [])
        draft.keepTogether = true
        #expect(draft.names == ["Bread and butter pickles"])
        draft.appendVoice("cheese and 2% milk", chunks: [])
        #expect(draft.names == ["Bread and butter pickles", "Cheese", "2% milk"])
        draft.remove(at: 2)
        draft.remove(at: 1)
        #expect(draft.names == ["Bread and butter pickles"])
    }
}

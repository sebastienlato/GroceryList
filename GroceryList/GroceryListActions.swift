import SwiftUI
import SwiftData
import Foundation

enum GroceryListActions {
    static func save(in context: ModelContext, changes: () -> Void) throws {
        changes()
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    static func add(_ names: [String], to context: ModelContext) throws {
        let names = GroceryItemNormalizer.normalizeAll(names)
        try save(in: context) {
            for name in names {
                context.insert(GroceryItem(name: name))
            }
        }
    }

    static func shareText(for items: [GroceryItem]) -> String {
        var sections = ["Grocery List"]
        for completed in [false, true] {
            let names = items.filter { $0.isCompleted == completed }.map { "• \($0.name)" }
            guard !names.isEmpty else { continue }
            let heading = completed ? "In cart" : "To buy"
            sections.append(([heading] + names).joined(separator: "\n"))
        }
        return sections.joined(separator: "\n\n")
    }
}

extension View {
    func saveErrorAlert(isPresented: Binding<Bool>) -> some View {
        alert("Couldn’t save changes", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Check your available storage and try again.")
        }
    }
}

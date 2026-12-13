import SwiftUI
import SwiftData

@main
struct GroceryListApp: App {
    @State private var container = openStore()

    var body: some Scene {
        WindowGroup {
            if let container {
                ContentView()
                    .modelContainer(container)
            } else {
                ContentUnavailableView {
                    Label("Can’t open your list", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Check your available storage and try again. Your list hasn’t been reset.")
                } actions: {
                    Button("Try Again") { container = Self.openStore() }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    private static func openStore() -> ModelContainer? {
        // Keep UI test groceries out of the saved list in every build configuration.
        if CommandLine.arguments.contains("-uiTesting") {
            return try? ModelContainer(for: GroceryItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        }
        return try? ModelContainer(for: GroceryItem.self)
    }
}

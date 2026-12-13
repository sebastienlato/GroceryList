import SwiftUI
import SwiftData

struct EditItemSheet: View {
    let item: GroceryItem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @FocusState private var focused: Bool
    @State private var name: String
    @State private var saveFailed = false

    init(item: GroceryItem) {
        self.item = item
        _name = State(initialValue: item.name)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Item name", text: $name)
                    .focused($focused)
                    .submitLabel(.done)
                    .onSubmit(save)
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("Edit item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .disabled(GroceryItemNormalizer.normalize(name).isEmpty)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.height(195), .large])
        .saveErrorAlert(isPresented: $saveFailed)
    }

    private func save() {
        let value = GroceryItemNormalizer.normalize(name)
        guard !value.isEmpty else { return }
        do {
            try GroceryListActions.save(in: context) { item.name = value }
            HapticFeedback.selectionChanged()
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}

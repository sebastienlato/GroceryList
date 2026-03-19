import Foundation
import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [GroceryItem]

    @State private var editor: GroceryItemEditor?
    @State private var showingClearConfirmation = false

    init() {
        _items = Query(sort: \GroceryItem.createdAt)
    }

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    Section {
                        ContentUnavailableView {
                            Label("No Groceries Yet", systemImage: "cart")
                        } description: {
                            Text("Add a few things to get ready for your next trip.")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                } else {
                    Section {
                        ForEach(sortedItems) { item in
                            GroceryItemRow(item: item) {
                                toggleCompletion(for: item)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    editor = .editing(item)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                                .accessibilityLabel("Edit \(item.name)")

                                Button(role: .destructive) {
                                    delete(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityLabel("Delete \(item.name)")
                            }
                        }
                        .onDelete(perform: deleteItems)
                    } header: {
                        HStack {
                            Text("Items")
                                .textCase(nil)

                            Spacer()

                            Menu {
                                ShareLink(
                                    item: sharedListText,
                                    preview: SharePreview("Grocery List")
                                ) {
                                    Label("Share List", systemImage: "square.and.arrow.up")
                                }

                                Button("Clear List", role: .destructive) {
                                    showingClearConfirmation = true
                                }
                                .accessibilityLabel("Clear all grocery items")
                            } label: {
                                Label("More", systemImage: "ellipsis.circle")
                                    .labelStyle(.iconOnly)
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            }
                            .accessibilityLabel("List actions")
                            .accessibilityHint("Shows actions for this grocery list.")
                        }
                        .padding(.top, 6)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Grocery List")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editor = .adding
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add grocery item")
                    .accessibilityHint("Opens the sheet to type or speak a new item.")
                }
            }
            .confirmationDialog(
                "Clear all grocery items?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear List", role: .destructive, action: clearItems)
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will permanently remove every item from your list.")
            }
            .sheet(item: $editor) { editor in
                GroceryItemEditorSheet(
                    title: editor.title,
                    actionTitle: editor.actionTitle,
                    initialName: editor.initialName,
                    allowsVoiceInput: editor.allowsVoiceInput,
                    shouldFocusOnAppear: editor.shouldFocusOnAppear
                ) { items in
                    save(items: items, for: editor)
                }
            }
        }
    }

    private func save(items: [String], for editor: GroceryItemEditor) {
        let normalizedItems = GroceryItemNormalizer.normalizeAll(items)
        guard !normalizedItems.isEmpty else { return }

        withAnimation {
            switch editor {
            case .adding:
                for itemName in normalizedItems {
                    modelContext.insert(GroceryItem(name: itemName))
                }
                HapticFeedback.success()
            case .editing(let item):
                guard let firstItem = normalizedItems.first else { return }
                item.name = firstItem
                HapticFeedback.selectionChanged()
            }
        }
    }

    private func toggleCompletion(for item: GroceryItem) {
        withAnimation(.snappy) {
            item.isCompleted.toggle()
        }
        HapticFeedback.selectionChanged()
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(sortedItems[index])
            }
        }
    }

    private func delete(_ item: GroceryItem) {
        withAnimation {
            modelContext.delete(item)
        }
    }

    private func clearItems() {
        withAnimation {
            for item in items {
                modelContext.delete(item)
            }
        }
        HapticFeedback.warning()
    }

    private var sortedItems: [GroceryItem] {
        items.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return lhs.isCompleted == false
            }

            if lhs.createdAt != rhs.createdAt {
                return lhs.createdAt < rhs.createdAt
            }

            return lhs.id.uuidString < rhs.id.uuidString
        }
    }

    private var sharedListText: String {
        let activeItems = sortedItems.filter { !$0.isCompleted }
        let completedItems = sortedItems.filter(\.isCompleted)
        let title = centeredShareTitle("GROCERY LIST")

        var sections = [title]

        if !activeItems.isEmpty {
            let activeSection = activeItems
                .map { "\u{2022} \($0.name)" }
                .joined(separator: "\n")
            sections.append("TO BUY\n\(activeSection)")
        }

        if !completedItems.isEmpty {
            let completedSection = completedItems
                .map { "\u{2022} \($0.name)" }
                .joined(separator: "\n")
            sections.append("COMPLETED\n\(completedSection)")
        }

        return sections.joined(separator: "\n\n")
    }

    private func centeredShareTitle(_ title: String) -> String {
        let activeItems = sortedItems.filter { !$0.isCompleted }.map(\.name)
        let completedItems = sortedItems.filter(\.isCompleted).map(\.name)
        let contentWidth = ([title, "TO BUY", "COMPLETED"] + activeItems + completedItems)
            .map(\.count)
            .max() ?? title.count

        let padding = max(0, (contentWidth - title.count) / 2)
        return String(repeating: " ", count: padding) + title
    }
}

private struct GroceryItemRow: View {
    let item: GroceryItem
    let toggleCompletion: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: toggleCompletion) {
                ZStack {
                    Circle()
                        .fill(item.isCompleted ? Color.green.opacity(0.16) : Color.secondary.opacity(0.12))
                        .frame(width: 34, height: 34)

                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(item.isCompleted ? Color.green : Color.secondary)
                }
            }
            .buttonStyle(.plain)
            .frame(width: 44, height: 44)
            .accessibilityLabel(item.name)
            .accessibilityValue(item.isCompleted ? "Completed" : "Active")
            .accessibilityHint(item.isCompleted ? "Double tap to mark as active." : "Double tap to mark as completed.")

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                    .strikethrough(item.isCompleted, color: .secondary)

                Text(item.isCompleted ? "Completed" : "Active")
                    .font(.caption)
                    .foregroundStyle(item.isCompleted ? .secondary : .tertiary)
                    .accessibilityHidden(true)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
    }
}

private enum GroceryItemEditor: Identifiable {
    case adding
    case editing(GroceryItem)

    var id: String {
        switch self {
        case .adding:
            return "add"
        case .editing(let item):
            return item.id.uuidString
        }
    }

    var title: String {
        switch self {
        case .adding:
            return "Add Item"
        case .editing:
            return "Edit Item"
        }
    }

    var actionTitle: String {
        switch self {
        case .adding:
            return "Add"
        case .editing:
            return "Save"
        }
    }

    var initialName: String {
        switch self {
        case .adding:
            return ""
        case .editing(let item):
            return item.name
        }
    }

    var allowsVoiceInput: Bool {
        switch self {
        case .adding:
            return true
        case .editing:
            return false
        }
    }

    var shouldFocusOnAppear: Bool {
        switch self {
        case .adding:
            return false
        case .editing:
            return true
        }
    }
}

private struct GroceryItemEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let actionTitle: String
    let initialName: String
    let allowsVoiceInput: Bool
    let shouldFocusOnAppear: Bool
    let onSave: ([String]) -> Void

    @State private var name: String
    @State private var lastVoiceTranscript = ""
    @FocusState private var isNameFocused: Bool
    @StateObject private var speechRecognizer = SpeechRecognizerService()

    private var isAddMode: Bool {
        allowsVoiceInput
    }

    private var parsedItems: [String] {
        guard isAddMode else { return [] }
        if name == lastVoiceTranscript, !speechRecognizer.recognizedVoiceChunks.isEmpty {
            return GroceryItemParser.parseVoiceCandidates(
                from: name,
                liveChunks: speechRecognizer.recognizedVoiceChunks
            )
        }

        return GroceryItemParser.parseCandidates(from: name)
    }

    private var normalizedEditName: String {
        GroceryItemNormalizer.normalize(name)
    }

    private var canSave: Bool {
        if isAddMode {
            return !parsedItems.isEmpty
        }

        return !normalizedEditName.isEmpty
    }

    private var showsDetectedItems: Bool {
        parsedItems.count > 1
    }

    init(
        title: String,
        actionTitle: String,
        initialName: String,
        allowsVoiceInput: Bool,
        shouldFocusOnAppear: Bool,
        onSave: @escaping ([String]) -> Void
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.initialName = initialName
        self.allowsVoiceInput = allowsVoiceInput
        self.shouldFocusOnAppear = shouldFocusOnAppear
        self.onSave = onSave
        _name = State(initialValue: initialName)
    }

    var body: some View {
        NavigationStack {
            Form {
                if allowsVoiceInput {
                    Section {
                        VoiceInputCard(
                            state: speechRecognizer.state,
                            isListening: speechRecognizer.isListening
                        ) {
                            Task {
                                await speechRecognizer.toggleListening()
                            }
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 6, trailing: 0))
                    }
                }

                Section {
                    TextField("Item name", text: $name, axis: .vertical)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .focused($isNameFocused)
                        .onSubmit(save)
                        .accessibilityLabel("Item name")
                } footer: {
                    Text(isAddMode ? "Speak one or more items, or type them in. Review the text before saving." : "Keep the name short so it's easy to scan while shopping.")
                }

                if showsDetectedItems {
                    Section {
                        ForEach(parsedItems, id: \.self) { item in
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.accentColor)

                                Text(item)
                                    .font(.body)
                                    .foregroundStyle(.primary)

                                Spacer()
                            }
                            .padding(.vertical, 2)
                        }
                    } header: {
                        Text("Detected Items")
                    } footer: {
                        Text("Add will create \(parsedItems.count) grocery items.")
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(actionTitle) {
                        save()
                    }
                    .disabled(!canSave)
                    .accessibilityHint(isAddMode ? "Saves the detected grocery items." : "Saves your changes.")
                }
            }
            .onAppear {
                isNameFocused = shouldFocusOnAppear
            }
            .onChange(of: speechRecognizer.recognizedText) { _, newValue in
                let trimmed = newValue.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    lastVoiceTranscript = trimmed
                    name = trimmed
                }
            }
            .onChange(of: name) { oldValue, newValue in
                if newValue != lastVoiceTranscript, oldValue != newValue {
                    lastVoiceTranscript = ""
                }
                speechRecognizer.resetStatusIfNeeded()
            }
        }
        .presentationDetents(isAddMode ? [.medium, .large] : [.fraction(0.3)])
        .presentationContentInteraction(.scrolls)
        .presentationDragIndicator(.visible)
        .onDisappear {
            speechRecognizer.cancel()
        }
    }

    private func save() {
        if isAddMode {
            guard !parsedItems.isEmpty else { return }
            onSave(parsedItems)
        } else {
            guard !normalizedEditName.isEmpty else { return }
            onSave([name])
        }
        dismiss()
    }
}

private struct VoiceInputCard: View {
    let state: SpeechRecognizerService.State
    let isListening: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(iconBackgroundColor)
                            .frame(width: 56, height: 56)

                        Image(systemName: iconName)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(iconColor)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)

                        Text(state.statusText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(state.statusText)
        .accessibilityHint(accessibilityHint)
    }

    private var title: String {
        switch state {
        case .idle:
            return "Tap to Speak"
        case .requestingPermission:
            return "Checking Access"
        case .listening:
            return "Listening"
        case .processing:
            return "Processing Voice"
        case .unavailable:
            return "Voice Unavailable"
        case .failed:
            return "Try Voice Again"
        }
    }

    private var subtitle: String {
        switch state {
        case .idle:
            return "Speak one or more items, then review the text before saving."
        case .requestingPermission:
            return "You may see prompts for microphone and speech recognition."
        case .listening:
            return "Tap anywhere on this card when you're done speaking."
        case .processing:
            return "Turning your voice into text."
        case .unavailable(let message), .failed(let message):
            return message
        }
    }

    private var accessibilityLabel: String {
        switch state {
        case .idle:
            return "Voice input"
        case .requestingPermission:
            return "Voice permissions"
        case .listening:
            return "Voice recording"
        case .processing:
            return "Voice transcription"
        case .unavailable:
            return "Voice input unavailable"
        case .failed:
            return "Voice input failed"
        }
    }

    private var accessibilityHint: String {
        switch state {
        case .idle:
            return "Double tap to start speaking grocery items."
        case .requestingPermission:
            return "Wait while access is checked."
        case .listening:
            return "Double tap to stop recording."
        case .processing:
            return "Wait while your speech is turned into text."
        case .unavailable, .failed:
            return subtitle
        }
    }

    private var iconName: String {
        switch state {
        case .listening:
            return "waveform"
        case .processing:
            return "waveform.badge.magnifyingglass"
        case .unavailable, .failed:
            return "mic.slash"
        case .idle, .requestingPermission:
            return "mic.fill"
        }
    }

    private var iconColor: Color {
        switch state {
        case .listening:
            return .red
        case .processing:
            return .orange
        case .unavailable, .failed:
            return .secondary
        case .idle, .requestingPermission:
            return .accentColor
        }
    }

    private var iconBackgroundColor: Color {
        switch state {
        case .listening:
            return Color.red.opacity(0.14)
        case .processing:
            return Color.orange.opacity(0.14)
        case .unavailable, .failed:
            return Color.secondary.opacity(0.12)
        case .idle, .requestingPermission:
            return Color.accentColor.opacity(0.12)
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .listening:
            return Color.red.opacity(0.06)
        case .processing:
            return Color.orange.opacity(0.06)
        case .unavailable, .failed:
            return Color(.secondarySystemGroupedBackground)
        case .idle, .requestingPermission:
            return Color(.secondarySystemGroupedBackground)
        }
    }

    private var borderColor: Color {
        switch state {
        case .listening:
            return Color.red.opacity(0.25)
        case .processing:
            return Color.orange.opacity(0.25)
        case .unavailable, .failed:
            return Color.secondary.opacity(0.18)
        case .idle, .requestingPermission:
            return Color.accentColor.opacity(0.18)
        }
    }
}

#Preview("Empty List") {
    ContentView()
        .modelContainer(for: GroceryItem.self, inMemory: true)
}

#Preview("With Items") {
    ContentView()
        .modelContainer(previewContainer)
}

@MainActor
private var previewContainer: ModelContainer {
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: GroceryItem.self, configurations: configuration)

    container.mainContext.insert(GroceryItem(name: "Bananas"))
    container.mainContext.insert(GroceryItem(name: "Milk"))
    container.mainContext.insert(GroceryItem(name: "Pasta", isCompleted: true))

    return container
}

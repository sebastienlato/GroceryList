import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.verticalSizeClass) private var verticalSize
    @Query(sort: \GroceryItem.createdAt) private var items: [GroceryItem]
    @State private var entry: EntryMode?
    @State private var editing: GroceryItem?
    @State private var showingHelp = false
    @State private var clearing: ClearScope?
    @State private var showCart = true
    @State private var saveFailed = false
    @State private var deleted: DeletedItem?

    private enum ClearScope { case cart, list }

    private var toBuy: [GroceryItem] { items.filter { !$0.isCompleted } }
    private var cart: [GroceryItem] { items.filter(\.isCompleted) }
    private var motion: Animation? { reduceMotion ? nil : .snappy(duration: 0.28) }

    var body: some View {
        VStack(spacing: 0) {
            header
            if items.isEmpty {
                EmptyList()
            } else {
                shoppingList
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 10) {
                if let deleted {
                    undoBar(deleted)
                        .transition(.opacity)
                }
                entryButtons
            }
            .padding(.horizontal, 20)
            .padding(.vertical, verticalSize == .compact ? 4 : 12)
            .background(Color.paper)
        }
        .ignoresSafeArea(.keyboard)
        .frame(maxWidth: 700)
        .frame(maxWidth: .infinity)
        .background(Color.paper.ignoresSafeArea())
        .sheet(item: $entry) { mode in
            AddItemsSheet(mode: mode)
        }
        .sheet(item: $editing) { item in
            EditItemSheet(item: item)
        }
        .sheet(isPresented: $showingHelp) { HelpView() }
        .saveErrorAlert(isPresented: $saveFailed)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Grocery List")
                .font(.system(verticalSize == .compact ? .title2 : .largeTitle, design: .serif, weight: .bold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            if !items.isEmpty {
                ShareLink(item: GroceryListActions.shareText(for: items), preview: SharePreview("Grocery List")) {
                    Image(systemName: "square.and.arrow.up")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Share list")
                .glassEffect()
            }
            actionsMenu
                .glassEffect()
                .confirmationDialog(
                    clearing == .cart ? "Clear the items in your cart?" : "Clear your entire list?",
                    isPresented: Binding(
                        get: { clearing != nil },
                        set: { if !$0 { clearing = nil } }
                    ),
                    titleVisibility: .visible,
                    presenting: clearing
                ) { scope in
                    Button(scope == .cart ? "Clear Cart" : "Clear List", role: .destructive) {
                        let selection = scope == .cart ? cart : items
                        if commit({ selection.forEach { context.delete($0) } }) {
                            deleted = nil
                            showCart = true
                            HapticFeedback.warning()
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: { scope in
                    Text(scope == .cart ? "Items still to buy will stay on your list." : "This removes everything, including items in your cart.")
                }
        }
        .buttonStyle(.plain)
        .font(.system(size: 18, weight: .semibold))
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 20)
        .padding(.top, verticalSize == .compact ? 0 : 12)
        .padding(.bottom, verticalSize == .compact ? 4 : 14)
    }

    private var actionsMenu: some View {
        Menu {
            if !cart.isEmpty {
                Button("Reuse List", systemImage: "arrow.uturn.backward") {
                    let selection = cart
                    if commit({ selection.forEach { $0.isCompleted = false } }) {
                        showCart = true
                        HapticFeedback.success()
                    }
                }
            }
            Button("Help & Privacy", systemImage: "questionmark.circle") { showingHelp = true }
            if !items.isEmpty {
                Divider()
                if !cart.isEmpty && !toBuy.isEmpty {
                    Button("Clear Cart", systemImage: "cart.badge.minus", role: .destructive) { clearing = .cart }
                }
                Button("Clear List", systemImage: "trash", role: .destructive) { clearing = .list }
            }
        } label: {
            Image(systemName: "ellipsis")
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .accessibilityLabel("List actions")
    }

    private var shoppingList: some View {
        List {
            ShoppingSummary(outstanding: toBuy.count, total: items.count)
                .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 0, trailing: 20))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            if !toBuy.isEmpty {
                sectionTitle("To buy", count: toBuy.count)
                rows(toBuy)
            }
            if !cart.isEmpty {
                sectionTitle("In cart", count: cart.count, collapsible: true)
                if showCart {
                    rows(cart)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
        .contentMargins(.bottom, 12, for: .scrollContent)
    }

    private func sectionTitle(_ title: String, count: Int, collapsible: Bool = false) -> some View {
        let label = HStack(spacing: 9) {
            Text(title).font(.headline)
            Text("\(count)")
                .font(.subheadline.bold())
                .foregroundStyle(.accent)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.sage, in: Capsule())
            Spacer()
            if collapsible {
                Image(systemName: showCart ? "chevron.up" : "chevron.down")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.mutedInk)
            }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())

        return Group {
            if collapsible {
                Button {
                    withAnimation(motion) { showCart.toggle() }
                } label: { label }
                .buttonStyle(.plain)
                .accessibilityValue(showCart ? "Expanded" : "Collapsed")
            } else {
                label
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .foregroundStyle(Color.ink)
        .listRowInsets(EdgeInsets(top: 10, leading: 24, bottom: 0, trailing: 24))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private func rows(_ group: [GroceryItem]) -> some View {
        ForEach(group) { item in
            ShoppingRow(item: item, isFirst: group.first == item, isLast: group.last == item) {
                let lastToBuy = !item.isCompleted && toBuy.count == 1
                if commit({ item.isCompleted.toggle() }) {
                    if lastToBuy { showCart = true }
                    HapticFeedback.selectionChanged()
                }
            } edit: {
                editing = item
            } delete: {
                let snapshot = DeletedItem(id: item.id, name: item.name, isCompleted: item.isCompleted, createdAt: item.createdAt)
                if commit({ context.delete(item) }) { deleted = snapshot }
            }
        }
    }

    private var entryButtons: some View {
        let layout = typeSize.isAccessibilitySize && verticalSize != .compact
            ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Button { entry = .type } label: {
                Label("Type", systemImage: "keyboard")
            }
            .buttonStyle(MarketButton(primary: false))
            .accessibilityHint("Type one or more items.")
            Button { entry = .speak } label: {
                Label("Speak", systemImage: "mic.fill")
            }
            .buttonStyle(MarketButton())
            .accessibilityHint("Start dictating groceries.")
        }
    }

    private func undoBar(_ item: DeletedItem) -> some View {
        HStack {
            Text("Removed \(item.name)").lineLimit(2)
            Spacer()
            Button("Undo") {
                if commit({
                    context.insert(GroceryItem(id: item.id, name: item.name, isCompleted: item.isCompleted, createdAt: item.createdAt))
                }) { deleted = nil }
            }
            .bold()
            .frame(minHeight: 44)
        }
        .font(.subheadline)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background(Color.sage, in: RoundedRectangle(cornerRadius: 18))
        .task(id: item.id) {
            try? await Task.sleep(for: .seconds(6))
            if !Task.isCancelled { withAnimation(motion) { deleted = nil } }
        }
    }

    private func commit(_ changes: () -> Void) -> Bool {
        do {
            try withAnimation(motion) {
                try GroceryListActions.save(in: context, changes: changes)
            }
            return true
        } catch {
            saveFailed = true
            return false
        }
    }
}

private struct DeletedItem {
    let id: UUID
    let name: String
    let isCompleted: Bool
    let createdAt: Date
}

#Preview {
    ContentView().modelContainer(for: GroceryItem.self, inMemory: true)
}

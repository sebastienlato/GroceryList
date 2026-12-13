import SwiftUI

struct ShoppingRow: View {
    let item: GroceryItem
    let isFirst: Bool
    let isLast: Bool
    let toggle: () -> Void
    let edit: () -> Void
    let delete: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: 14) {
                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 25, weight: .regular))
                        .foregroundStyle(item.isCompleted ? .accentColor : Color.checkOutline)
                    Text(item.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(item.isCompleted ? Color.mutedInk : .primary)
                        .strikethrough(item.isCompleted)
                        .multilineTextAlignment(.leading)
                        .padding(.vertical, 13)
                    Spacer(minLength: 0)
                }
                .padding(.leading, 17)
                .frame(minHeight: 57)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(item.name)
            .accessibilityValue(item.isCompleted ? "In cart" : "To buy")
            .accessibilityHint(item.isCompleted ? "Moves back to To buy." : "Moves to cart.")
            .accessibilityAction(named: "Edit", edit)
            .accessibilityAction(named: "Delete", delete)
            Menu {
                actions
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color.mutedInk)
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())
            }
            .padding(.trailing, 4)
            .accessibilityLabel("Options for \(item.name)")
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            if !isLast {
                Divider().padding(.leading, 56)
            }
        }
        .background(Color.surface, in: UnevenRoundedRectangle(
            topLeadingRadius: isFirst ? 22 : 0, bottomLeadingRadius: isLast ? 22 : 0,
            bottomTrailingRadius: isLast ? 22 : 0, topTrailingRadius: isFirst ? 22 : 0
        ))
        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
            Button("Edit", systemImage: "pencil", action: edit).tint(.accentColor)
        }
    }

    @ViewBuilder private var actions: some View {
        Button("Edit", systemImage: "pencil", action: edit)
        Button("Delete", systemImage: "trash", role: .destructive, action: delete)
    }
}

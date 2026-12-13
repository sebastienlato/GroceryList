import SwiftUI

struct EmptyList: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    MarketBasket()
                        .frame(height: min(260, proxy.size.height * (typeSize.isAccessibilitySize ? 0.24 : 0.37)))
                        .padding(.bottom, 28)
                    Text("What do you need?")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(Color.ink)
                        .padding(.bottom, 10)
                    Text(typeSize.isAccessibilitySize ? "Try “milk and eggs”." : "Try saying “milk, bread and eggs” to add three items at once.")
                        .font(.body)
                        .foregroundStyle(Color.mutedInk)
                        .lineSpacing(3)
                        .frame(maxWidth: 290)
                }
                .multilineTextAlignment(.center)
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

struct ShoppingSummary: View {
    let outstanding: Int
    let total: Int
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var title: String {
        switch outstanding {
        case 0: "All done!"
        case 1: "1 item left"
        default: "\(outstanding) items left"
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(.title2, design: .serif, weight: .bold))
                    .foregroundStyle(Color.ink)
                    .contentTransition(.numericText())
                Text("\(total - outstanding) of \(total) in cart")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.mutedInk)
                    .monospacedDigit()
                ProgressView(value: Double(total - outstanding), total: Double(total))
                    .tint(.accentColor)
                    .padding(.top, 8)
                    .animation(reduceMotion ? nil : .snappy, value: outstanding)
            }
            .padding(.vertical, 20)
            .padding(.leading, 22)
            .padding(.trailing, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                MarketBasket()
                    .frame(maxWidth: 124, maxHeight: 106)
                    .padding(.vertical, 8)
            }
        }
        .padding(.trailing, 12)
        .background(Color.sage, in: RoundedRectangle(cornerRadius: 26))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(total - outstanding) of \(total) in cart")
    }
}

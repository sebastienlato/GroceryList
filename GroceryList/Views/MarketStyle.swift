import SwiftUI

extension Color {
    static let paper = adaptive(0xFAF9F4, dark: 0x111714)
    static let surface = adaptive(0xFFFFFF, dark: 0x1F2823)
    static let ink = adaptive(0x153D2D, dark: 0xEDF6E9)
    static let mutedInk = adaptive(0x5F6D63, dark: 0xB3C2B8)
    static let sage = adaptive(0xE4EEDC, dark: 0x243D2D)
    static let checkOutline = adaptive(0x83988B, dark: 0x95A99B)
    static let onAccent = adaptive(0xFFFFFF, dark: 0x103621)

    private static func adaptive(_ light: Int, dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat(value >> 16) / 255,
                green: CGFloat(value >> 8 & 255) / 255,
                blue: CGFloat(value & 255) / 255,
                alpha: 1
            )
        })
    }
}

struct MarketButton: ButtonStyle {
    var primary = true

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(primary ? Color.onAccent : .ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(primary ? Color.accentColor : .surface, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.ink.opacity(0.09)))
            .shadow(color: .black.opacity(0.06), radius: 5, y: 3)
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
    }
}

struct MarketBasket: View {
    var body: some View {
        Image(.marketBasket)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }
}

import SwiftUI

struct SidebarIcon: View {
    let symbol: String
    let color: Color
    var isAccount = false

    static var account: Self { Self(symbol: "person.fill", color: .blue, isAccount: true) }

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: isAccount ? 20 : 13, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: isAccount ? 30 : 21, height: isAccount ? 30 : 21)
            .background(color.gradient, in: RoundedRectangle(cornerRadius: isAccount ? 15 : 5))
            .accessibilityHidden(true)
    }
}

struct SidebarHeading: View {
    let title: LocalizedStringResource

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color(nsColor: .secondaryLabelColor))
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)
            .selectionDisabled()
    }
}

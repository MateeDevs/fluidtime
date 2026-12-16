import SwiftUI

struct InlineSearchField: View {
    let title: LocalizedStringResource
    @Binding var text: String
    var focusRequest = 0
    @FocusState private var searchFocused: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").accessibilityHidden(true)
            TextField(String(localized: title), text: $text)
                .textFieldStyle(.plain)
                .foregroundStyle(.primary)
                .focused($searchFocused)
                .task(id: focusRequest) {
                    if focusRequest > 0 { searchFocused = true }
                }
            if !text.isEmpty {
                Button {
                    text = ""
                    searchFocused = true
                } label: {
                    Label(.historyClearSearch, systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                }
                .buttonStyle(.plain)
                .help(.historyClearSearch)
            }
        }
        .padding(.horizontal, 9)
        .frame(minWidth: 120, maxWidth: .infinity, minHeight: 26)
        .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(searchFocused ? Color.accentColor : .clear, lineWidth: 2)
                .allowsHitTesting(false)
        }
    }
}

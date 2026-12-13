import SwiftUI

extension View {
    /// Shows the decimal keypad for numeric fields on iPhone and iPad.
    func decimalKeyboard() -> some View {
        #if os(iOS)
            keyboardType(.decimalPad)
        #else
            self
        #endif
    }

    /// Shows the web address keyboard without automatic capitalization on iPhone and iPad.
    func urlKeyboard() -> some View {
        #if os(iOS)
            keyboardType(.URL)
                .textContentType(.URL)
                .textInputAutocapitalization(.never)
        #else
            self
        #endif
    }
}

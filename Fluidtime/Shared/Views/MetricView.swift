import SwiftUI

struct MetricView: View {
    let title: LocalizedStringResource
    let symbol: String
    let value: String
    var explanation: LocalizedStringResource?

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: symbol).foregroundStyle(.tint).accessibilityHidden(true)
                    InfoLabel(title: title, explanation: explanation).foregroundStyle(.secondary)
                }
                Text(value).font(.title2.monospacedDigit()).fontWeight(.medium)
                    .accessibilityLabel(title).accessibilityValue(value)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(6)
        }
        .accessibilityElement(children: .contain)
    }
}

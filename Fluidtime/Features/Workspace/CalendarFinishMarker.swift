import SwiftUI

struct CalendarFinishMarker: View {
    let message: LocalizedStringResource
    @State var hovered = false

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                path.move(to: CGPoint(x: 5, y: 7))
                path.addLine(to: CGPoint(x: geometry.size.width - 5, y: 7))
            }
            .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [4, 4]))
        }
        .frame(height: 14)
        .contentShape(Rectangle())
        .onHover { hovered = $0 }
        .anchorPreference(key: FinishAnchor.self, value: .center) { center in
            hovered ? FinishAnchor(center: center, message: message) : nil
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(message)
    }
}

private struct FinishAnchor: PreferenceKey {
    let center: Anchor<CGPoint>
    let message: LocalizedStringResource
    static let defaultValue: Self? = nil

    static func reduce(value: inout Self?, nextValue: () -> Self?) {
        if let next = nextValue() { value = next }
    }
}

extension View {
    /// Draw above the scroll viewport so adjacent days and entries can't cover the popup.
    func calendarFinishPopup() -> some View {
        overlayPreferenceValue(FinishAnchor.self) { anchor in
            GeometryReader { geometry in
                if let anchor {
                    let point = geometry[anchor.center]
                    let size = geometry.size
                    if size.height > point.y, point.y >= 0 {
                        ChartDurationTooltip {
                            Text(anchor.message).monospacedDigit()
                        }
                        .visualEffect { view, popup in
                            let width = popup.size.width
                            let height = popup.size.height
                            let left = min(max(point.x - width / 2, 6), size.width - width - 6)
                            let top = point.y < height + 16 ? point.y + 12 : point.y - height - 12
                            return view.offset(x: left, y: top)
                        }
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

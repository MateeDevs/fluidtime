import SwiftUI

struct ThemePicker: View {
    @Binding var selection: AppTheme

    var body: some View {
        HStack(spacing: 8) {
            ForEach(AppTheme.allCases, id: \.self) { theme in
                let selected = selection == theme
                Button {
                    selection = theme
                } label: {
                    VStack(spacing: 4) {
                        preview(theme)
                            .padding(6)
                            .overlay {
                                if selected {
                                    RoundedRectangle(cornerRadius: 16, style: .circular)
                                        .strokeBorder(Color.accentColor, lineWidth: 3)
                                }
                            }
                        Text(title(theme))
                            .fontWeight(selected ? .semibold : .regular)
                            .foregroundStyle(selected ? .primary : .secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
    }

    private func title(_ theme: AppTheme) -> LocalizedStringResource {
        switch theme {
        case .auto: .themeAuto
        case .light: .themeLight
        case .dark: .themeDark
        }
    }

    private func preview(_ theme: AppTheme) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .circular).fill(Color(nsColor: .systemGray).opacity(0.35))
            ZStack {
                window(dark: theme == .dark)
                if theme == .auto {
                    window(dark: true)
                        .mask {
                            Path { path in
                                path.move(to: CGPoint(x: 44, y: 0))
                                path.addLine(to: CGPoint(x: 76, y: 0))
                                path.addLine(to: CGPoint(x: 76, y: 50))
                                path.addLine(to: CGPoint(x: 30, y: 50))
                                path.closeSubpath()
                            }
                        }
                }
            }.clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .frame(width: 108, height: 74)
        .accessibilityHidden(true)
    }

    private func window(dark: Bool) -> some View {
        let ink = dark ? Color.white : .black
        return HStack(spacing: 0) {
            VStack(spacing: 6) {
                HStack(spacing: 2) {
                    Circle().fill(.red)
                    Circle().fill(.yellow)
                    Circle().fill(.green)
                }
                .frame(width: 16, height: 4)
                RoundedRectangle(cornerRadius: 2).fill(Color.accentColor).frame(width: 19, height: 6)
                Spacer()
            }
            .padding(.top, 5)
            .frame(width: 25)
            .background(ink.opacity(0.08))
            VStack(alignment: .leading, spacing: 5) {
                Capsule().fill(ink.opacity(0.65)).frame(width: 21, height: 4)
                Capsule().fill(ink.opacity(0.2)).frame(height: 3)
                Capsule().fill(ink.opacity(0.2)).frame(height: 3)
                Capsule().fill(ink.opacity(0.2)).frame(height: 3)
            }
            .padding(.horizontal, 6)
        }
        .frame(width: 76, height: 50)
        .background(dark ? Color(white: 0.12) : .white)
    }
}

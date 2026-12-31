import SwiftUI

struct LargeTypeView: View {
    static let padding: CGFloat = 32
    static let minWidth: CGFloat = 560
    static let iconSize: CGFloat = 60
    static let footerHeight: CGFloat = 64
    /// Everything except the tiles themselves.
    static let chromeHeight = padding * 3 + iconSize + footerHeight + 1

    let layout: TextLayout
    let source: TextSource
    let theme: Theme
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: source.icon)
                .resizable()
                .scaledToFit()
                .frame(width: Self.iconSize, height: Self.iconSize)
                .padding(.vertical, Self.padding)

            ScrollView(.vertical) {
                LazyVStack(alignment: layout.rows.count == 1 ? .center : .leading, spacing: layout.gap) {
                    ForEach(layout.rows.indices, id: \.self) { row($0) }
                }
                .padding(.horizontal, Self.padding)
            }
            .scrollBounceBehavior(.basedOnSize)
            .padding(.bottom, Self.padding)

            Rectangle().fill(theme.line(0.08)).frame(height: 1)
            HStack {
                Text(caption).font(.system(size: 13)).foregroundStyle(.secondary)
                Spacer()
                Button(action: onDone) {
                    Text("Done")
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 16).padding(.vertical, 5)
                        .background(theme.line(0.08), in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .frame(height: Self.footerHeight)
        }
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            // Keeps the dark panels' edge visible over dark windows.
            if theme.isDark {
                RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
            }
        }
        .environment(\.colorScheme, theme.colorScheme)
    }

    private var caption: String {
        layout.isTruncated
            ? "\(source.label) · first \(TextLayout.maxCharacters) of \(layout.totalCharacters) characters"
            : source.label
    }

    private func row(_ i: Int) -> some View {
        let chars = layout.rows[i]
        return HStack(spacing: 0) {
            ForEach(chars.indices, id: \.self) { n in
                Text(String(chars[n]))
                    .font(.system(size: layout.fontSize, weight: .semibold, design: .monospaced))
                    .foregroundStyle(theme.color(CharKind(chars[n])))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .frame(width: layout.cell.width, height: layout.cell.height)
                    .overlay(alignment: .leading) {
                        if n > 0 { Rectangle().fill(theme.line(0.07)).frame(width: 1) }
                    }
            }
        }
        .background(theme.tile)
        .clipShape(RoundedRectangle(cornerRadius: min(10, layout.cell.width * 0.14), style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(chars))
    }
}

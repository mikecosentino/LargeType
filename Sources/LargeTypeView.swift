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

            Rectangle().fill(Color.black.opacity(0.08)).frame(height: 1)
            HStack {
                Text(caption).font(.system(size: 13)).foregroundStyle(.secondary)
                Spacer()
                Button(action: onDone) {
                    Text("Done")
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 16).padding(.vertical, 5)
                        .background(Color.black.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .frame(height: Self.footerHeight)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .environment(\.colorScheme, .light)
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
                    .foregroundStyle(CharKind(chars[n]).color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .frame(width: layout.cell.width, height: layout.cell.height)
                    .overlay(alignment: .leading) {
                        if n > 0 { Rectangle().fill(Color.black.opacity(0.07)).frame(width: 1) }
                    }
            }
        }
        .background(Color(white: 0.97))
        .clipShape(RoundedRectangle(cornerRadius: min(10, layout.cell.width * 0.14), style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(chars))
    }
}

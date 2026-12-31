import AppKit
import SwiftUI

enum CharKind {
    case lower, capital, number, symbol, space

    init(_ c: Character) {
        if c.isWhitespace { self = .space }
        else if c.isNumber { self = .number }
        else if c.isUppercase { self = .capital }
        else if c.isLetter { self = .lower }
        else { self = .symbol }
    }

    var color: Color {
        switch self {
        case .lower, .space: return Color(red: 0.15, green: 0.15, blue: 0.15)
        case .capital: return Color(red: 0.64, green: 0.47, blue: 0.33)
        case .number: return Color(red: 1.00, green: 0.55, blue: 0.16)
        case .symbol: return Color(red: 0.13, green: 0.47, blue: 1.00)
        }
    }
}

/// Picks a tile size and splits the text into rows of tiles.
struct TextLayout {
    static let maxCharacters = 2000
    static let maxCell: CGFloat = 110
    static let minCell: CGFloat = 32

    let rows: [[Character]]
    let cell: CGSize
    let gap: CGFloat
    let totalCharacters: Int

    var fontSize: CGFloat { cell.width * 0.8 }
    var isTruncated: Bool { totalCharacters > Self.maxCharacters }
    var width: CGFloat { CGFloat(rows.map(\.count).max() ?? 0) * cell.width }
    var height: CGFloat { Self.height(rows: rows.count, cell: cell.height, gap: gap) }

    init(text: String, width: CGFloat, maxHeight: CGFloat) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        totalCharacters = trimmed.count
        let lines = trimmed.prefix(Self.maxCharacters)
            .split(whereSeparator: \.isNewline)
            .map { Array($0) }
            .filter { !$0.allSatisfy(\.isWhitespace) }

        // Largest tiles that fit the height; at the minimum size the view scrolls.
        var perRow = max(1, Int((width / Self.maxCell).rounded(.up)))
        while true {
            let w = width / CGFloat(perRow)
            let h = (w * 1.42).rounded()
            let g = (w * 0.22).rounded()
            let wrapped = lines.flatMap { Self.wrap($0, perRow) }
            let next = width / CGFloat(perRow + 1)
            if Self.height(rows: wrapped.count, cell: h, gap: g) <= maxHeight || next < Self.minCell {
                rows = wrapped
                cell = CGSize(width: w, height: h)
                gap = g
                return
            }
            perRow += 1
        }
    }

    private static func height(rows: Int, cell: CGFloat, gap: CGFloat) -> CGFloat {
        CGFloat(rows) * cell + CGFloat(max(0, rows - 1)) * gap
    }

    /// Breaks after spaces where possible, mid-word only when a word is longer than a row.
    static func wrap(_ line: [Character], _ perRow: Int) -> [[Character]] {
        var rows: [[Character]] = []
        var rest = line[...]
        while rest.count > perRow {
            let head = rest.prefix(perRow)
            var end = head.endIndex
            if !rest[end].isWhitespace, let space = head.lastIndex(where: \.isWhitespace), space > head.startIndex {
                end = space + 1
            }
            rows.append(trimEnd(rest[..<end]))
            rest = rest[end...].drop(while: \.isWhitespace)
        }
        if !rest.isEmpty { rows.append(Array(rest)) }
        return rows
    }

    private static func trimEnd(_ s: ArraySlice<Character>) -> [Character] {
        var s = s
        while s.count > 1, s.last!.isWhitespace { s.removeLast() }
        return Array(s)
    }
}

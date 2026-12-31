import SwiftUI

enum Theme: String, CaseIterable, Identifiable {
    case standard, dark, blackAndWhite

    static let key = "theme"
    static var saved: Theme {
        get { UserDefaults.standard.string(forKey: key).flatMap(Theme.init) ?? .standard }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }

    var id: String { rawValue }

    var name: String {
        switch self {
        case .standard: return "Default"
        case .dark: return "Dark"
        case .blackAndWhite: return "B&W"
        }
    }

    var isDark: Bool { self != .standard }
    var colorScheme: ColorScheme { isDark ? .dark : .light }

    var background: Color {
        switch self {
        case .standard: return .white
        case .dark: return Color(white: 0.13)
        case .blackAndWhite: return Color(white: 0.03)
        }
    }

    var tile: Color {
        switch self {
        case .standard: return Color(white: 0.97)
        case .dark: return Color(white: 0.19)
        case .blackAndWhite: return Color(white: 0.09)
        }
    }

    /// Dividers, the Done button and other faint details.
    func line(_ opacity: Double) -> Color {
        isDark ? .white.opacity(opacity * 1.4) : .black.opacity(opacity)
    }

    func color(_ kind: CharKind) -> Color {
        switch self {
        case .blackAndWhite:
            return .white
        case .standard:
            switch kind {
            case .lower, .space: return Color(red: 0.15, green: 0.15, blue: 0.15)
            case .capital: return Color(red: 0.64, green: 0.47, blue: 0.33)
            case .number: return Color(red: 1.00, green: 0.55, blue: 0.16)
            case .symbol: return Color(red: 0.13, green: 0.47, blue: 1.00)
            }
        case .dark: // same hues, lifted to read on dark tiles
            switch kind {
            case .lower, .space: return Color(white: 0.93)
            case .capital: return Color(red: 0.82, green: 0.64, blue: 0.48)
            case .number: return Color(red: 1.00, green: 0.62, blue: 0.26)
            case .symbol: return Color(red: 0.36, green: 0.65, blue: 1.00)
            }
        }
    }
}

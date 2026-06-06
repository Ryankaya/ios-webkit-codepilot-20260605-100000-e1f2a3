import Foundation
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var fontSize: Double {
        didSet { UserDefaults.standard.set(fontSize, forKey: "codepilot.fontSize") }
    }
    @Published var syntaxTheme: SyntaxTheme {
        didSet { UserDefaults.standard.set(syntaxTheme.rawValue, forKey: "codepilot.theme") }
    }
    @Published var wrapLines: Bool {
        didSet { UserDefaults.standard.set(wrapLines, forKey: "codepilot.wrap") }
    }
    @Published var showLineNumbers: Bool {
        didSet { UserDefaults.standard.set(showLineNumbers, forKey: "codepilot.lineNumbers") }
    }

    enum SyntaxTheme: String, CaseIterable, Identifiable {
        case dark = "Dark"
        case light = "Light"
        case dracula = "Dracula"
        case nord = "Nord"

        var id: String { rawValue }

        var background: String {
            switch self {
            case .dark:    return "1e1e2e"
            case .light:   return "fafafa"
            case .dracula: return "282a36"
            case .nord:    return "2e3440"
            }
        }
    }

    init() {
        fontSize      = UserDefaults.standard.double(forKey: "codepilot.fontSize").nonZero ?? 14
        wrapLines     = UserDefaults.standard.bool(forKey: "codepilot.wrap")
        showLineNumbers = UserDefaults.standard.object(forKey: "codepilot.lineNumbers") as? Bool ?? true
        let raw       = UserDefaults.standard.string(forKey: "codepilot.theme") ?? ""
        syntaxTheme   = SyntaxTheme(rawValue: raw) ?? .dark
    }
}

private extension Double {
    var nonZero: Double? { self == 0 ? nil : self }
}

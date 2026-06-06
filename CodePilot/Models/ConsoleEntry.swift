import Foundation
import SwiftUI

struct ConsoleEntry: Identifiable {
    let id = UUID()
    let type: EntryType
    let message: String
    let timestamp: Date = Date()

    enum EntryType: String {
        case log, warn, error, returnValue, timing, system

        var icon: String {
            switch self {
            case .log:         return "text.alignleft"
            case .warn:        return "exclamationmark.triangle.fill"
            case .error:       return "xmark.circle.fill"
            case .returnValue: return "arrow.turn.up.left"
            case .timing:      return "timer"
            case .system:      return "gear"
            }
        }

        var color: Color {
            switch self {
            case .log:         return .primary
            case .warn:        return .yellow
            case .error:       return .red
            case .returnValue: return Color(red: 0.4, green: 0.8, blue: 1.0)
            case .timing:      return .secondary
            case .system:      return .purple
            }
        }

        var prefix: String {
            switch self {
            case .log:         return ""
            case .warn:        return "⚠ "
            case .error:       return "✖ "
            case .returnValue: return "← "
            case .timing:      return "⏱ "
            case .system:      return "● "
            }
        }
    }
}

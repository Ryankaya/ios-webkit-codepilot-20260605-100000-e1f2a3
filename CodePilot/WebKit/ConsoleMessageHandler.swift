import WebKit

// Bridges WKScriptMessage events from JavaScript console into Swift ConsoleEntry callbacks.
final class ConsoleMessageHandler: NSObject, WKScriptMessageHandler {
    var onEntry: ((ConsoleEntry) -> Void)?

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard
            let body = message.body as? [String: Any],
            let typeStr = body["type"] as? String,
            let text = body["message"] as? String
        else { return }

        let type: ConsoleEntry.EntryType = switch typeStr {
        case "warn":   .warn
        case "error":  .error
        case "return": .returnValue
        default:       .log
        }

        DispatchQueue.main.async { [weak self] in
            self?.onEntry?(ConsoleEntry(type: type, message: text))
        }
    }
}

import WebKit
import Combine

// Central WKWebView host. Owns the sandboxed browsing context, injects the
// console interceptor at document-start, and provides async JS execution.
@MainActor
final class JavaScriptRunner: NSObject, ObservableObject, WKNavigationDelegate {

    let webView: WKWebView
    let consoleHandler = ConsoleMessageHandler()

    // Fires with each console entry from the sandbox
    var onEntry: ((ConsoleEntry) -> Void)? {
        get { consoleHandler.onEntry }
        set { consoleHandler.onEntry = newValue }
    }

    override init() {
        let config = WKWebViewConfiguration()
        let contentController = WKUserContentController()

        // Intercept console.log / warn / error and window.onerror
        contentController.addUserScript(
            WKUserScript(
                source: JavaScriptRunner.consoleInterceptorScript,
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            )
        )
        contentController.add(ConsoleMessageHandler(), name: "_codepilotConsole_")

        config.userContentController = contentController
        config.websiteDataStore = .nonPersistent()

        // Register custom scheme so the REPL sandbox has a clean origin
        config.setURLSchemeHandler(CodePilotURLSchemeHandler(), forURLScheme: "codepilot")

        // Disable features not needed in the REPL sandbox
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        // Keep a strong reference to the real message handler through the proxy
        contentController.removeScriptMessageHandler(forName: "_codepilotConsole_")
        contentController.add(consoleHandler, name: "_codepilotConsole_")

        webView.navigationDelegate = self
        webView.load(URLRequest(url: URL(string: "codepilot://sandbox")!))
    }

    // MARK: - Execution

    /// Runs a JavaScript snippet and returns the expression result (if any).
    func executeScript(_ code: String) async throws -> String? {
        let wrapped = JavaScriptRunner.wrapCode(code)
        return try await webView.callAsyncJavaScript(
            wrapped,
            arguments: [:],
            in: nil,
            in: .page
        ).map { result in
            switch result {
            case let s as String: return s
            case let n as NSNumber: return n.stringValue
            case is NSNull: return nil
            default: return nil
            }
        } ?? nil
    }

    /// Loads an HTML string as a full page in the web view (for the Preview tab).
    func loadHTML(_ html: String) {
        webView.loadHTMLString(html, baseURL: URL(string: "codepilot://preview"))
    }

    /// Wipes the sandbox context by navigating back to the blank codepilot:// page.
    func resetSandbox() {
        webView.load(URLRequest(url: URL(string: "codepilot://sandbox")!))
    }

    // MARK: - Back/Forward navigation (WKBackForwardList)

    var canGoBack: Bool { webView.canGoBack }
    var canGoForward: Bool { webView.canGoForward }
    func goBack()    { webView.goBack() }
    func goForward() { webView.goForward() }

    var backForwardList: WKBackForwardList { webView.backForwardList }

    // MARK: - WKNavigationDelegate

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { }
    nonisolated func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {
        let entry = ConsoleEntry(type: .error, message: error.localizedDescription)
        DispatchQueue.main.async { [weak self] in
            self?.consoleHandler.onEntry?(entry)
        }
    }

    // MARK: - Console interceptor script

    private static let consoleInterceptorScript = """
    (function() {
      function ser(v) {
        if (v === null) return 'null';
        if (v === undefined) return 'undefined';
        if (typeof v === 'object') {
          try { return JSON.stringify(v, null, 2); } catch { return String(v); }
        }
        return String(v);
      }
      function post(type, args) {
        window.webkit.messageHandlers._codepilotConsole_.postMessage({
          type: type,
          message: args.map(ser).join(' ')
        });
      }
      const _log   = console.log.bind(console);
      const _warn  = console.warn.bind(console);
      const _error = console.error.bind(console);
      console.log   = function(...a){ post('log',   a); _log(...a);   };
      console.warn  = function(...a){ post('warn',  a); _warn(...a);  };
      console.error = function(...a){ post('error', a); _error(...a); };
      console.info  = console.log;
      console.debug = console.log;
      window.onerror = function(msg, src, line) {
        post('error', [msg + ' (line ' + line + ')']);
        return true;
      };
      window.addEventListener('unhandledrejection', e => {
        post('error', ['Unhandled Promise rejection: ' + (e.reason?.message || e.reason)]);
      });
    })();
    """

    // Wraps user code so the last expression value is returned.
    private static func wrapCode(_ code: String) -> String {
        return """
        (async function() {
          'use strict';
          try {
            const __r = await (async function() {
              \(code)
            })();
            return __r !== undefined ? String(__r) : undefined;
          } catch(e) {
            window.webkit.messageHandlers._codepilotConsole_.postMessage({
              type: 'error', message: e.message || String(e)
            });
            return undefined;
          }
        })()
        """
    }
}

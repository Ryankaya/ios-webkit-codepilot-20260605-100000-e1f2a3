import WebKit

// Handles codepilot:// URLs so the sandbox loads a fully controlled blank page
// rather than file:// or about:blank, giving a clean browsing context.
final class CodePilotURLSchemeHandler: NSObject, WKURLSchemeHandler {
    private let blankHTML = """
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width,initial-scale=1">
      <style>
        * { box-sizing: border-box; }
        body { margin: 0; background: transparent; color: white; font-family: system-ui; }
      </style>
    </head>
    <body></body>
    </html>
    """

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        let html = urlSchemeTask.request.url?.host == "preview"
            ? "" // preview pages are served by the caller as HTML string
            : blankHTML

        let data = Data((html).utf8)
        let response = URLResponse(
            url: urlSchemeTask.request.url!,
            mimeType: "text/html",
            expectedContentLength: data.count,
            textEncodingName: "utf-8"
        )
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}

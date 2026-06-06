# CodePilot — iOS JavaScript Playground

A production-level mobile JavaScript REPL and HTML preview tool built with **WebKit (WKWebView)** APIs. Every core WKWebView feature is demonstrated in a real, interactive app.

## Features

### REPL Tab
- **Live JavaScript execution** via `WKWebView.callAsyncJavaScript` with async/await support
- **Console bridge** using `WKScriptMessageHandler` — `console.log/warn/error` messages appear in the in-app console in real-time
- **Console interceptor** injected at document-start via `WKUserScript` — patches `console.*`, `window.onerror`, and `unhandledrejection`
- Draggable split pane (editor top, console bottom)
- Green ▶ FAB with loading state
- Save snippets from the editor directly to the Library

### Preview Tab
- **Full HTML/CSS/JS live renderer** — render rich web pages inside the same WKWebView context
- **Back/Forward navigation** via `WKWebView.goBack()` / `goForward()`
- **Navigation history inspector** using `WKBackForwardList` showing the full session history
- **Custom URL scheme** (`codepilot://`) registered with `WKURLSchemeHandler`
- Page source viewer

### Library Tab
- Built-in snippets: Fibonacci, Bubble Sort, Fetch + JSON, Prime Sieve, Promise chains, Canvas animation, interactive CSS cards
- Language filter (JavaScript / HTML)
- Search by title or tag
- Save/delete user snippets with `UserDefaults` JSON persistence
- Swipe-to-delete on saved snippets

### Settings Tab
- Font size slider (11–22pt)
- Line number toggle
- Line wrap toggle
- Syntax theme picker (Dark / Light / Dracula / Nord)
- WebKit data store details panel showing `WKWebsiteDataStore` isolation info
- Sandbox reset (reloads the WKWebView to a fresh `codepilot://sandbox` page)

## WebKit APIs Demonstrated

| API | Usage |
|-----|-------|
| `WKWebView` | Core rendering engine and JS runtime |
| `WKWebViewConfiguration` | Non-persistent data store, JS enabled |
| `WKUserContentController` | Message handler + user script registration |
| `WKUserScript(.atDocumentStart)` | Console method interception |
| `WKScriptMessageHandler` | Swift bridge for JavaScript → Swift messages |
| `WKURLSchemeHandler` | Custom `codepilot://` URL scheme for controlled origin |
| `WKWebsiteDataStore.nonPersistent()` | Isolated sandbox with no cross-session persistence |
| `WKWebView.callAsyncJavaScript` | Async code execution with structured result return |
| `WKWebView.evaluateJavaScript` | Synchronous JS result evaluation |
| `WKBackForwardList` | Session navigation history |
| `WKNavigationDelegate` | Page load lifecycle events |
| `WKWebView.loadHTMLString` | Direct HTML string rendering |

## Architecture

MVVM with `@MainActor` ViewModels and strict layer separation:

```
Models/
  Snippet.swift        — Codable snippet model with built-in samples
  ConsoleEntry.swift   — Typed console output (log/warn/error/return/timing)

WebKit/
  JavaScriptRunner.swift           — WKWebView host, owns config + execution
  ConsoleMessageHandler.swift      — WKScriptMessageHandler bridge
  CodePilotURLSchemeHandler.swift  — WKURLSchemeHandler for codepilot://

ViewModels/
  REPLViewModel.swift              — Execution state, console entries
  SnippetLibraryViewModel.swift    — Snippet CRUD + filtering
  PreviewViewModel.swift           — HTML preview + nav state polling
  SettingsViewModel.swift          — Editor preferences (UserDefaults)

Views/
  CodeEditorView.swift    — UITextView UIViewRepresentable with toolbar
  ConsoleView.swift       — Scrollable, colorised console output
  REPLView.swift          — Split-pane editor + console
  WebPreviewView.swift    — WKWebView renderer with nav controls
  LibraryView.swift       — Searchable snippet browser
  SettingsView.swift      — Preferences + WebKit diagnostic info
```

## Apple Documentation

- [WKWebView — WebKit](https://developer.apple.com/documentation/webkit/wkwebview)
- [WKUserScript — WebKit](https://developer.apple.com/documentation/webkit/wkuserscript)
- [WKScriptMessageHandler — WebKit](https://developer.apple.com/documentation/webkit/wkscriptmessagehandler)
- [WKURLSchemeHandler — WebKit](https://developer.apple.com/documentation/webkit/wkurlschemehandler)
- [WKWebsiteDataStore — WebKit](https://developer.apple.com/documentation/webkit/wkwebsitedatastore)
- [callAsyncJavaScript — WebKit](https://developer.apple.com/documentation/webkit/wkwebview/3656399-callasyncjavascript)
- [WKBackForwardList — WebKit](https://developer.apple.com/documentation/webkit/wkbackforwardlist)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9

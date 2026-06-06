import SwiftUI

struct ContentView: View {
    @StateObject private var runner = JavaScriptRunner()
    @StateObject private var library = SnippetLibraryViewModel()
    @StateObject private var settings = SettingsViewModel()

    // ViewModels share the same runner so both tabs access the same WKWebView context
    @StateObject private var repl: REPLViewModel
    @StateObject private var preview: PreviewViewModel

    init() {
        // Create runner first, then inject into VMs
        let r = JavaScriptRunner()
        _runner = StateObject(wrappedValue: r)
        _repl = StateObject(wrappedValue: REPLViewModel(runner: r))
        _preview = StateObject(wrappedValue: PreviewViewModel(runner: r))
    }

    var body: some View {
        TabView {
            REPLView(repl: repl, library: library, settings: settings)
                .tabItem { Label("REPL", systemImage: "terminal") }

            WebPreviewView(vm: preview, library: library)
                .tabItem { Label("Preview", systemImage: "safari") }

            LibraryView(vm: library, repl: repl)
                .tabItem { Label("Library", systemImage: "books.vertical") }

            SettingsView(vm: settings, repl: repl)
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .preferredColorScheme(.dark)
    }
}

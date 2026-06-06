import SwiftUI
import WebKit

// Full HTML/CSS/JS live preview backed by the same WKWebView instance.
// Uses the Preview tab to render rich web content, demonstrating WKWebView
// rendering engine, back/forward navigation, and WKBackForwardList.
struct WebPreviewView: View {
    @ObservedObject var vm: PreviewViewModel
    @ObservedObject var library: SnippetLibraryViewModel
    @State private var showingSourceSheet = false
    @State private var showingHistorySheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Navigation bar
                webNavBar

                // WKWebView
                WebViewContainer(runner: vm.runner)
                    .edgesIgnoringSafeArea(.horizontal)

                // Bottom controls
                webBottomBar
            }
            .background(Color(white: 0.09))
            .navigationTitle(vm.pageTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .sheet(isPresented: $showingSourceSheet) { sourceSheet }
        .sheet(isPresented: $showingHistorySheet) { historySheet }
    }

    // MARK: - Nav bar (address / status)

    private var webNavBar: some View {
        HStack(spacing: 8) {
            Button(action: vm.runner.goBack) {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }
            .disabled(!vm.canGoBack)

            Button(action: vm.runner.goForward) {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
            .disabled(!vm.canGoForward)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
                Text("codepilot://preview")
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(white: 0.18), in: RoundedRectangle(cornerRadius: 8))

            Spacer()

            Button {
                showingHistorySheet = true
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title3)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(white: 0.12))
    }

    private var webBottomBar: some View {
        HStack {
            Button {
                showingSourceSheet = true
            } label: {
                Label("Source", systemImage: "chevron.left.forwardslash.chevron.right")
                    .font(.caption)
            }
            .buttonStyle(.bordered)

            Spacer()

            // Quick-load HTML snippets
            Menu("Load Example") {
                ForEach(library.builtIn.filter { $0.language == .html }) { s in
                    Button(s.title) { vm.loadHTML(s.code) }
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(white: 0.12))
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                vm.runner.resetSandbox()
            } label: {
                Image(systemName: "arrow.counterclockwise")
            }
        }
    }

    // MARK: - Source sheet

    private var sourceSheet: some View {
        NavigationStack {
            ScrollView {
                Text(vm.htmlSource.isEmpty ? "No HTML loaded yet." : vm.htmlSource)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.primary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .background(Color(white: 0.09))
            .navigationTitle("Page Source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showingSourceSheet = false }
                }
            }
        }
    }

    // MARK: - History sheet (WKBackForwardList demo)

    private var historySheet: some View {
        NavigationStack {
            List {
                let items = vm.backForwardItems
                if items.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock",
                        description: Text("Navigation history will appear here.")
                    )
                } else {
                    ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                        HStack {
                            Image(systemName: "globe")
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading) {
                                Text(item.title ?? "(untitled)")
                                    .font(.subheadline)
                                Text(item.url.absoluteString)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            vm.runner.webView.go(to: item)
                            showingHistorySheet = false
                        }
                    }
                }
            }
            .navigationTitle("Navigation History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showingHistorySheet = false }
                }
            }
        }
    }
}

// MARK: - WKWebView bridge

struct WebViewContainer: UIViewRepresentable {
    let runner: JavaScriptRunner

    func makeUIView(context: Context) -> WKWebView { runner.webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

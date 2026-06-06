import SwiftUI
import WebKit

struct SettingsView: View {
    @ObservedObject var vm: SettingsViewModel
    @ObservedObject var repl: REPLViewModel
    @State private var showingWebDataInfo = false
    @State private var webCacheSize: String = "Calculating…"

    var body: some View {
        NavigationStack {
            Form {
                // Editor
                Section {
                    HStack {
                        Label("Font Size", systemImage: "textformat.size")
                        Spacer()
                        Text("\(Int(vm.fontSize))pt")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $vm.fontSize, in: 11...22, step: 1)
                        .tint(.accentColor)

                    Toggle(isOn: $vm.showLineNumbers) {
                        Label("Line Numbers", systemImage: "list.number")
                    }
                    Toggle(isOn: $vm.wrapLines) {
                        Label("Wrap Lines", systemImage: "arrow.uturn.right")
                    }
                } header: {
                    Text("Editor")
                }

                // Theme
                Section {
                    Picker("Theme", selection: $vm.syntaxTheme) {
                        ForEach(SettingsViewModel.SyntaxTheme.allCases) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                    .pickerStyle(.navigationLink)
                } header: {
                    Text("Appearance")
                }

                // WebKit / Sandbox
                Section {
                    webKitInfoRow(
                        title: "JavaScript Engine",
                        value: "WebKit JIT",
                        icon: "bolt.fill",
                        color: .yellow
                    )
                    webKitInfoRow(
                        title: "Sandbox Mode",
                        value: "Non-Persistent",
                        icon: "shield.fill",
                        color: .green
                    )
                    webKitInfoRow(
                        title: "URL Scheme",
                        value: "codepilot://",
                        icon: "link",
                        color: .blue
                    )
                    webKitInfoRow(
                        title: "Console Handler",
                        value: "WKScriptMessageHandler",
                        icon: "terminal.fill",
                        color: .purple
                    )
                    webKitInfoRow(
                        title: "Execution API",
                        value: "callAsyncJavaScript",
                        icon: "play.fill",
                        color: .orange
                    )

                    Button {
                        showingWebDataInfo = true
                    } label: {
                        Label("Website Data Details", systemImage: "info.circle")
                    }
                } header: {
                    Text("WebKit Info")
                } footer: {
                    Text("The REPL uses a non-persistent WKWebsiteDataStore so all data is purged on reset.")
                }

                // Danger zone
                Section {
                    Button(role: .destructive) {
                        repl.resetSandbox()
                    } label: {
                        Label("Reset JavaScript Sandbox", systemImage: "arrow.counterclockwise")
                    }

                    Button(role: .destructive) {
                        repl.clearConsole()
                    } label: {
                        Label("Clear Console", systemImage: "trash")
                    }
                } header: {
                    Text("Sandbox")
                }

                // About
                Section {
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("WebKit API", value: "WKWebView iOS 16.2")
                    LabeledContent("Build", value: "\(Date().formatted(date: .abbreviated, time: .omitted))")
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingWebDataInfo) {
                WebDataInfoSheet()
            }
        }
    }

    private func webKitInfoRow(title: String, value: String, icon: String, color: Color) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(.primary)
            Spacer()
            Text(value)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - WebKit Data Info Sheet

private struct WebDataInfoSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var records: [String] = []

    private let dataTypes: [String] = [
        "WKWebsiteDataTypeCookies",
        "WKWebsiteDataTypeLocalStorage",
        "WKWebsiteDataTypeSessionStorage",
        "WKWebsiteDataTypeIndexedDBDatabases",
        "WKWebsiteDataTypeWebSQLDatabases",
        "WKWebsiteDataTypeMemoryCache",
        "WKWebsiteDataTypeDiskCache",
        "WKWebsiteDataTypeOfflineWebApplicationCache"
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("WKWebsiteDataStore (Non-Persistent)") {
                    ForEach(dataTypes, id: \.self) { type in
                        HStack {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(.green)
                            Text(type)
                                .font(.system(size: 12, design: .monospaced))
                            Spacer()
                            Text("Isolated")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Section("WKUserContentController") {
                    LabeledContent("Message Handlers", value: "_codepilotConsole_")
                    LabeledContent("User Scripts", value: "1 (document-start)")
                    LabeledContent("Content Rules", value: "None")
                }
            }
            .navigationTitle("WebKit Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

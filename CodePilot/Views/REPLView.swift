import SwiftUI

struct REPLView: View {
    @ObservedObject var repl: REPLViewModel
    @ObservedObject var library: SnippetLibraryViewModel
    @ObservedObject var settings: SettingsViewModel

    @State private var showingSaveSheet = false
    @State private var showingLibraryPicker = false
    @State private var saveTitle = ""
    @State private var consoleFraction: CGFloat = 0.35
    @State private var isDragging = false

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                VStack(spacing: 0) {
                    // ── Editor pane ────────────────────────────────────────
                    editorPane
                        .frame(height: geo.size.height * (1 - consoleFraction) - 22)

                    // ── Drag handle ────────────────────────────────────────
                    dragHandle(totalHeight: geo.size.height)

                    // ── Console pane ───────────────────────────────────────
                    ConsoleView(entries: repl.consoleEntries, onClear: repl.clearConsole)
                        .frame(height: geo.size.height * consoleFraction)
                }
            }
            .background(Color(white: 0.09))
            .navigationTitle(repl.currentSnippetTitle.isEmpty ? "CodePilot" : repl.currentSnippetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .sheet(isPresented: $showingSaveSheet) { saveSheet }
        .sheet(isPresented: $showingLibraryPicker) {
            LibraryPickerSheet(library: library) { snippet in
                repl.loadSnippet(snippet)
                showingLibraryPicker = false
            }
        }
    }

    // MARK: - Editor pane

    private var editorPane: some View {
        ZStack(alignment: .bottomTrailing) {
            CodeEditorView(
                text: $repl.code,
                fontSize: settings.fontSize,
                showLineNumbers: settings.showLineNumbers,
                onRun: repl.execute
            )

            // Run FAB
            Button(action: repl.execute) {
                ZStack {
                    Circle()
                        .fill(repl.isExecuting ? Color.gray : Color.green)
                        .frame(width: 52, height: 52)
                        .shadow(color: .green.opacity(0.4), radius: 8, y: 4)
                    if repl.isExecuting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "play.fill")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                    }
                }
            }
            .disabled(repl.isExecuting)
            .padding(16)
        }
    }

    // MARK: - Drag handle

    private func dragHandle(totalHeight: CGFloat) -> some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.white.opacity(isDragging ? 0.5 : 0.2))
                .frame(width: 36, height: 4)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 22)
        .background(Color(white: 0.15))
        .gesture(
            DragGesture()
                .onChanged { v in
                    isDragging = true
                    let newFrac = 1.0 - (v.location.y / totalHeight)
                    consoleFraction = min(0.7, max(0.2, newFrac))
                }
                .onEnded { _ in isDragging = false }
        )
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .navigationBarLeading) {
            Button {
                showingLibraryPicker = true
            } label: {
                Image(systemName: "folder")
            }
        }
        ToolbarItemGroup(placement: .navigationBarTrailing) {
            Menu {
                Button {
                    saveTitle = repl.currentSnippetTitle
                    showingSaveSheet = true
                } label: {
                    Label("Save Snippet", systemImage: "square.and.arrow.down")
                }
                Button(role: .destructive, action: repl.clearConsole) {
                    Label("Clear Console", systemImage: "trash")
                }
                Button(role: .destructive) {
                    Task { repl.resetSandbox() }
                } label: {
                    Label("Reset Sandbox", systemImage: "arrow.counterclockwise")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
    }

    // MARK: - Save sheet

    private var saveSheet: some View {
        NavigationStack {
            Form {
                Section("Snippet Title") {
                    TextField("My Snippet", text: $saveTitle)
                }
            }
            .navigationTitle("Save Snippet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingSaveSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let title = saveTitle.trimmingCharacters(in: .whitespaces)
                        library.saveNew(
                            title: title.isEmpty ? "Untitled" : title,
                            code: repl.code,
                            language: .javascript
                        )
                        showingSaveSheet = false
                    }
                    .disabled(repl.code.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Library picker

private struct LibraryPickerSheet: View {
    @ObservedObject var library: SnippetLibraryViewModel
    let onSelect: (Snippet) -> Void
    @State private var search = ""

    var body: some View {
        NavigationStack {
            List {
                if !library.filteredBuiltIn.isEmpty {
                    Section("Built-in") {
                        ForEach(library.filteredBuiltIn) { s in
                            snippetRow(s)
                        }
                    }
                }
                if !library.filteredUser.isEmpty {
                    Section("Saved") {
                        ForEach(library.filteredUser) { s in
                            snippetRow(s)
                        }
                    }
                }
            }
            .searchable(text: $library.searchText, prompt: "Search snippets")
            .navigationTitle("Load Snippet")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onDisappear { library.searchText = "" }
    }

    private func snippetRow(_ snippet: Snippet) -> some View {
        Button {
            onSelect(snippet)
        } label: {
            HStack {
                Image(systemName: snippet.language.icon)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading) {
                    Text(snippet.title).foregroundStyle(.primary)
                    if !snippet.tags.isEmpty {
                        Text(snippet.tags.joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

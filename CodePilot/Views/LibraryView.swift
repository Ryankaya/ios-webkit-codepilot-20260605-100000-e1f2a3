import SwiftUI

struct LibraryView: View {
    @ObservedObject var vm: SnippetLibraryViewModel
    @ObservedObject var repl: REPLViewModel
    @State private var showingDeleteAlert = false
    @State private var pendingDelete: Snippet?
    @State private var selectedTab: Int = 0 // 0=Built-in, 1=Saved

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Language filter
                languageFilter

                Picker("", selection: $selectedTab) {
                    Text("Built-in").tag(0)
                    Text("Saved (\(vm.userSnippets.count))").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                // Snippet list
                List {
                    if selectedTab == 0 {
                        ForEach(vm.filteredBuiltIn) { snippet in
                            SnippetRow(snippet: snippet, isUser: false) {
                                repl.loadSnippet(snippet)
                            } onFavorite: { _ in }
                        }
                    } else {
                        if vm.filteredUser.isEmpty {
                            ContentUnavailableView(
                                "No Saved Snippets",
                                systemImage: "curlybraces",
                                description: Text("Save your code from the REPL tab.")
                            )
                        } else {
                            ForEach(vm.filteredUser) { snippet in
                                SnippetRow(snippet: snippet, isUser: true) {
                                    repl.loadSnippet(snippet)
                                } onFavorite: { s in
                                    vm.toggleFavorite(s)
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        pendingDelete = snippet
                                        showingDeleteAlert = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .searchable(text: $vm.searchText, prompt: "Search snippets")
            }
            .navigationTitle("Library")
            .alert("Delete Snippet?", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let s = pendingDelete { vm.delete(s) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(""\(pendingDelete?.title ?? "")" will be permanently removed.")
            }
        }
    }

    private var languageFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    label: "All",
                    icon: "square.grid.2x2",
                    isSelected: vm.selectedLanguage == nil
                ) {
                    vm.selectedLanguage = nil
                }
                ForEach(Snippet.Language.allCases, id: \.self) { lang in
                    FilterChip(
                        label: lang.rawValue,
                        icon: lang.icon,
                        isSelected: vm.selectedLanguage == lang
                    ) {
                        vm.selectedLanguage = vm.selectedLanguage == lang ? nil : lang
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Snippet Row

private struct SnippetRow: View {
    let snippet: Snippet
    let isUser: Bool
    let onLoad: () -> Void
    let onFavorite: (Snippet) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: snippet.language.icon)
                .font(.title3)
                .foregroundStyle(languageColor)
                .frame(width: 36, height: 36)
                .background(languageColor.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(snippet.title)
                        .font(.subheadline.bold())
                    if snippet.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                    }
                }
                if !snippet.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(snippet.tags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.secondary.opacity(0.2), in: Capsule())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Text(codePreview)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button(action: onLoad) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
        }
        .contentShape(Rectangle())
    }

    private var codePreview: String {
        snippet.code.components(separatedBy: "\n")
            .first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? ""
    }

    private var languageColor: Color {
        snippet.language == .javascript ? .yellow : .orange
    }
}

// MARK: - Filter chip

struct FilterChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.caption)
                Text(label).font(.caption.bold())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.accentColor : Color(white: 0.2), in: Capsule())
            .foregroundStyle(isSelected ? .white : .secondary)
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.2), value: isSelected)
    }
}

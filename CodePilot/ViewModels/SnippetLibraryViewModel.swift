import Foundation
import Combine

@MainActor
final class SnippetLibraryViewModel: ObservableObject {
    @Published var userSnippets: [Snippet] = []
    @Published var searchText: String = ""
    @Published var selectedLanguage: Snippet.Language? = nil

    private let storageKey = "codepilot.userSnippets"

    init() { load() }

    var builtIn: [Snippet] { Snippet.builtIn }

    var filteredUser: [Snippet] {
        userSnippets.filter { s in
            (searchText.isEmpty ||
             s.title.localizedCaseInsensitiveContains(searchText) ||
             s.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }) &&
            (selectedLanguage == nil || s.language == selectedLanguage)
        }
    }

    var filteredBuiltIn: [Snippet] {
        builtIn.filter { s in
            (searchText.isEmpty ||
             s.title.localizedCaseInsensitiveContains(searchText) ||
             s.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }) &&
            (selectedLanguage == nil || s.language == selectedLanguage)
        }
    }

    func saveNew(title: String, code: String, language: Snippet.Language, tags: [String] = []) {
        let snippet = Snippet(title: title, code: code, language: language, tags: tags)
        userSnippets.insert(snippet, at: 0)
        persist()
    }

    func toggleFavorite(_ snippet: Snippet) {
        if let idx = userSnippets.firstIndex(where: { $0.id == snippet.id }) {
            userSnippets[idx].isFavorite.toggle()
            persist()
        }
    }

    func delete(_ snippet: Snippet) {
        userSnippets.removeAll { $0.id == snippet.id }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(userSnippets) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Snippet].self, from: data) else { return }
        userSnippets = decoded
    }
}

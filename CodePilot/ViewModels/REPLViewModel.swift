import Foundation
import Combine

@MainActor
final class REPLViewModel: ObservableObject {
    @Published var code: String = ""
    @Published var consoleEntries: [ConsoleEntry] = []
    @Published var isExecuting: Bool = false
    @Published var currentSnippetTitle: String = ""
    @Published var executionTimeMs: Double = 0

    private let runner: JavaScriptRunner
    private var cancellables = Set<AnyCancellable>()

    init(runner: JavaScriptRunner) {
        self.runner = runner
        runner.onEntry = { [weak self] entry in
            self?.consoleEntries.append(entry)
        }
    }

    func execute() {
        guard !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        isExecuting = true
        let start = Date()

        Task {
            defer { isExecuting = false }
            do {
                let result = try await runner.executeScript(code)
                let elapsed = Date().timeIntervalSince(start) * 1_000
                executionTimeMs = elapsed

                if let value = result, !value.isEmpty {
                    consoleEntries.append(ConsoleEntry(type: .returnValue, message: value))
                }
                consoleEntries.append(
                    ConsoleEntry(type: .timing, message: String(format: "%.2fms", elapsed))
                )
            } catch {
                consoleEntries.append(ConsoleEntry(type: .error, message: error.localizedDescription))
            }
        }
    }

    func clearConsole() {
        consoleEntries.removeAll()
    }

    func resetSandbox() {
        consoleEntries.removeAll()
        consoleEntries.append(ConsoleEntry(type: .system, message: "Sandbox reset — JavaScript context cleared."))
        runner.resetSandbox()
        // Re-wire after reset since the new page fires a new document-start
        runner.onEntry = { [weak self] entry in
            self?.consoleEntries.append(entry)
        }
    }

    func loadSnippet(_ snippet: Snippet) {
        code = snippet.code
        currentSnippetTitle = snippet.title
        clearConsole()
        consoleEntries.append(ConsoleEntry(type: .system, message: "Loaded: \(snippet.title)"))
    }
}

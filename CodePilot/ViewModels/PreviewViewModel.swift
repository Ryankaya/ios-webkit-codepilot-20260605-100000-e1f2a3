import Foundation
import WebKit
import Combine

@MainActor
final class PreviewViewModel: ObservableObject {
    @Published var htmlSource: String = ""
    @Published var isShowingSource: Bool = false
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false
    @Published var pageTitle: String = "Preview"
    @Published var isLoading: Bool = false

    let runner: JavaScriptRunner

    init(runner: JavaScriptRunner) {
        self.runner = runner
        observeNavigation()
    }

    private func observeNavigation() {
        // Poll navigation state — lightweight for this use case
        Timer.publish(every: 0.3, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.canGoBack    = self.runner.canGoBack
                self.canGoForward = self.runner.canGoForward
                let title = self.runner.webView.title ?? ""
                if !title.isEmpty { self.pageTitle = title }
            }
            .store(in: &cancellables)
    }

    private var cancellables = Set<AnyCancellable>()

    func loadHTML(_ html: String) {
        htmlSource = html
        runner.loadHTML(html)
        pageTitle = "Preview"
    }

    var backForwardItems: [WKBackForwardListItem] {
        let list = runner.backForwardList
        return list.backList + [list.currentItem].compactMap { $0 } + list.forwardList
    }
}

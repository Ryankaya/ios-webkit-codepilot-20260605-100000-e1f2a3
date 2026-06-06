import SwiftUI

// Monospace code editor with optional line numbers, built on UITextView for
// proper keyboard handling, tab-indentation, and cursor placement.
struct CodeEditorView: UIViewRepresentable {
    @Binding var text: String
    var fontSize: CGFloat = 14
    var showLineNumbers: Bool = true
    var onRun: (() -> Void)?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.delegate = context.coordinator
        tv.backgroundColor = .clear
        tv.textColor = .white
        tv.tintColor = UIColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 1)
        tv.autocapitalizationType = .none
        tv.autocorrectionType = .no
        tv.smartQuotesType = .no
        tv.smartDashesType = .no
        tv.keyboardType = .asciiCapable
        tv.keyboardAppearance = .dark
        tv.contentInset = UIEdgeInsets(top: 8, left: showLineNumbers ? 40 : 12, bottom: 32, right: 12)
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.font = UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)

        // Custom toolbar with run and tab buttons
        tv.inputAccessoryView = makeToolbar(coordinator: context.coordinator)
        return tv
    }

    func updateUIView(_ tv: UITextView, context: Context) {
        if tv.text != text { tv.text = text }
        tv.font = UIFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        tv.contentInset = UIEdgeInsets(top: 8, left: showLineNumbers ? 40 : 12, bottom: 32, right: 12)
    }

    private func makeToolbar(coordinator: Coordinator) -> UIView {
        let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44))
        bar.barStyle = .black
        bar.tintColor = UIColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 1)
        let tab  = UIBarButtonItem(title: "⇥  Tab", style: .plain, target: coordinator, action: #selector(Coordinator.insertTab))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let run  = UIBarButtonItem(title: "▶  Run", style: .done, target: coordinator, action: #selector(Coordinator.runCode))
        run.tintColor = UIColor.systemGreen
        bar.items = [tab, flex, run]
        return bar
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: CodeEditorView
        weak var textView: UITextView?

        init(_ parent: CodeEditorView) { self.parent = parent }

        func textViewDidChange(_ textView: UITextView) {
            self.textView = textView
            parent.text = textView.text
            redrawLineNumbers(textView)
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            self.textView = textView
        }

        @objc func insertTab() {
            guard let tv = textView else { return }
            tv.insertText("  ")
        }

        @objc func runCode() {
            parent.onRun?()
        }

        private func redrawLineNumbers(_ tv: UITextView) {
            guard parent.showLineNumbers else { return }
            tv.subviews.filter { $0.tag == 9001 }.forEach { $0.removeFromSuperview() }

            let lineCount = tv.text.components(separatedBy: "\n").count
            let lineHeight = tv.font?.lineHeight ?? 18
            let label = UILabel(frame: CGRect(x: 0, y: 0, width: 34, height: CGFloat(lineCount) * lineHeight + 200))
            label.tag = 9001
            label.font = UIFont.monospacedSystemFont(ofSize: (tv.font?.pointSize ?? 14) - 1, weight: .regular)
            label.textColor = .white.withAlphaComponent(0.3)
            label.numberOfLines = 0
            label.textAlignment = .right
            label.text = (1...max(1, lineCount)).map { "\($0)" }.joined(separator: "\n")
            label.isUserInteractionEnabled = false
            tv.addSubview(label)
            tv.sendSubviewToBack(label)
        }
    }
}

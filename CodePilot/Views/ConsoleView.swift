import SwiftUI

struct ConsoleView: View {
    let entries: [ConsoleEntry]
    var onClear: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "terminal")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text("Console")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                if !entries.isEmpty {
                    Button(action: onClear) {
                        Label("Clear", systemImage: "trash")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(white: 0.12))

            Divider().background(Color.white.opacity(0.12))

            // Entries
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if entries.isEmpty {
                            Text("No output yet. Press ▶ Run to execute.")
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.top, 12)
                        } else {
                            ForEach(entries) { entry in
                                ConsoleEntryRow(entry: entry)
                                    .id(entry.id)
                            }
                        }
                        Color.clear.frame(height: 1).id("bottom")
                    }
                }
                .onChange(of: entries.count) { _ in
                    withAnimation { proxy.scrollTo("bottom") }
                }
            }
            .background(Color(white: 0.09))
        }
    }
}

private struct ConsoleEntryRow: View {
    let entry: ConsoleEntry

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: entry.type.icon)
                .font(.system(size: 11))
                .foregroundStyle(entry.type.color)
                .frame(width: 14)
                .padding(.top, 2)

            Text(entry.type.prefix + entry.message)
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(entry.type.color)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(rowBackground)
    }

    @ViewBuilder
    private var rowBackground: some View {
        switch entry.type {
        case .error:
            Color.red.opacity(0.08)
        case .warn:
            Color.yellow.opacity(0.06)
        default:
            Color.clear
        }
    }
}

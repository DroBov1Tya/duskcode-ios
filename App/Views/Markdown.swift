// Owner: UI main agent. Port of Markdown.kt: draws `[MarkdownBlock]` (text, lists, quotes,
// rules, tables, code cards with collapse, wrap, copy and run).
import DuskCore
import SwiftUI

/// An answer rendered as Markdown. Parses off the main actor with `vm.markdown`, keeps the
/// previous frame while `streaming`, and caches finished messages.
struct ResponseText: View {
    let raw: String
    let s: Snapshot
    let vm: ChatViewModel
    var streaming = false

    var body: some View {
        Text(raw) // TODO(UI main)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Inline runs as one attributed string (bold, italic, strike, code, links).
func styled(_ runs: [MarkdownRun]) -> AttributedString {
    AttributedString(runs.map(\.text).joined()) // TODO(UI main)
}

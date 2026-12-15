// Owner: Markdown agent. Port of native/src/markdown.rs.
// Add further files of this subsystem to this folder.
import Foundation

public struct DuskMarkdownParser: MarkdownParser {
    public init() {}

    public func parse(_ text: String) -> [MarkdownBlock] {
        // TODO(Markdown): real parser. Placeholder: the whole text as one block.
        text.isEmpty ? [] : [MarkdownBlock(kind: "text", runs: [MarkdownRun(text: text)])]
    }
}

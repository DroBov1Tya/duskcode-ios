// Owner: Context agent. o200k_base BPE tokenizer (tiktoken `encode_ordinary`).
// Add the vocabulary resource and further files of this subsystem to this folder.
import Foundation

public struct O200kTokenCounter: TokenCounter {
    public init() {}

    public func count(_ text: String) -> Int {
        // TODO(Context): real BPE. Placeholder: about four UTF-8 bytes per token.
        text.isEmpty ? 0 : (text.utf8.count + 3) / 4
    }
}

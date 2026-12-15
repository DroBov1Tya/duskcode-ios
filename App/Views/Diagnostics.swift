// Owner: UI sheets agent. Port of Diagnostics.kt. Translate only app-defined diagnostics;
// never rewrite provider content or command output.
import DuskCore
import Foundation

/// The text to show for an error message: "dusk.…" codes (with their ":" arguments) become
/// localized sentences, anything else is returned unchanged.
func diagnostic(_ message: String) -> String {
    guard message.hasPrefix("dusk.") else { return message }
    return message // TODO(UI sheets): the code table of Diagnostics.kt.
}

/// The line under a message from its `detail` tag (`dusk.stats:…`, `dusk.meter:…`,
/// `dusk.stopped`, legacy text).
func messageDetail(_ detail: String) -> String {
    detail // TODO(UI sheets)
}

// Owner: UI main agent. Port of Conversation.kt: the transcript (questions, answers with
// ResponseText, agent activity, message actions), the streaming answer with its timer
// (`vm.turnStarted`), the empty-state greeting in `Dusk.serifItalic()`, plus the shared
// helpers below.
import DuskCore
import SwiftUI

struct Conversation: View {
    let s: Snapshot
    let vm: ChatViewModel
    /// Set to a message index to scroll there (the navigator's jump); reset to nil after.
    var jump: Binding<Int?> = .constant(nil)

    var body: some View {
        Placeholder("Conversation")
            .frame(maxHeight: .infinity)
    }
}

/// "12.3 s" under a minute, "2 min 05 s" above (strings `seconds` and `minutes`).
func duration(_ ms: Int64) -> String {
    ms < 60000 ? uiString("seconds", Int(ms / 1000), Int(ms / 100 % 10)) : uiString("minutes", Int(ms / 60000), Int(ms / 1000 % 60))
}

/// Light syntax colouring for code blocks (Kotlin: `highlight`).
func highlight(_ code: String) -> AttributedString {
    AttributedString(code) // TODO(UI main)
}

/// A small copy icon that puts `text` on the pasteboard; `label` is its accessibility label.
struct CopyButton: View {
    let text: String
    let label: String

    var body: some View {
        ActionButton("copy_simple", label: label, tint: Dusk.muted) {
            // TODO(UI main): UIPasteboard.general.string = text, with a brief check mark.
        }
    }
}

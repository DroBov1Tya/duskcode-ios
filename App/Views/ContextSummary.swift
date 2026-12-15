// Owner: UI sheets agent. Port of ContextSummary.kt: ask the model for handoff notes
// (`vm.summarize`) and offer them as the chat note of the edited policy.
import DuskCore
import SwiftUI

struct ContextSummary: View {
    let s: Snapshot
    let vm: ChatViewModel
    let policy: Policy
    let update: (Policy) -> Void

    var body: some View {
        Placeholder("ContextSummary")
    }
}

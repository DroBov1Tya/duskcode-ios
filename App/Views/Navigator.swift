// Owner: UI sheets agent. Port of `MessageIndex` in MessageActions.kt: search the chat,
// filter by questions or pinned, tap a row to jump to that message.
import DuskCore
import SwiftUI

struct MessageIndex: View {
    let s: Snapshot
    /// Called with the index of the chosen message in `s.messages`.
    let jump: (Int) -> Void

    var body: some View {
        Placeholder("MessageIndex")
    }
}

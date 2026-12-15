// Owner: UI main agent. Port of `MessageActions` in MessageActions.kt: the row under a
// message with copy, pin, edit (append to the draft), fork and the detail line
// (`messageDetail`).
import DuskCore
import SwiftUI

struct MessageActions: View {
    let message: Message
    let s: Snapshot
    let vm: ChatViewModel

    var body: some View {
        Placeholder("MessageActions")
    }
}

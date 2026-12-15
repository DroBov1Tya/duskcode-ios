// Owner: UI sheets agent. Port of ActivityPanel.kt: what the agent did in a turn and what
// it changed.
import DuskCore
import SwiftUI

/// The collapsible group of steps under a question, including the running command.
struct AgentActivity: View {
    let message: Message
    let s: Snapshot
    let console: Console

    var body: some View {
        Placeholder("AgentActivity")
    }
}

/// File list of one step; a file expands to its unified diff.
struct ChangesPanel: View {
    let changes: Changes

    var body: some View {
        Placeholder("ChangesPanel")
    }
}

/// Page.changes: every change of the chat, newest first.
struct ChangeHistory: View {
    let s: Snapshot

    var body: some View {
        Placeholder("ChangeHistory")
    }
}
